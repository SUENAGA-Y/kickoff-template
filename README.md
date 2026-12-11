# kickoff-template

Template for AI-driven development with Claude Code (coordinator + implementation) and Codex (review).

## One-time setup
1. Push this folder to GitHub as `SUENAGA-Y/kickoff-template`.
2. Copy the personal files:
   ```
   cp global/CLAUDE.md ~/.claude/CLAUDE.md
   mkdir -p ~/.claude/skills
   cp -r global/skills/kickoff ~/.claude/skills/
   ```
   If `~/.claude/CLAUDE.md` already exists, merge instead of overwriting.
3. Install `jq` and the Codex CLI.

## Start a new project
Run `/kickoff` in Claude Code from the parent directory. There is no default language or framework. The generated repo starts on `main`; `/kickoff` adapts `make check`, CI setup, and `.gitignore` to the chosen stack.

Before running a hosted batch:
1. Publish the generated repo to GitHub. Open a test PR so Actions publishes the `check` status.
2. Add a branch protection rule or ruleset for `main`: require a pull request, require the `check` status from GitHub Actions, and require PR branches to be up to date before merging. Keep bypass disabled for routine merges. The workflow alone does not block merges.
3. For each task PR, require both a passing CI check and a successful Codex review for its current head. The coordinator verifies the Codex result separately; it is not a GitHub status check.

## Test this template
Run `bash template-tests/smoke.sh` for local tests of hook feedback and the Codex wrapper with a stubbed CLI. The template repo also runs this in Actions.
For an end-to-end check, generate an app, open a PR with a failing `make check`, and confirm GitHub blocks the merge. Fix it, rerun review for the new head, and verify that the passing `check` permits the merge.

## Layout
- `CLAUDE.md`: project rules and orchestration for Claude
- `AGENTS.md`: review policy for Codex
- `.claude/settings.json`: permissions and hooks
- `.claude/review.sh` and `.claude/review-schema.json`: read-only Codex runner and review output format
- `.claude/hooks/`: enforcement scripts
- `.claude/agents/`: planner, implementer, reviewer, researcher
- `docs/`: requirements, decisions, specs, tasks
- `global/`: personal files for `~/.claude/` (removed by /kickoff)

## Hooks
| Hook | Event | Effect |
|---|---|---|
| main-no-edit | PreToolUse | Main session cannot edit outside `docs/` |
| main-no-bash-write | PreToolUse (Bash) | Main session cannot modify files through Bash |
| protect-files | PreToolUse | Blocks edits to secrets, applied migrations, hooks, settings |
| quality-gate | SubagentStop (implementer) | Gives one round of local `make check` feedback; required PR CI enforces the merge gate |
| critical-rules | SessionStart (compact) | Re-injects key rules after compaction |

Language-specific lint and test rules belong in the project's own tooling behind `make check`. Review still checks for disabled or weakened tests and unnecessary comments.
