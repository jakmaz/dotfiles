#!/bin/bash

week_rows=()
for week in 1 2 3 4 5 6; do
    week_rows+=(--add item "calendar.week.$week" popup.calendar)
done

# The popup height is the minimum row height. Date rows use a taller background.
sketchybar --add item calendar right \
    --set calendar icon=􀉉 padding_right=10 update_freq=30 script="$PLUGIN_DIR/calendar.sh" \
        popup.align=right popup.y_offset=5 popup.height=8 \
        popup.background.color=0xf01c1c1e popup.background.corner_radius=12 \
        popup.background.border_width=1 popup.background.border_color="$BORDER_COLOR" \
    --subscribe calendar mouse.clicked mouse.exited.global \
    --add item calendar.padding.top popup.calendar \
    --add item calendar.weekdays popup.calendar \
    "${week_rows[@]}" \
    --add item calendar.padding.bottom popup.calendar \
    --set '/^calendar\./' width=212 align=left padding_left=8 padding_right=8 \
        icon.drawing=off label.font="Menlo:Regular:12" label.padding_left=4 \
    --set '/^calendar\.padding\./' label.drawing=off \
    --set calendar.weekdays background.drawing=on background.height=23 \
        icon.drawing=on icon.font="Menlo:Regular:12" \
        icon.padding_left=4 icon=" Mo  Tu  We  Th  Fr  Sa  Su " label.drawing=off \
    --set '/^calendar\.week\./' background.drawing=on background.height=23 \
        icon.font="Menlo:Regular:12" icon.width=20 icon.align=left \
        icon.highlight=on icon.highlight_color=0xffffffff \
        icon.background.drawing=on icon.background.height=20 \
        icon.background.corner_radius=10 icon.background.color=0xff304862
