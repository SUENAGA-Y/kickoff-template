#!/bin/bash
INPUT=$(cat)

# Give one round of local feedback; the required PR status check gates merges.
if [ "$(echo "$INPUT" | jq -r '.stop_hook_active')" = "true" ]; then
  exit 0
fi

WORKDIR=$(echo "$INPUT" | jq -r '.cwd // empty')
cd "${WORKDIR:-$CLAUDE_PROJECT_DIR}" || {
  echo "Could not enter the task directory to run make check. Report the check as failed." >&2
  exit 2
}

if ! OUTPUT=$(make check 2>&1); then
  echo "Local make check failed. Fix it or report the task as blocked:" >&2
  echo "$OUTPUT" | tail -50 >&2
  exit 2
fi
exit 0
