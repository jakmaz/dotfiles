#!/bin/bash

sketchybar --add event apple_music_change com.apple.iTunes.playerInfo \
    --add event apple_music_fade_finished \
    --add event front_app_updated \
    --add item apple_music center \
    --add item apple_music_laptop left \
    --set '/^apple_music/' drawing=off display=0 icon="󰝚 " \
        icon.color=0x00ffffff label.color=0x00ffffff script="$PLUGIN_DIR/apple_music.sh" \
    --set apple_music_laptop padding_left=10 icon.drawing=off \
    --subscribe apple_music apple_music_change apple_music_fade_finished display_change \
        front_app_updated system_woke mouse.clicked mouse.entered mouse.exited \
    --subscribe apple_music_laptop mouse.clicked mouse.entered mouse.exited
