#!/bin/bash

# Initialization
sketchybar --add item apple left

# Config
sketchybar --set apple icon=􀣺 label.drawing=off

# Overrides of default settings
sketchybar --set apple icon.padding_right=6

# Small space between apple pill and front app pill
sketchybar --add item apple_spacer left \
           --set apple_spacer width=6 \
                              padding_left=0 \
                              padding_right=0 \
                              icon.drawing=off \
                              label.drawing=off \
                              background.drawing=off
