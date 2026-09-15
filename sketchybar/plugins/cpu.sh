#!/bin/bash

CORE_COUNT=$(sysctl -n hw.ncpu)
CPU_INFO=$(ps -eo pcpu)

CPU_PERCENT=$(echo "$CPU_INFO" | awk -v cores="$CORE_COUNT" '
    NR > 1 { sum += $1 }
    END { printf "%.0f\n", sum / cores }
')

FREE_PERCENT=$(memory_pressure 2>/dev/null | awk '/System-wide memory free percentage/ {print $5}' | tr -d '%')
if [ -n "$FREE_PERCENT" ]; then
    MEM_PERCENT=$((100 - FREE_PERCENT))
else
    # Fallback to vm_stat
    TOTAL_MEM=$(sysctl -n hw.memsize 2>/dev/null)
    PAGE_SIZE=$(vm_stat 2>/dev/null | awk '/page size of/ {print $8}')
    PAGES_FREE=$(vm_stat 2>/dev/null | awk '/Pages free/ {print $3}' | tr -d '.')
    PAGES_SPECULATIVE=$(vm_stat 2>/dev/null | awk '/Pages speculative/ {print $3}' | tr -d '.')
    if [ -n "$TOTAL_MEM" ] && [ -n "$PAGE_SIZE" ] && [ -n "$PAGES_FREE" ]; then
        FREE_MEM=$(( (PAGES_FREE + ${PAGES_SPECULATIVE:-0}) * PAGE_SIZE ))
        MEM_PERCENT=$(( (TOTAL_MEM - FREE_MEM) * 100 / TOTAL_MEM ))
    else
        MEM_PERCENT="--"
    fi
fi

sketchybar --set "${NAME:-cpu}" label="${CPU_PERCENT}% · ${MEM_PERCENT}%"
