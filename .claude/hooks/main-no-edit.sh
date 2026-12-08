#!/bin/bash
INPUT=$(cat)
AGENT_ID=$(echo "$INPUT" | jq -r '.agent_id // empty')
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')

if [ -n "$AGENT_ID" ]; then
  exit 0
fi

case "$FILE_PATH" in
  */docs/*|docs/*) exit 0 ;;
esac

echo "Main session must not edit code ($FILE_PATH). Delegate to a subagent." >&2
exit 2
