#!/bin/bash

NAME=${NAME:-token_usage}

if [[ "$SENDER" == mouse.clicked || "$SENDER" == mouse.exited.global ]]; then
  exec "${0%/*}/details_popup.sh" "$NAME"
fi

TOKEN_USAGE_RUNTIME_DIR=${TMPDIR:-$HOME/Library/Caches}
RESET_FILE="$TOKEN_USAGE_RUNTIME_DIR/sketchybar-token-resets.json"
CLOCK_FORMAT='
def local_reset_time($now):
  . as $epoch |
  if ($epoch | strflocaltime("%Y-%m-%d")) == ($now | strflocaltime("%Y-%m-%d")) then
    strflocaltime("%H:%M")
  else
    strflocaltime("%a %H:%M")
  end;
'

render_reset_details() {
  local details secondary_left secondary_time primary_left primary_time
  details=$(jq -nr --argjson epochs "${1:-[]}" "$CLOCK_FORMAT"'
    def time_until($now):
      (. - $now) as $seconds |
      ($seconds / 60 | floor) as $minutes |
      if $seconds <= 0 then "Now"
      elif $minutes < 1 then "<1m"
      elif $minutes < 60 then "\($minutes)m"
      elif $minutes < 1440 then "\(($minutes / 60) | floor)h \($minutes % 60)m"
      else "\(($minutes / 1440) | floor)d \((($minutes % 1440) / 60) | floor)h"
      end;

    now as $now |
    ($epochs[0], $epochs[1]) |
    if type == "number" then time_until($now), local_reset_time($now)
    else "—", "—"
    end
  ' 2>/dev/null)
  shift
  {
    IFS= read -r secondary_left
    IFS= read -r secondary_time
    IFS= read -r primary_left
    IFS= read -r primary_time
  } <<< "$details"
  sketchybar "$@" \
    --set token_usage.secondary icon="${secondary_left:-—}" label="${secondary_time:-—}" \
    --set token_usage.primary icon="${primary_left:-—}" label="${primary_time:-—}"
}

if [ "$SENDER" = popup_opening ]; then
  render_reset_details "$(cat "$RESET_FILE" 2>/dev/null)"
  exit $?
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

# Cache only the reset timestamps for the click handler.
SUMMARY=$(printf '%s\n' "$RESULT" | jq -r "$CLOCK_FORMAT"'
def reset_epoch:
  (.reset_at // .resetsAt) |
  if type == "number" and . > 0 then .
  elif type == "string" then try (sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601) catch null
  else null
  end;
def get_reset:
  reset_epoch as $epoch |
  if $epoch != null then
    $epoch | local_reset_time(now)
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

(if type == "object" then .rate_limit else ([.[]? | select(.provider == "codex")] | first | .usage) end) as $u |
($u.secondary_window // $u.secondary) as $secondary |
($u.primary_window // $u.primary) as $primary |
"\($secondary | format_token) · \($primary | format_token)",
([($secondary | reset_epoch), ($primary | reset_epoch)] | @json)
' 2>/dev/null)

{
  IFS= read -r LABEL
  IFS= read -r RESET_EPOCHS
} <<< "$SUMMARY"

if RESET_TEMP=$(mktemp "$TOKEN_USAGE_RUNTIME_DIR/sketchybar-token-resets.XXXXXX"); then
  printf '%s\n' "${RESET_EPOCHS:-[]}" > "$RESET_TEMP" && mv -f "$RESET_TEMP" "$RESET_FILE"
  rm -f "$RESET_TEMP"
fi

render_reset_details "$RESET_EPOCHS" --set "$NAME" label="${LABEL:---% · --%}"
