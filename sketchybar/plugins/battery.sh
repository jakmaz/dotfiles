#!/bin/bash

# Get battery information
BATTERY_INFO=$(pmset -g batt)

# Extract percentage
PERCENTAGE=$(echo "$BATTERY_INFO" | grep -oEo '[0-9]+%' | tr -d '%')
if [ -z "$PERCENTAGE" ]; then
    PERCENTAGE=0
fi

# Check for low power mode
COLOR=0xffffffff
if pmset -g | grep -q "lowpowermode.*1"; then
    COLOR=0xffe5c07b # Yellow for low power mode
fi

# Check the active power source.
AC_ICON="􀢋"
if echo "$BATTERY_INFO" | grep -q "AC Power"; then
    ICON="$AC_ICON"
elif [ "$PERCENTAGE" -ge 90 ]; then
    ICON="􀛨"
elif [ "$PERCENTAGE" -ge 65 ]; then
    ICON="􀺸"
elif [ "$PERCENTAGE" -ge 40 ]; then
    ICON="􀺶"
elif [ "$PERCENTAGE" -ge 20 ]; then
    ICON="􀛪"
else
    ICON="􀛪"
    COLOR=0xffe06c75 # Red for very low battery
fi

battery=(--set "$NAME" icon="$ICON" label="${PERCENTAGE}%" label.color="$COLOR")

# Skip the highlight when SketchyBar initializes or refreshes an existing AC state.
if [ "$SENDER" = power_source_change ] && [ "$ICON" = "$AC_ICON" ] &&
    sketchybar --query "$NAME" | jq -e --arg ac "$AC_ICON" '.icon.value | length > 0 and . != $ac' >/dev/null; then
    battery+=(--animate sin 5 --set "$NAME" icon.color=0xff98c379
              --animate sin 10 --set "$NAME" icon.color="$COLOR")
else
    battery+=(icon.color="$COLOR")
fi

sketchybar "${battery[@]}"
