#!/bin/bash

sketchybar --add item token_usage right \
    --set token_usage icon=􀆿 \
        update_freq=300 script="$PLUGIN_DIR/token_usage.sh" \
        popup.align=center popup.y_offset=5 \
        popup.background.color=0xf01c1c1e popup.background.corner_radius=12 \
        popup.background.border_width=1 popup.background.border_color="$BORDER_COLOR" \
    --subscribe token_usage mouse.clicked mouse.exited.global \
    --add item token_usage.secondary popup.token_usage \
    --add item token_usage.primary popup.token_usage \
    --set '/^token_usage\./' padding_left=8 padding_right=8 icon.width=58 \
        icon.font="SF Pro:Semibold:13" label.font="SF Pro:Semibold:13" \
        label="Reset —" \
    --set token_usage.secondary icon=Secondary \
    --set token_usage.primary icon=Primary
