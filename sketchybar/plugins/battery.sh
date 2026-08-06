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
    ICON="􀛪"
    COLOR=0xffe06c75 # Red for very low battery
fi

sketchybar --set "$NAME" icon="$ICON" label="${PERCENTAGE}%" icon.color="$COLOR" label.color="$COLOR"
