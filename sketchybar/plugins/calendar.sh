#!/bin/bash

# Format: "Mon 17 Mar 14:30"
DATE_STRING=$(date "+%a %d %b %H:%M")
sketchybar --set "$NAME" label="$DATE_STRING"
