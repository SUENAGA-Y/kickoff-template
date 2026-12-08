#!/bin/bash
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

case "$FILE_PATH" in
  */test/*|*Test.*|*Tests.*|*.test.*|*.spec.*) ;;
  *) exit 0 ;;
esac
[ -f "$FILE_PATH" ] || exit 0

HITS=$(grep -nE '@Disabled|@Ignore|\.skip\(|xit\(|xdescribe\(|assumeTrue\(false\)' "$FILE_PATH")

if [ -n "$HITS" ]; then
  echo "Disabling tests is not allowed in $FILE_PATH. Fix the code or report why the test is wrong:" >&2
  echo "$HITS" >&2
  exit 2
fi
exit 0
