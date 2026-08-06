#!/bin/bash

sketchybar --add item volume right \
    --set volume script="$PLUGIN_DIR/volume.sh" \
    label.drawing=off \
    click_script="$PLUGIN_DIR/volume.sh" \
    --subscribe volume volume_change mouse.clicked bluetooth_update system_woke
