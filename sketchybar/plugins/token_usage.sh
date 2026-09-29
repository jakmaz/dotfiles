#!/bin/bash

# Fetch usage directly via curl with bearer token from ~/.codex/auth.json
AUTH_FILE="$HOME/.codex/auth.json"
RESULT=""

if [ -f "$AUTH_FILE" ]; then
  TOKEN=$(jq -r '.tokens.access_token // empty' "$AUTH_FILE" 2>/dev/null)
  if [ -n "$TOKEN" ]; then
    RESULT=$(curl -s --max-time 5 -H "Authorization: Bearer $TOKEN" "https://chatgpt.com/backend-api/wham/usage" 2>/dev/null)
  fi
fi

# Fall back to codexbar CLI if curl fails or returns an unauthenticated/invalid response
if [ -z "$RESULT" ] || ! echo "$RESULT" | jq -e '.rate_limit' >/dev/null 2>&1; then
  RESULT=$(/opt/homebrew/bin/codexbar usage --provider codex --format json --no-color 2>/dev/null)
fi

# Parse and format tokens using jq
LABEL=$(echo "$RESULT" | jq -r '
def parse_epoch:
  if . == null then
    null
  elif type == "number" then
    .
  elif type == "string" then
    try fromdateiso8601 catch null
  else
    null
  end;
def get_reset:
  ((.reset_at // .resetsAt) | parse_epoch) as $epoch |
  if $epoch != null then
    (now | strflocaltime("%Y-%m-%d")) as $today |
    ($epoch | strflocaltime("%Y-%m-%d")) as $resetDay |
    if $resetDay == $today then
      ($epoch | strflocaltime("%H:%M"))
    else
      ($epoch | strflocaltime("%a %H:%M"))
    end
  elif .resetDescription != null then
    (.resetDescription | gsub("\u202f"; " "))
  else
    null
  end;

def format_token:
  if . == null then
    "--%"
  else
    ((.used_percent // .usedPercent) | if . == null then null else (100 - . | round) end) as $left |
    if $left == null then
      "--%"
    elif $left <= 0 then
      ((get_reset) // "0%")
    elif $left < 20 then
      (get_reset) as $reset |
      if $reset != null then
        "\($left)% \($reset)"
      else
        "\($left)%"
      end
    else
      "\($left)%"
    end
  end;

(if type == "object" then .rate_limit else ([.[]? | select(.provider == "codex")] | first | .usage) end) as $u |
if $u == null then
  "--% · --%"
else
  (($u.secondary_window // $u.secondary) | format_token) as $sec |
  (($u.primary_window // $u.primary) | format_token) as $pri |
  "\($sec) · \($pri)"
end
' 2>/dev/null)

if [ -z "$LABEL" ]; then
  LABEL="--% · --%"
fi

sketchybar --set "${NAME:-token_usage}" label="$LABEL"
