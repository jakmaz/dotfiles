#!/bin/bash

# Initialization
sketchybar --add item cpu right \
    --set cpu icon=􀫥 \
              update_freq=4 \
              script="$PLUGIN_DIR/cpu.sh"
