#!/bin/bash

# Fetch usage
RESULT=$(/opt/homebrew/bin/codexbar usage --format json --no-color 2>/dev/null)

# Parse using jq
CODEX_SESSION_LEFT=$(echo "$RESULT" | jq -r '.[] | select(.provider == "codex") | .usage.primary.usedPercent | if . == null then "--" else (100 - .) | tostring end')
if [ "$CODEX_SESSION_LEFT" != "--" ]; then
    CODEX_SESSION_LEFT="${CODEX_SESSION_LEFT}%"
else
    CODEX_SESSION_LEFT="--%"
fi

CODEX_WEEKLY_LEFT=$(echo "$RESULT" | jq -r '.[] | select(.provider == "codex") | .usage.secondary.usedPercent | if . == null then "--" else (100 - .) | tostring end')
if [ "$CODEX_WEEKLY_LEFT" != "--" ]; then
    CODEX_WEEKLY_LEFT="${CODEX_WEEKLY_LEFT}%"
else
    CODEX_WEEKLY_LEFT="--%"
fi

sketchybar --set "$NAME" label="${CODEX_WEEKLY_LEFT} (${CODEX_SESSION_LEFT})"
