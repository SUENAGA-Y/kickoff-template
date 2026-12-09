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
- Stack (e.g. Java 21 + Spring Boot, native mobile, web frontend) and main libraries
- Where it will run or be deployed

## 2. Copy the template
```
git clone --depth 1 https://github.com/SUENAGA-Y/kickoff-template <name>
cd <name>
rm -rf .git global README.md
```

## 3. Generate the app skeleton
- Spring Boot: generate with Spring Initializr into the project root
  (Gradle, Java version from the answers, dependencies the user named).
  Add ArchUnit as a test dependency with one layering rule test.
  Set `make check` to `./gradlew check`.
- Other stacks: use the official generator, then set `make check` to run
  format check, lint, type check, and tests in one command.
- Ask before adding any library the user did not name.
- If the test runner needs a "pass with no tests" option for the empty skeleton,
  note in the report that the first task must add a real test and remove that option.

## 4. Fill placeholders
Replace in `CLAUDE.md` and `docs/requirements.md`:
`{{PROJECT_NAME}}`, `{{PURPOSE}}`, `{{STACK}}` (with exact versions), `{{RUN_COMMAND}}`.
Update the CI workflow for the stack if it is not Java.

## 5. Draft first docs
- `docs/requirements.md`: fill Goal and Users from the answers. Leave the rest for the user.
- `docs/decisions/0001-stack.md` from `_template.md`: record the stack choice, status `proposed`.

## 6. Verify
- `chmod +x .claude/hooks/*.sh`
- Check `jq` is installed.
- Run `make check` and confirm it passes on the empty skeleton.
- Claude Code: tell the user to run `/hooks` and confirm the hooks are listed.
- Pi: tell the user to start `pi` in the project, accept project trust (`/trust`),
  and confirm the four extensions in `.pi/extensions/` are loaded.

## 7. Commit
```
git init
git add -A
git commit -m "chore: initial scaffold"
```

## 8. Report
In 3 lines: what was created, `make check` result, what the user should fill next
(requirements Must have / Out of scope, then accept ADR-0001).
