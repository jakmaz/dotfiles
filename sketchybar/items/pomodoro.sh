#!/bin/bash

sketchybar --add item pomodoro right \
    --set pomodoro update_freq=1 \
    icon.width=28 icon.align=center \
    label.font.features=tnum label.width=0 label.color=0x00ffffff \
    script="$PLUGIN_DIR/pomodoro.sh" \
    --subscribe pomodoro mouse.clicked
