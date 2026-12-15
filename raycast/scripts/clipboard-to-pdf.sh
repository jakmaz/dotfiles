#!/bin/zsh

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Clipboard to PDF
# @raycast.mode silent

# Optional parameters:
# @raycast.icon images/clipboard.png
# @raycast.iconDark images/clipboard-dark.png
# @raycast.packageName Press
# @raycast.argument1 { "type": "text", "placeholder": "Title (optional)", "optional": true }
# @raycast.argument2 { "type": "dropdown", "placeholder": "Mode (default: branded)", "optional": true, "data": [{"title": "Default (branded)", "value": "default"}, {"title": "Plain (no logo)", "value": "plain"}, {"title": "Raw text", "value": "raw"}, {"title": "Plain + Raw text", "value": "plain-raw"}] }
# @raycast.argument3 { "type": "text", "placeholder": "Date (e.g. today)", "optional": true }

set -euo pipefail
export PATH="/opt/homebrew/bin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin"

title="${1:-}"
mode="${2:-default}"
doc_date="${3:-}"

args=(--clip)
[[ -n "$title" ]] && args+=(--title "$title")
[[ -n "$doc_date" ]] && args+=(--date "$doc_date")

case "$mode" in
  plain)
    args+=(--plain)
    ;;
  raw)
    args+=(--raw)
    ;;
  plain-raw)
    args+=(--plain --raw)
    ;;
esac

out="$(press.nu "${args[@]}")"
echo "Copied PDF: ${out:t}"
