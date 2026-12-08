#!/bin/bash
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')
FILE_PATH="${FILE_PATH//\\//}"

block() {
  echo "Blocked: $FILE_PATH is protected ($1). Ask the user if this change is required." >&2
  exit 2
}

for pattern in ".env" ".git/" "gradle/wrapper/" ".claude/hooks/" ".claude/settings.json"; do
  [[ "$FILE_PATH" == *"$pattern"* ]] && block "$pattern"
done

if [[ "$FILE_PATH" == *"db/migration/"* && -e "$FILE_PATH" ]]; then
  block "existing migration; add a new one instead"
fi

exit 0
