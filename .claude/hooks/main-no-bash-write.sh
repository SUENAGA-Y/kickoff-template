#!/bin/bash
INPUT=$(cat)
AGENT_ID=$(echo "$INPUT" | jq -r '.agent_id // empty')
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

[ -n "$AGENT_ID" ] && exit 0

STRIPPED=$(echo "$COMMAND" | sed -E 's#[0-9&]*>>?[[:space:]]*/dev/null##g; s#[0-9]>&[0-9]##g')

if echo "$STRIPPED" | grep -qE '(^|[^-])>|sed[[:space:]]+(-[a-zA-Z]*[[:space:]]+)*-i|perl[[:space:]]+-[a-z]*i|(^|[;&|[:space:]])(tee|mv|cp|rm|touch|truncate|install)[[:space:]]'; then
  echo "Main session must not modify files through Bash. Use the Edit/Write tools for docs/, and delegate code changes to a subagent." >&2
  exit 2
fi
exit 0
