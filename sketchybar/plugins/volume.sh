#!/bin/bash

# Handle click events for mute toggle
if [ "$SENDER" = "mouse.clicked" ]; then
    if [ "$BUTTON" = "right" ]; then
        # Right click: Toggle mute
        osascript -e '
        tell application "System Events"
            set currentMute to (output muted of (get volume settings))
            if currentMute then
                set volume output muted false
            else
                set volume output muted true
            end if
        end tell
        '
        # Exit immediately - let system volume_change event handle the display update
        exit 0
    fi
fi

# Check if AirPods are connected
AIRPODS_CONNECTED=false
if system_profiler SPBluetoothDataType 2>/dev/null | awk '/Connected:/{flag=1; next} /Not Connected:/{flag=0; next} flag' | grep -qi "airpods"; then
    AIRPODS_CONNECTED=true
fi

if [ "$AIRPODS_CONNECTED" = true ]; then
    sketchybar --set "$NAME" icon="􀪷" label=""
    exit 0
fi

# Get volume level and mute state
if [ "$SENDER" = "volume_change" ]; then
    VOLUME=$INFO
else
    VOLUME=$(osascript -e "output volume of (get volume settings)" | tr -d ' ')
fi

MUTED=$(osascript -e "output muted of (get volume settings)" | tr -d ' ')

if [ "$MUTED" = "true" ]; then
    ICON="􀊣"
elif [ "$VOLUME" -ge 80 ]; then
    ICON="􀊩"
elif [ "$VOLUME" -ge 60 ]; then
    ICON="􀊧"
elif [ "$VOLUME" -ge 30 ]; then
    ICON="􀊥"
elif [ "$VOLUME" -ge 1 ]; then
    ICON="􀊡"
else
    ICON="􀊣"
fi

sketchybar --set "$NAME" icon="$ICON" label=""
