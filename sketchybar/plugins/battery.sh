#!/bin/bash

NAME=${NAME:-battery}

if [[ "$SENDER" == mouse.clicked || "$SENDER" == mouse.exited.global ]]; then
    exec "${0%/*}/details_popup.sh" "$NAME"
fi

# Get battery information
BATTERY_INFO=$(pmset -g batt)
BATTERY_LINE=$(printf '%s\n' "$BATTERY_INFO" | awk '/[0-9]+%/ { print; exit }')

# Extract percentage
PERCENTAGE=0
if [[ "$BATTERY_LINE" =~ ([0-9]+)% ]]; then
    PERCENTAGE=${BASH_REMATCH[1]}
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

ETA=
if [[ "$BATTERY_LINE" =~ ([0-9]+):([0-9]{2})[[:blank:]]+remaining ]]; then
    HOURS=$((10#${BASH_REMATCH[1]}))
    MINUTES=$((10#${BASH_REMATCH[2]}))
    if [ "$HOURS" -gt 0 ] && [ "$MINUTES" -gt 0 ]; then
        ETA="~${HOURS}h ${MINUTES}m"
    elif [ "$HOURS" -gt 0 ]; then
        ETA="~${HOURS}h"
    elif [ "$MINUTES" -gt 0 ]; then
        ETA="~${MINUTES}m"
    fi
fi

STATUS=$(printf '%s\n' "$BATTERY_LINE" | awk -F '[[:blank:]]*;[[:blank:]]*' '{ print $2 }')
case "$STATUS" in
    charging|"finishing charge")
        DETAILS=${ETA:+"Full in $ETA"}
        DETAILS=${DETAILS:-"Charging · time unavailable"}
        ;;
    charged)
        if [ "$PERCENTAGE" -eq 100 ]; then
            DETAILS="Fully charged"
        else
            DETAILS="Plugged in · not charging"
        fi
        ;;
    "AC attached"|"not charging"*) DETAILS="Plugged in · not charging" ;;
    discharging)
        DETAILS=${ETA:+"$ETA remaining"}
        DETAILS=${DETAILS:-"Running on battery · time unavailable"}
        ;;
    *) DETAILS="Battery status unavailable" ;;
esac

battery=(--set battery.status label="$DETAILS"
         --set "$NAME" icon="$ICON" label="${PERCENTAGE}%" label.color="$COLOR")

# Skip the highlight when SketchyBar initializes or refreshes an existing AC state.
if [ "$SENDER" = power_source_change ] && [ "$ICON" = "$AC_ICON" ] &&
    sketchybar --query "$NAME" | jq -e --arg ac "$AC_ICON" '.icon.value | length > 0 and . != $ac' >/dev/null; then
    battery+=(--animate sin 5 --set "$NAME" icon.color=0xff98c379
              --animate sin 10 --set "$NAME" icon.color="$COLOR")
else
    battery+=(icon.color="$COLOR")
fi

sketchybar "${battery[@]}"
