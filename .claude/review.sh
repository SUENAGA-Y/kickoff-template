#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: bash .claude/review.sh <base-ref-or-sha> <task-file> <spec-file>" >&2
  exit 2
fi

cd "$(git rev-parse --show-toplevel)"
base=$(git rev-parse --verify --end-of-options "$1^{commit}")
head=$(git rev-parse --verify HEAD)
worktree_status=$(git status --porcelain)
if [[ -n $worktree_status ]]; then
  echo "Commit the task changes before review; the worktree must be clean." >&2
  exit 1
fi
command -v codex >/dev/null || { echo "Codex CLI is required." >&2; exit 1; }
command -v jq >/dev/null || { echo "jq is required." >&2; exit 1; }

review_dir=$(mktemp -d "${TMPDIR:-/tmp}/kickoff-review.XXXXXXXX")
output="$review_dir/result.json"
trap 'rm -f "$output"; rmdir "$review_dir"' EXIT

for attempt in 1 2; do
  rm -f "$output"
  if codex --ask-for-approval never exec --sandbox read-only \
      --output-schema .claude/review-schema.json -o "$output" \
      "Follow AGENTS.md. Review git diff $base...$head. Task: $2. Spec: $3." >/dev/null &&
      jq -es 'length == 1 and (.[0] |
        type == "object" and keys == ["findings"] and
        (.findings | type == "array" and all(.[];
          type == "object" and keys == ["file", "issue", "line", "severity"] and
          (.severity | . == "must-fix" or . == "should-fix" or . == "nit") and
          (.file | type == "string") and (.issue | type == "string") and
          (.line | type == "number" and . == floor))))' "$output" >/dev/null; then
    current_head=$(git rev-parse --verify HEAD)
    worktree_status=$(git status --porcelain)
    if [[ $current_head != "$head" || -n $worktree_status ]]; then
      echo "Worktree changed during review; review the updated task before merging." >&2
      exit 1
    fi
    jq --arg base "$base" --arg head "$head" '{base: $base, head: $head, findings}' "$output"
    exit 0
  fi
  echo "Codex review attempt $attempt failed or returned invalid output." >&2
done

echo "Review unavailable. Do not approve or merge." >&2
exit 1
