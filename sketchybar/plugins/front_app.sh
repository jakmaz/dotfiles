#!/bin/sh

source "${CONFIG_DIR:-$HOME/.config/sketchybar}/plugins/icon_map.sh" 2>/dev/null

if [ -z "$INFO" ]; then
    INFO=$(osascript -e 'tell application "System Events" to name of first process whose frontmost is true' 2>/dev/null)
fi

__icon_map "$INFO"

sketchybar --set "${NAME:-front_app}" \
    label="$INFO" \
    icon="$icon_result" \
    --trigger front_app_updated
