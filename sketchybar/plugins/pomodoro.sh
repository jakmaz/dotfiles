#!/bin/bash

# Serialize clicks and ticks so each renders the timer state it read.
if [ "${1:-}" != update ]; then
    exec lockf -k -t 2 "${TMPDIR:-$HOME/Library/Caches}/sketchybar-pomodoro.lock" "$0" update
fi

STATE_FILE="/tmp/pomodoro_state"
SIT_DURATION=1200  # 20 minutes in seconds
STAND_DURATION=600  # 10 minutes in seconds
COUNTDOWN_WIDTH=50
TOGGLED=false

# Initialize state file if it doesn't exist, or if it has the old JSON format
if [ ! -f "$STATE_FILE" ] || grep -q "{" "$STATE_FILE"; then
    echo 'RUNNING=false; MODE="sit"; END_TIME=0;' > "$STATE_FILE"
fi

# Handle mouse click events
if [ "$SENDER" = "mouse.clicked" ]; then
    # Load state
    source "$STATE_FILE"

    case "$BUTTON" in
        "left")
            # Toggle running/stopped
            if [ "$RUNNING" = "true" ]; then
                # Stop the timer
                echo 'RUNNING=false; MODE="sit"; END_TIME=0;' > "$STATE_FILE"
            else
                # Start fresh with 20 min sit
                END_TIME=$(($(date +%s) + SIT_DURATION))
                echo "RUNNING=true; MODE=\"sit\"; END_TIME=$END_TIME;" > "$STATE_FILE"
            fi
            TOGGLED=true
            ;;
        "right")
            # Skip to next session (only if running)
            if [ "$RUNNING" = "true" ]; then
                if [ "$MODE" = "sit" ]; then
                    END_TIME=$(($(date +%s) + STAND_DURATION))
                    echo "RUNNING=true; MODE=\"stand\"; END_TIME=$END_TIME;" > "$STATE_FILE"
                else
                    END_TIME=$(($(date +%s) + SIT_DURATION))
                    echo "RUNNING=true; MODE=\"sit\"; END_TIME=$END_TIME;" > "$STATE_FILE"
                fi
            fi
            ;;
    esac
fi

# Load state (might have been updated by event)
source "$STATE_FILE"

# Update display based on current state
item=(--set "$NAME")
if [ "$RUNNING" = "false" ]; then
    item+=(icon="􀐫")
else
    # Running - calculate time left
    CURRENT_TIME=$(date +%s)
    TIME_LEFT=$((END_TIME - CURRENT_TIME))

    if [ $TIME_LEFT -le 0 ]; then
        # Switch mode and play the expiry sound.
        if [ "$MODE" = "sit" ]; then
            # Switch to stand
            END_TIME=$((CURRENT_TIME + STAND_DURATION))
            echo "RUNNING=true; MODE=\"stand\"; END_TIME=$END_TIME;" > "$STATE_FILE"
            MODE="stand"
            TIME_LEFT=$STAND_DURATION
        else
            # Switch to sit
            END_TIME=$((CURRENT_TIME + SIT_DURATION))
            echo "RUNNING=true; MODE=\"sit\"; END_TIME=$END_TIME;" > "$STATE_FILE"
            MODE="sit"
            TIME_LEFT=$SIT_DURATION
        fi
        afplay /System/Library/Sounds/Glass.aiff &
    fi

    # Format time as MM:SS
    MINUTES=$((TIME_LEFT / 60))
    SECONDS=$((TIME_LEFT % 60))
    TIME_STR=$(printf "%02d:%02d" $MINUTES $SECONDS)

    # Set SF Symbol icon based on mode
    if [ "$MODE" = "sit" ]; then
        ICON="􁐷"
    else
        ICON="􀳾"
    fi

    item+=(icon="$ICON" label="$TIME_STR")
fi

case "$SENDER:$RUNNING:$TOGGLED" in
    forced:true:*) item+=(label.width="$COUNTDOWN_WIDTH" label.color=0xffffffff) ;;
    forced:false:*) item+=(label.width=0 label.color=0x00ffffff) ;;
    mouse.clicked:true:true)
        # Open the space before revealing the digits.
        item+=(label.color=0x00ffffff
               --animate sin 10 --set "$NAME" label.width="$COUNTDOWN_WIDTH" label.color=0x00ffffff
               --animate sin 5 --set "$NAME" label.color=0xffffffff)
        ;;
    mouse.clicked:false:true)
        # Fade out the digits before closing the space, even if opening was still in progress.
        CURRENT_WIDTH=$(sketchybar --query "$NAME" | jq -er '.label.width | numbers') || CURRENT_WIDTH=0
        item+=(--animate sin 4 --set "$NAME" label.color=0x00ffffff label.width="$CURRENT_WIDTH"
               --animate sin 5 --set "$NAME" label.width=0)
        ;;
esac

sketchybar "${item[@]}"
