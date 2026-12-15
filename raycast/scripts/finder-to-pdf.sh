#!/bin/zsh

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Finder Selection to PDF
# @raycast.mode silent

# Optional parameters:
# @raycast.icon images/file.png
# @raycast.iconDark images/file-dark.png
# @raycast.packageName Press
# @raycast.argument1 { "type": "text", "placeholder": "Title (optional)", "optional": true }
# @raycast.argument2 { "type": "dropdown", "placeholder": "Style (default: branded)", "optional": true, "data": [{"title": "Default (branded)", "value": "default"}, {"title": "Plain (no logo)", "value": "plain"}] }
# @raycast.argument3 { "type": "dropdown", "placeholder": "After (default: copy)", "optional": true, "data": [{"title": "Copy PDF to clipboard", "value": "copy"}, {"title": "Reveal in Finder", "value": "reveal"}, {"title": "Open in Preview", "value": "open"}] }

set -euo pipefail
export PATH="/opt/homebrew/bin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin"

title="${1:-}"
style="${2:-default}"
after="${3:-copy}"

selected="$(osascript -e 'tell application "Finder"' -e 'set sel to selection' -e 'if (count of sel) = 0 then return ""' -e 'return POSIX path of (item 1 of sel as alias)' -e 'end tell')"

if [[ -z "$selected" ]]; then
  echo "No file selected in Finder"
  exit 1
fi

if [[ ! -f "$selected" ]]; then
  echo "Selection is not a regular file"
  exit 1
fi

ext="${selected:e:l}"
case "$ext" in
  md|markdown|txt) ;;
  *)
    echo "Unsupported file type: .${ext} (expected .md or .txt)"
    exit 1
    ;;
esac

args=("$selected")
[[ -n "$title" ]] && args+=(--title "$title")
[[ "$style" == "plain" ]] && args+=(--plain)
[[ "$ext" == "txt" ]] && args+=(--raw)

case "$after" in
  reveal)
    args+=(--reveal --no-copy)
    ;;
  open)
    args+=(--open --no-copy)
    ;;
esac

out="$(press.nu "${args[@]}")"
case "$after" in
  reveal) echo "Revealed: ${out:t}" ;;
  open) echo "Opened: ${out:t}" ;;
  *) echo "Copied PDF: ${out:t}" ;;
esac
