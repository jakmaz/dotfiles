#!/bin/bash

sketchybar --add item token_usage right \
    --set token_usage icon=􀆿 \
    update_freq=300 \
    script="$PLUGIN_DIR/token_usage.sh"
