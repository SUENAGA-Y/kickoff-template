#!/bin/bash
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')
FILE_PATH="${FILE_PATH//\\//}"

block() {
  echo "Blocked: $FILE_PATH is protected ($1). Ask the user if this change is required." >&2
  exit 2
}

for pattern in ".env" ".git/" "gradle/wrapper/" ".claude/hooks/" ".claude/settings.json" ".pi/extensions/" ".pi/settings.json"; do
  [[ "$FILE_PATH" == *"$pattern"* ]] && block "$pattern"
done

for dir in "db/migration/" "prisma/migrations/" "drizzle/" "migrations/"; do
  if [[ "$FILE_PATH" == *"$dir"* && -e "$FILE_PATH" ]]; then
    block "existing migration; add a new one instead"
  fi
done

exit 0
