#!/bin/bash

sketchybar --add item battery right \
    --set battery update_freq=120 script="$PLUGIN_DIR/battery.sh" \
        popup.align=center popup.y_offset=5 \
        popup.background.color=0xf01c1c1e popup.background.corner_radius=12 \
        popup.background.border_width=1 popup.background.border_color="$BORDER_COLOR" \
    --subscribe battery system_woke power_source_change mouse.clicked mouse.exited.global \
    --add item battery.status popup.battery \
    --set battery.status icon.drawing=off padding_left=8 padding_right=8 \
        label.font="SF Pro:Semibold:13" label="Battery status unavailable"
