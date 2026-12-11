#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
fixture=$(mktemp -d "${TMPDIR:-/tmp}/kickoff-smoke.XXXXXXXX")
trap 'rm -rf "$fixture"' EXIT

for script in "$root"/.claude/hooks/*.sh "$root/.claude/review.sh"; do
  bash -n "$script"
done
jq -e . "$root/.claude/settings.json" "$root/.claude/review-schema.json" >/dev/null

mkdir "$fixture/check"
printf '.PHONY: check\ncheck:\n\t@false\n' > "$fixture/check/Makefile"
run_hook() {
  jq -nc --arg cwd "$fixture/check" --argjson active "$1" '{cwd: $cwd, stop_hook_active: $active}' |
    bash "$root/.claude/hooks/quality-gate.sh"
}
status=0
run_hook false > "$fixture/hook.log" 2>&1 || status=$?
[[ $status == 2 ]]
grep -q 'Local make check failed' "$fixture/hook.log"
run_hook true
printf '.PHONY: check\ncheck:\n\t@true\n' > "$fixture/check/Makefile"
run_hook false

mkdir -p "$fixture/bin" "$fixture/repo/.claude"
cp "$root/.claude/review-schema.json" "$fixture/repo/.claude/"
cd "$fixture/repo"
git init -q -b main
[[ $(git branch --show-current) == main ]]
git add .
git -c user.name=Smoke -c user.email=smoke@example.invalid -c commit.gpgsign=false commit -qm initial
base=$(git rev-parse HEAD)
git switch -qc task
printf 'task\n' > task.md
git add task.md
git -c user.name=Smoke -c user.email=smoke@example.invalid -c commit.gpgsign=false commit -qm task
head=$(git rev-parse HEAD)

cat > "$fixture/bin/codex" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
[[ $# == 10 && $1 == --ask-for-approval && $2 == never && $3 == exec &&
   $4 == --sandbox && $5 == read-only && $6 == --output-schema && -f $7 && $8 == -o ]]
[[ ${10} == *"$EXPECTED_DIFF"* ]]
printf 'call\n' >> "$CALLS"
case $MODE in
  valid) printf '%s\n' '{"findings":[{"file":"task.md","line":1,"issue":"Example","severity":"nit"}]}' > "$9" ;;
  retry)
    if [[ $(wc -l < "$CALLS") -eq 1 ]]; then
      printf '{' > "$9"
    else
      printf '%s\n' '{"findings":[]}' > "$9"
    fi ;;
  malformed) printf '{' > "$9" ;;
  missing) ;;
  wrong-schema) printf '%s\n' '{"findings":[{"file":"task.md","line":1.5,"issue":"Example","severity":"nit"}]}' > "$9" ;;
  multiple) printf '%s\n' '{"findings":[]}' '{"findings":[]}' > "$9" ;;
  failed-cli) printf '%s\n' '{"findings":[]}' > "$9"; exit 1 ;;
  stale)
    if [[ $(wc -l < "$CALLS") -eq 1 ]]; then
      printf '%s\n' '{"findings":[]}' > "$9"
      exit 1
    fi ;;
  dirty-during-review)
    printf '%s\n' '{"findings":[]}' > "$9"
    touch new-file ;;
esac
STUB
chmod +x "$fixture/bin/codex"
export PATH="$fixture/bin:$PATH" CALLS="$fixture/calls" EXPECTED_DIFF="$base...$head"

run_review() {
  : > "$CALLS"
  MODE="$1" bash "$root/.claude/review.sh" "$base" task.md spec.md > "$fixture/result" 2> "$fixture/review.log"
}

run_review valid || { printf 'Valid review failed.\n' >&2; exit 1; }
[[ $(wc -l < "$CALLS") -eq 1 ]]
jq -e --arg base "$base" --arg head "$head" '.base == $base and .head == $head and .findings[0].file == "task.md"' "$fixture/result" >/dev/null
run_review retry
[[ $(wc -l < "$CALLS") -eq 2 ]]
jq -e '.findings == []' "$fixture/result" >/dev/null

for mode in malformed missing wrong-schema multiple failed-cli stale; do
  if run_review "$mode"; then
    printf 'Review should have failed: %s\n' "$mode" >&2
    exit 1
  fi
  [[ $(wc -l < "$CALLS") -eq 2 && ! -s "$fixture/result" ]]
  grep -q 'Review unavailable' "$fixture/review.log"
done

if run_review dirty-during-review; then
  printf 'Review should have rejected a task that changed mid-review.\n' >&2
  exit 1
fi
[[ $(wc -l < "$CALLS") -eq 1 && ! -s "$fixture/result" ]]
if run_review valid; then
  printf 'Review should have rejected a dirty worktree before invoking Codex.\n' >&2
  exit 1
fi
[[ ! -s "$CALLS" && ! -s "$fixture/result" ]]

printf 'Template smoke tests passed.\n'
