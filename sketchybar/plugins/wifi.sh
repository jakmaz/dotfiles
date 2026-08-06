#!/bin/bash

# Check WiFi status by checking for assigned IP address
if ipconfig getifaddr en0 >/dev/null 2>&1; then
    ICON="􀙇"
else
    ICON="􀙈"
fi

sketchybar --set "$NAME" icon="$ICON"
