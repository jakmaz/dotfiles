#!/bin/bash

sketchybar --add item front_app left \
    --set front_app \
    icon.font="sketchybar-app-font:Regular:13.0" \
    padding_left=10 \
    padding_right=12 \
    width=dynamic \
    script="$PLUGIN_DIR/front_app.sh" \
    --subscribe front_app front_app_switched
