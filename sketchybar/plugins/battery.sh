#!/bin/bash

# Get battery information
BATTERY_INFO=$(pmset -g batt)

# Extract percentage
PERCENTAGE=$(echo "$BATTERY_INFO" | grep -oEo '[0-9]+%' | tr -d '%')
if [ -z "$PERCENTAGE" ]; then
    PERCENTAGE=0
fi

# Check if charging
if echo "$BATTERY_INFO" | grep -q "AC Power"; then
    ICON="􀢋"
elif [ "$PERCENTAGE" -ge 90 ]; then
    ICON="􀛨"
elif [ "$PERCENTAGE" -ge 65 ]; then
    ICON="􀺸"
elif [ "$PERCENTAGE" -ge 40 ]; then
    ICON="􀺶"
elif [ "$PERCENTAGE" -ge 15 ]; then
    ICON="􀛪"
else
    ICON="battery.0percent"
fi

sketchybar --set "$NAME" icon="$ICON" label="${PERCENTAGE}%"
