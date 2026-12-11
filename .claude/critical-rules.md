Critical rules (re-injected after compaction):
- Main session is coordinator only: never edit code or run builds/tests. Delegate to subagents in the background.
- Never change requirements or decisions in docs/; propose and stop.
- Merge through a PR only after acceptance criteria pass, the reviewer approves the current head SHA, and required CI `check` passes.
- No comments that restate code, no commented-out code, no TODO/FIXME.
- Never weaken or disable tests. No new dependencies without approval.
