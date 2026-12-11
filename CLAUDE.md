# {{PROJECT_NAME}}

{{PURPOSE}}

## Stack
{{STACK}}

Use these versions. Check official docs for APIs instead of relying on memory.

## Commands
- Check everything: `make check`
- Run app: `{{RUN_COMMAND}}`

## Key docs
- Requirements: `docs/requirements.md`
- Decisions (ADR): `docs/decisions/`
- Specs: `docs/specs/`
- Tasks: `docs/tasks/` (progress in `docs/tasks/STATUS.md`)

## Roles
- Main session: coordinator only. Talk with the user, clarify, plan, delegate, report.
  Never edit code, run builds, or run tests.
  Edit files under `docs/` yourself with the Edit/Write tools (requirements, decisions, tasks, STATUS).
  Do not delegate docs edits. Do not modify files through Bash.
- `planner`: reads specs and returns task drafts and dependency waves for the main session to record.
- `implementer`: implements exactly one task file.
- `reviewer`: runs Codex review and triages findings.
- `researcher`: read-only investigation.
- Run subagents in the background so the main session stays available.
- Run each implementer in its own git worktree.

## Delegation
- Every delegation includes: goal, task/spec file paths, constraints, definition of done.
- Subagents never guess on ambiguity. They stop and return questions; relay them to the user.
- Report to the user in 3 lines max: what changed, check result, open questions.
- To `reviewer`, pass facts only (task/spec files, task worktree, current `origin/main` SHA, what changed and why).
  Never tell it how to classify findings or what not to flag.

## Workflow
1. Requirements and decisions are fixed by the user. Never change them; propose and stop.
2. Build one vertical slice first, then revise the remaining tasks.
3. For each feature: plan first, wait for approval, then implement.
4. Small fixes may go straight to `implementer` without a full plan.

## Batch execution
- Execute tasks in dependency waves; parallelize within a wave using worktrees.
- Merge approved specs and task files through a docs-only PR before starting their implementation.
  If no GitHub remote is configured, ask the user to publish it before starting a batch.
- Before starting a task, fetch `origin/main` and confirm its task/spec files and every task in its `Depends on` are merged there.
  Start its worktree from that updated base.
- Tasks touching shared files (config, routing, migrations, build files) never run in parallel.
- Per task: implement -> local `make check` -> Codex review and triage -> PR -> required CI `check` -> merge.
- Merge only through a PR, with acceptance criteria met, reviewer verdict `approve` for the current PR head SHA,
  and the required GitHub Actions `check` passing. If the head changes, review it again.
  Do not merge when CI is missing or failing, or branch protection has not been set up. If review is
  unavailable, mark the task blocked; do not send it back as an implementation failure.
- Send a task back to implementer at most 2 times, then mark it blocked and continue with independent tasks.
- Stop the run and ask the user if:
  - a spec or decision must change
  - a blocked task has dependents
  - the same failure pattern appears in 2+ tasks
- Update `docs/tasks/STATUS.md` after every task. Commit status updates on a docs branch
  and publish them through a docs-only PR, not a direct push to `main`.
- Limit one run to about 5-10 tasks, then hand over for acceptance.

## Project rules
- Do not add dependencies without user approval.
- Do not modify or weaken existing tests without reporting why. Never disable tests.
- Never keep a "pass with no tests" option once a real test exists.
- Irreversible operations (DB migrations already applied, external writes) need user approval.
