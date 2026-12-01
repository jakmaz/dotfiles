#!/bin/sh

PLUGIN_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}/plugins"
. "$PLUGIN_DIR/icon_map.sh"

if [ "$SENDER" = front_app_switched ]; then
    RUNTIME_DIR=${TMPDIR:-$HOME/Library/Caches}
    NOTICE_FILE="$RUNTIME_DIR/sketchybar-front-app.notice"
    if [ "${1:-}" != resize ]; then
        printf '%s\n' "$$" > "$NOTICE_FILE" || exit 1
        exec lockf -k -t 2 "$RUNTIME_DIR/sketchybar-front-app.lock" "$0" resize "$$"
    fi
    [ "$(cat "$NOTICE_FILE")" = "$2" ] || exit 0
fi

if [ -z "$INFO" ]; then
    INFO=$(osascript -e 'tell application "System Events" to name of first process whose frontmost is true' 2>/dev/null)
fi

__icon_map "$INFO"

if [ "$SENDER" = front_app_switched ]; then
    TARGET_FILE="$RUNTIME_DIR/sketchybar-front-app.target"
    printf '%s\n' "$INFO" "$icon_result" > "$TARGET_FILE" || exit 1
    trap 'rm -f "$TARGET_FILE"' EXIT
    NAME=apple_music SENDER=front_app_will_resize "$PLUGIN_DIR/apple_music.sh"
    [ "$(cat "$NOTICE_FILE")" = "$2" ] || exit 0

    # Let SketchyBar interpolate the actual glyph widths and move the next item with them.
    sketchybar --animate sin 11 --set "${NAME:-front_app}" label="$INFO" icon="$icon_result" || exit 1
    # Intrinsic text sizing uses temporary fixed widths until the resize settles.
    sleep 0.22
    rm -f "$TARGET_FILE"
    [ "$(cat "$NOTICE_FILE")" = "$2" ] || exit 0
    exec sketchybar --trigger front_app_updated
fi

sketchybar --set "${NAME:-front_app}" \
    label="$INFO" \
    icon="$icon_result" \
    --trigger front_app_updated
