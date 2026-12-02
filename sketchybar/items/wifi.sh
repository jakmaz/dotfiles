#!/bin/bash

sketchybar --add item wifi right \
    --set wifi update_freq=10 script="$PLUGIN_DIR/wifi.sh" label.drawing=off \
        popup.align=center popup.y_offset=5 \
        popup.background.color=0xf01c1c1e popup.background.corner_radius=12 \
        popup.background.border_width=1 popup.background.border_color="$BORDER_COLOR" \
    --subscribe wifi wifi_change system_woke mouse.clicked mouse.exited.global \
    --add item wifi.traffic popup.wifi \
    --add item wifi.signal popup.wifi \
    --add item wifi.network popup.wifi \
    --add item wifi.address popup.wifi \
    --set '/^wifi\./' padding_left=8 padding_right=8 icon.align=left icon.width=46 label.align=left \
        icon.font="SF Pro:Semibold:13" label.font="SF Pro:Semibold:13" \
    --set wifi.traffic drawing=off updates=when_shown update_freq=1 \
        icon=Traffic label="↓ — · ↑ — Mb/s" \
    --set wifi.signal drawing=off icon=Signal \
    --set wifi.network drawing=off icon="Wi-Fi" \
    --set wifi.address icon=IP icon.drawing=off label="Not connected"

