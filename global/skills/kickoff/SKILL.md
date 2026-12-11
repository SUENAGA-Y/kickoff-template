---
name: kickoff
description: Scaffold a new project from my kickoff-template repository (CLAUDE.md, hooks, subagents, docs, CI). Use when starting a new project.
---
# Kickoff

Template: https://github.com/SUENAGA-Y/kickoff-template

## 1. Ask
Ask the user these in one message and wait for answers:
- Project name (used as directory name)
- What it does, in one or two sentences
- Stack (language, runtime or SDK version, framework, and package manager as applicable) and main libraries
- Where it will run or be deployed

## 2. Copy the template
Use a new direct child directory. Reject a name containing a path separator, an empty name, `.` or `..`.
Set `name` to the validated directory name and run:
```
git clone --depth 1 -- https://github.com/SUENAGA-Y/kickoff-template "./$name" &&
cd "./$name" &&
rm -rf .git global template-tests README.md
```

## 3. Generate the app skeleton
- Use the chosen stack's official generator if it has one; otherwise create a minimal runnable skeleton.
  Preserve the template's agent settings, docs, and CI workflow when copying in generated files.
- Merge the stack's ignore rules into `.gitignore` without removing the template's entries.
- Set `make check` to run tests and any agreed format, lint, or type checks using the stack's own tools.
  Checks must fail on errors and must not rewrite files. Do not add a dependency just to fill a check category.
- Ask before adding any library or check tool the user did not name.
- If the test runner needs a "pass with no tests" option for the empty skeleton,
  note in the report that the first task must add a real test and remove that option.

## 4. Fill placeholders
Replace in `CLAUDE.md` and `docs/requirements.md`:
`{{PROJECT_NAME}}`, `{{PURPOSE}}`, `{{STACK}}` (with exact versions), `{{RUN_COMMAND}}`.
In `.github/workflows/check.yml`, remove the `template-smoke` job and the repository-name condition on `check`.
At the setup comment, add any steps needed to install the chosen toolchain and project dependencies before `make check`.
Use the same toolchain version as the app and the lockfile when the ecosystem provides one. Choose a runner that supports the stack.
Remove the setup comment after configuration. Keep the job ID `check`, the pull request trigger, and the `make check` step.

## 5. Draft first docs
- `docs/requirements.md`: fill Goal and Users from the answers. Leave the rest for the user.
- `docs/decisions/0001-stack.md` from `_template.md`: record the stack choice, status `proposed`.

## 6. Verify
- `chmod +x .claude/hooks/*.sh`
- Check `jq` is installed.
- Run `make check` and confirm it passes on the empty skeleton.
- Verify CI uses the chosen toolchain and runs `make check` on pull requests.
- Tell the user to run `/hooks` and confirm the hooks are listed.

## 7. Commit
```
git init -b main
git add -A
git commit -m "chore: initial scaffold"
```

## 8. Report
In 3 lines: what was created, `make check` result, and next steps: complete Must have / Out of scope,
accept ADR-0001, and publish to GitHub with a rule on `main` requiring an up-to-date pull request and the `check` status from GitHub Actions.
Do not configure the remote or rules without user approval. Do not start batch merges until they are configured.
