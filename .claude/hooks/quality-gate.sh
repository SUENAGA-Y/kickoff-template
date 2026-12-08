#!/bin/bash
INPUT=$(cat)

if [ "$(echo "$INPUT" | jq -r '.stop_hook_active')" = "true" ]; then
  exit 0
fi

WORKDIR=$(echo "$INPUT" | jq -r '.cwd // empty')
cd "${WORKDIR:-$CLAUDE_PROJECT_DIR}" || exit 0

if ! OUTPUT=$(make check 2>&1); then
  echo "make check failed. Fix before finishing:" >&2
  echo "$OUTPUT" | tail -50 >&2
  exit 2
fi
exit 0
