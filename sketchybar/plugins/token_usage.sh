#!/bin/bash

NAME=${NAME:-token_usage}

if [[ "$SENDER" == mouse.clicked || "$SENDER" == mouse.exited.global ]]; then
  [[ "$SENDER" != mouse.clicked || "$BUTTON" == left ]] || exit 0
  if [ "${1:-}" != popup ]; then
    exec lockf -k -t 2 "${TMPDIR:-$HOME/Library/Caches}/sketchybar-token-usage.lock" "$0" popup
  fi
  if [ "$SENDER" = mouse.exited.global ] ||
    sketchybar --query "$NAME" | jq -e '.popup.drawing == "on"' >/dev/null; then
    exec sketchybar --set "$NAME" popup.drawing=off
  fi

  exec sketchybar --set "$NAME" popup.y_offset=1 popup.background.color=0x001c1c1e \
      popup.background.border_color=0x00ffffff popup.drawing=on \
    --set '/^token_usage\./' icon.color=0x00ffffff label.color=0x00ffffff \
    --animate sin 9 --set "$NAME" popup.y_offset=5 popup.background.color=0xf01c1c1e \
      popup.background.border_color=0x36ffffff \
    --set '/^token_usage\./' icon.color=0xffb5b5bb label.color=0xffffffff
fi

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

# Prepare both views at refresh time so the details open immediately.
LABELS=$(printf '%s\n' "$RESULT" | jq -r '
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

def remaining_percent:
  (.used_percent // .usedPercent) | if type == "number" then (100 - . | round) else null end;

def format_token:
  remaining_percent as $left |
  if $left == null then
    "--%"
  elif $left <= 0 then
    ((get_reset) // "0%")
  elif $left < 20 then
    (get_reset) as $reset |
    if $reset == null then "\($left)%" else "\($left)% \($reset)" end
  else
    "\($left)%"
  end;

def window_label($fallback):
  (.limit_window_seconds // ((.windowMinutes // .window_minutes) | numbers * 60) // 0) as $seconds |
  if ($seconds | type) != "number" or $seconds <= 0 then $fallback
  elif $seconds % 86400 == 0 then "\($seconds / 86400)d"
  elif $seconds % 3600 == 0 then "\($seconds / 3600)h"
  else "\(($seconds / 60) | round)m"
  end;

def format_details:
  "Reset \(get_reset // "—")";

(if type == "object" then .rate_limit else ([.[]? | select(.provider == "codex")] | first | .usage) end) as $u |
($u.secondary_window // $u.secondary) as $secondary |
($u.primary_window // $u.primary) as $primary |
[
  "\($secondary | format_token) · \($primary | format_token)",
  ($secondary | window_label("Secondary")),
  ($secondary | format_details),
  ($primary | window_label("Primary")),
  ($primary | format_details)
] | .[]
' 2>/dev/null)

{
  IFS= read -r LABEL
  IFS= read -r SECONDARY_WINDOW
  IFS= read -r SECONDARY_DETAILS
  IFS= read -r PRIMARY_WINDOW
  IFS= read -r PRIMARY_DETAILS
} <<< "$LABELS"

WINDOW_WIDTH=30
case "${SECONDARY_WINDOW:-Secondary}:${PRIMARY_WINDOW:-Primary}" in
  Secondary:*|*:Primary) WINDOW_WIDTH=58 ;;
esac

sketchybar --set "$NAME" label="${LABEL:---% · --%}" \
  --set '/^token_usage\./' icon.width="$WINDOW_WIDTH" \
  --set token_usage.secondary icon="${SECONDARY_WINDOW:-Secondary}" label="${SECONDARY_DETAILS:-Reset —}" \
  --set token_usage.primary icon="${PRIMARY_WINDOW:-Primary}" label="${PRIMARY_DETAILS:-Reset —}"
