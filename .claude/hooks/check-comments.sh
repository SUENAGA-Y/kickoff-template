#!/bin/bash
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

case "$FILE_PATH" in
  *.java|*.kt|*.ts|*.tsx|*.js|*.jsx|*.swift|*.dart) ;;
  *) exit 0 ;;
esac
[ -f "$FILE_PATH" ] || exit 0

HITS=$(grep -nE '^\s*//\s*(TODO|FIXME|XXX)|^\s*//.*[;{}]\s*$' "$FILE_PATH")

if [ -n "$HITS" ]; then
  echo "Remove TODO/FIXME and commented-out code in $FILE_PATH:" >&2
  echo "$HITS" >&2
  exit 2
fi
exit 0
