#!/bin/bash

sketchybar --add item cpu right \
    --set cpu icon=􀫥 \
        update_freq=4 script="$PLUGIN_DIR/cpu.sh" \
        popup.align=center popup.y_offset=5 \
        popup.background.color=0xf01c1c1e popup.background.corner_radius=12 \
        popup.background.border_width=1 popup.background.border_color="$BORDER_COLOR" \
    --subscribe cpu mouse.clicked mouse.exited.global \
    --add graph cpu.history popup.cpu 90 \
    --add item cpu.memory popup.cpu \
    --add item cpu.swap popup.cpu \
    --add item cpu.process.1 popup.cpu \
    --add item cpu.process.2 popup.cpu \
    --add item cpu.process.3 popup.cpu \
    --set '/^cpu\./' padding_left=8 padding_right=8 icon.width=40 \
        icon.font="SF Pro:Semibold:13" label.font="SF Pro:Semibold:13" \
    --set cpu.history icon=CPU label="1 min" \
        graph.color=0xff89b4fa graph.fill_color=0x2089b4fa graph.line_width=1.5 \
        background.drawing=on background.height=18 \
    --set cpu.memory icon=RAM label="Memory usage unavailable" \
    --set cpu.swap icon=Swap drawing=off \
    --set '/^cpu\.process\./' drawing=off icon.width=50 label.width=205 label.max_chars=28
