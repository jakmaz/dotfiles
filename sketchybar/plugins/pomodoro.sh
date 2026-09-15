#!/bin/bash

STATE_FILE="/tmp/pomodoro_state"
SIT_DURATION=1200  # 20 minutes in seconds
STAND_DURATION=600  # 10 minutes in seconds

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
                sketchybar --animate tanh 15 --set "$NAME" y_offset=2 y_offset=0
            else
                # Start fresh with 20 min sit
                END_TIME=$(($(date +%s) + SIT_DURATION))
                echo "RUNNING=true; MODE=\"sit\"; END_TIME=$END_TIME;" > "$STATE_FILE"
                sketchybar --animate tanh 15 --set "$NAME" y_offset=2 y_offset=0
            fi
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
                # Animate icon bounce on skip
                sketchybar --animate tanh 15 --set "$NAME" y_offset=2 y_offset=0
            fi
            ;;
    esac
fi

# Load state (might have been updated by event)
source "$STATE_FILE"

# Update display based on current state
if [ "$RUNNING" = "false" ]; then
    # Paused state: show SF Symbol stopwatch timer, keep clickable, hide text label
    sketchybar --set "$NAME" icon="􀐫" label.drawing=off
else
    # Running - calculate time left
    CURRENT_TIME=$(date +%s)
    TIME_LEFT=$((END_TIME - CURRENT_TIME))

    if [ $TIME_LEFT -le 0 ]; then
        # Timer expired - switch mode, play sound, and animate
        if [ "$MODE" = "sit" ]; then
            # Switch to stand
            END_TIME=$((CURRENT_TIME + STAND_DURATION))
            echo "RUNNING=true; MODE=\"stand\"; END_TIME=$END_TIME;" > "$STATE_FILE"
            afplay /System/Library/Sounds/Glass.aiff &
            MODE="stand"
            TIME_LEFT=$STAND_DURATION
            # Animate icon pop on mode switch
            sketchybar --animate tanh 25 --set "$NAME" icon.y_offset=-10 icon.y_offset=0
        else
            # Switch to sit
            END_TIME=$((CURRENT_TIME + SIT_DURATION))
            echo "RUNNING=true; MODE=\"sit\"; END_TIME=$END_TIME;" > "$STATE_FILE"
            afplay /System/Library/Sounds/Glass.aiff &
            MODE="sit"
            TIME_LEFT=$SIT_DURATION
            # Animate icon pop on mode switch
            sketchybar --animate tanh 25 --set "$NAME" icon.y_offset=-10 icon.y_offset=0
        fi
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

    sketchybar --set "$NAME" icon="$ICON" label="$TIME_STR" label.drawing=on
fi
