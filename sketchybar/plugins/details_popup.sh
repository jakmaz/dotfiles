#!/bin/bash

ITEM=$1
[[ "$SENDER" != mouse.clicked || "$BUTTON" == left ]] || exit 0

if [ "${2:-}" != popup ]; then
  exec lockf -k -t 2 "${TMPDIR:-$HOME/Library/Caches}/sketchybar-details-popup.lock" "$0" "$ITEM" popup
fi

if [ "$SENDER" = mouse.exited.global ] ||
  sketchybar --query "$ITEM" | jq -e '.popup.drawing == "on"' >/dev/null; then
  exec sketchybar --set "$ITEM" popup.drawing=off
fi

case "$ITEM" in
  calendar|cpu|token_usage|wifi) NAME="$ITEM" SENDER=popup_opening "${0%/*}/$ITEM.sh" ;;
esac

# Keep one details panel open at a time.
ROWS="/^${ITEM}\\./"
exec sketchybar --set battery popup.drawing=off --set token_usage popup.drawing=off \
  --set cpu popup.drawing=off --set wifi popup.drawing=off --set calendar popup.drawing=off \
  --set "$ITEM" popup.y_offset=1 popup.background.color=0x001c1c1e \
    popup.background.border_color=0x00ffffff popup.drawing=on \
  --set "$ROWS" icon.color=0x00ffffff label.color=0x00ffffff \
  --animate sin 9 --set "$ITEM" popup.y_offset=5 popup.background.color=0xf01c1c1e \
    popup.background.border_color=0x36ffffff \
  --set "$ROWS" icon.color=0xffb5b5bb label.color=0xffffffff
