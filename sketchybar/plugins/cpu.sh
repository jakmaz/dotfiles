#!/bin/bash

CORE_COUNT=$(sysctl -n hw.ncpu)
CPU_INFO=$(ps -eo pcpu,user)

CPU_PERCENT=$(echo "$CPU_INFO" | awk -v cores="$CORE_COUNT" '
    NR > 1 { sum += $1 }
    END { printf "%.0f\n", sum / cores }
')

sketchybar --set "$NAME" label="${CPU_PERCENT}%"
