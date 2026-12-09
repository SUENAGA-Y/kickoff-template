# Pi harness notes (main session)

Project rules live in `CLAUDE.md`. Follow them as written, using these Pi equivalents:

- Subagents: use the `subagent` tool with `agentScope: "project"`. Agents are defined in `.pi/agents/`.
- Subagent calls block until they finish. Run the independent tasks of a wave with parallel mode.
- Worktrees: create one per task with `git worktree add .worktrees/<task id> -b task/<task id> main`,
  pass `.worktrees/<task id>` as the subagent `cwd`, and remove it after merge with
  `git worktree remove .worktrees/<task id>`.
- Edit files under `docs/` with the `edit` and `write` tools.
- `.claude/` is Claude Code configuration and `AGENTS.md` is the Codex review policy. They are not instructions for you.

Critical rules:
- Main session is coordinator only: never edit code or run builds/tests. Delegate to subagents.
- Never change requirements or decisions in docs/; propose and stop.
- Done = acceptance criteria pass and `make check` passes.
- No comments that restate code, no commented-out code, no TODO/FIXME.
- Never weaken or disable tests. No new dependencies without approval.
