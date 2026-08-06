#!/bin/bash

# Get memory stats using vm_stat
MEMORY_STATS=$(vm_stat)
PAGE_SIZE=$(pagesize)
TOTAL_MEMORY=$(sysctl -n hw.memsize)

# Calculate memory in GB and percentage with a single awk process
MEMORY_PERCENT=$(echo "$MEMORY_STATS" | awk -v page_size="$PAGE_SIZE" -v total_mem="$TOTAL_MEMORY" '
/Pages active/ { active = $3 }
/Pages wired down/ { wired = $4 }
/Pages occupied by compressor/ { comp = $5 }
END {
    # Remove trailing dot
    sub(/\./, "", active)
    sub(/\./, "", wired)
    sub(/\./, "", comp)
    
    used_pages = active + wired + comp
    used_mem_bytes = used_pages * page_size
    
    percent = (used_mem_bytes / total_mem) * 100
    printf "%.0f\n", percent
}')

sketchybar --set "$NAME" label="${MEMORY_PERCENT}%"
