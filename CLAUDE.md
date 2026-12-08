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
  Never edit code, run builds, or run tests. May edit files under `docs/`.
- `planner`: turns specs into task files.
- `implementer`: implements exactly one task file.
- `reviewer`: runs Codex review and triages findings.
- `researcher`: read-only investigation.
- Run subagents in the background so the main session stays available.
- Run each implementer in its own git worktree.

## Delegation
- Every delegation includes: goal, task/spec file paths, constraints, definition of done.
- Subagents never guess on ambiguity. They stop and return questions; relay them to the user.
- Report to the user in 3 lines max: what changed, check result, open questions.

## Workflow
1. Requirements and decisions are fixed by the user. Never change them; propose and stop.
2. Build one vertical slice first, then revise the remaining tasks.
3. For each feature: plan first, wait for approval, then implement.
4. Small fixes may go straight to `implementer` without a full plan.

## Batch execution
- Execute tasks in dependency waves; parallelize within a wave using worktrees.
- Tasks touching shared files (config, routing, migrations, build files) never run in parallel.
- Per task: implement -> `make check` -> review -> triage -> merge.
- A task is done only when acceptance criteria pass and review has no must-fix items.
- Send a task back to implementer at most 2 times, then mark it blocked and continue with independent tasks.
- Stop the run and ask the user if:
  - a spec or decision must change
  - a blocked task has dependents
  - the same failure pattern appears in 2+ tasks
- Update `docs/tasks/STATUS.md` after every task.
- Limit one run to about 5-10 tasks, then hand over for acceptance.

## Project rules
- Do not add dependencies without user approval.
- Do not modify or weaken existing tests without reporting why. Never disable tests.
- Irreversible operations (DB migrations already applied, external writes) need user approval.
