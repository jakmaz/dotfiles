#!/bin/bash

case "$SENDER" in
    mouse.clicked|mouse.exited.global) exec "${0%/*}/details_popup.sh" "$NAME" ;;
esac

if [ "$SENDER" = popup_opening ]; then
    IFS=- read -r year month today < <(date +%Y-%m-%d)
    first_day="$year-$month-01"
    first_weekday=$(date -j -f '%Y-%m-%d' "$first_day" +%u)
    last_day=$(date -j -v+1m -v-1d -f '%Y-%m-%d' "$first_day" +%d)
    next_day=$((2 - first_weekday))
    today=$((10#$today))
    rows=()
    for week in 1 2 3 4 5 6; do
        if ((next_day > last_day)); then
            rows+=(--set "calendar.week.$week" drawing=off)
            continue
        fi

        line=
        badge=(icon.drawing=off label.padding_left=4)
        for ((column = 0; column < 7; column++, next_day++)); do
            cell='    '
            if ((next_day == today)); then
                # Four Menlo characters at 12 pt span 28.9 pt. Overlay a 20 pt badge on that cell.
                badge_left=$(((column * 289 + 84) / 10))
                digit_left=$((badge_left + (20 - 7 * ${#today}) / 2))
                badge=(icon.drawing=on "icon=$today" "icon.padding_left=$digit_left"
                    "icon.background.x_offset=$badge_left" label.padding_left=-16)
            elif ((next_day >= 1 && next_day <= last_day)); then
                printf -v cell ' %2d ' "$next_day"
            fi
            line+=$cell
        done
        rows+=(--set "calendar.week.$week" drawing=on "label=$line" "${badge[@]}")
    done
    exec sketchybar "${rows[@]}"
fi

# Format: "Mon 17 Mar 14:30"
DATE_STRING=$(date "+%a %d %b %H:%M")
sketchybar --set "$NAME" label="$DATE_STRING"
