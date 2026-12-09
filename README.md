# kickoff-template

Template for AI-driven development with a coordinator + implementation harness (Claude Code or Pi) and Codex (review).

## One-time setup
1. Push this folder to GitHub as `SUENAGA-Y/kickoff-template`.
2. Copy the personal files for the harness you use. If a target file already exists, merge instead of overwriting.

   Claude Code:
   ```
   cp global/CLAUDE.md ~/.claude/CLAUDE.md
   mkdir -p ~/.claude/skills
   cp -r global/skills/kickoff ~/.claude/skills/
   ```

   Pi:
   ```
   cp global/CLAUDE.md ~/.pi/agent/AGENTS.md
   mkdir -p ~/.pi/agent/skills
   cp -r global/skills/kickoff ~/.pi/agent/skills/
   ```
3. Install `jq` and the Codex CLI.
4. Pi only: install the subagent extension that ships with Pi's examples:
   ```
   PI_PKG="$(npm root -g)/@earendil-works/pi-coding-agent/examples/extensions/subagent"
   mkdir -p ~/.pi/agent/extensions/subagent
   ln -sf "$PI_PKG/index.ts" ~/.pi/agent/extensions/subagent/index.ts
   ln -sf "$PI_PKG/agents.ts" ~/.pi/agent/extensions/subagent/agents.ts
   ```

## Start a new project
From the parent directory, run `/kickoff` in Claude Code or `/skill:kickoff` in Pi.

## Layout
- `CLAUDE.md`: project rules and orchestration (read by both Claude Code and Pi)
- `AGENTS.md`: review policy for Codex
- `.claude/settings.json`: permissions and hooks
- `.claude/review-schema.json`: output format for Codex reviews
- `.claude/hooks/`: enforcement scripts
- `.claude/agents/`: planner, implementer, reviewer, researcher
- `.pi/APPEND_SYSTEM.md`: Pi equivalents for the coordinator, plus critical rules
- `.pi/extensions/`: Pi enforcement extensions
- `.pi/agents/`: planner, implementer, reviewer, researcher for the Pi subagent tool
- `docs/`: requirements, decisions, specs, tasks
- `global/`: personal files for `~/.claude/` and `~/.pi/agent/` (removed by /kickoff)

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

## Pi extensions
| Extension | Event | Effect |
|---|---|---|
| context | before_agent_start | Uses `CLAUDE.md` as project context instead of the Codex `AGENTS.md` |
| guard | tool_call | main-no-edit, main-no-bash-write, protect-files, `.env` reads, force push, `rm -rf`, `sudo`; asks before `git push` |
| checks | tool_result | check-comments and check-tests |
| quality-gate | agent_before_settle (implementer) | Implementer retries until `make check` passes (max 3) |

Critical rules sit in `.pi/APPEND_SYSTEM.md`, which is part of the system prompt and survives compaction.
The main session is the interactive one (`tui`/`rpc` mode); subagents run in `json` mode.
Keep `.claude/agents/` and `.pi/agents/` in sync when changing agent prompts.
