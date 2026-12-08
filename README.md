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
Run `/kickoff` in Claude Code from the parent directory.

## Layout
- `CLAUDE.md`: project rules and orchestration for Claude
- `AGENTS.md`: review policy for Codex
- `.claude/settings.json`: permissions and hooks
- `.claude/review-schema.json`: output format for Codex reviews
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
| check-comments | PostToolUse | Flags TODO/FIXME and commented-out code |
| check-tests | PostToolUse | Flags disabled tests |
| quality-gate | SubagentStop (implementer) | Implementer cannot finish until `make check` passes |
| critical-rules | SessionStart (compact) | Re-injects key rules after compaction |
