#!/bin/bash

NAME=${NAME:-cpu}

if [[ "$SENDER" == mouse.clicked || "$SENDER" == mouse.exited.global ]]; then
    exec "${0%/*}/details_popup.sh" "$NAME"
fi

CPU_RUNTIME_DIR=${TMPDIR:-$HOME/Library/Caches}
if [ "${1:-}" != sample ]; then
    exec lockf -k -t 2 "$CPU_RUNTIME_DIR/sketchybar-cpu.lock" "$0" sample
fi

refresh_details() {
    local pressure_level=$1
    local cores usage process swap_used
    local row=0
    local details=(--set '/^cpu\.process\./' drawing=off --set cpu.swap drawing=off)

    cores=$(sysctl -n hw.ncpu 2>/dev/null)
    while IFS=$'\t' read -r usage process; do
        [ -n "$process" ] || continue
        row=$((row + 1))
        details+=(--set "cpu.process.$row" drawing=on icon="$usage" label="$process")
    done < <(
        LC_ALL=C ps -Acww -o pcpu= -o comm= 2>/dev/null | LC_ALL=C sort -rn | LC_ALL=C awk -v cores="$cores" '
            NR > 3 || cores + 0 < 1 { exit }
            $1 > 0 {
                percent = $1 / cores
                sub(/^[[:space:]]*[0-9.]+[[:space:]]+/, "")
                printf "%.1f%%\t%s\n", (percent > 100 ? 100 : percent), $0
            }
        '
    )
    if [ "$row" -eq 0 ]; then
        details+=(--set cpu.process.1 drawing=on icon="—" label="No process data")
    fi

    if [ "$pressure_level" = 2 ] || [ "$pressure_level" = 4 ]; then
        swap_used=$(sysctl -n vm.swapusage 2>/dev/null | LC_ALL=C awk '
            {
                for (i = 1; i + 2 <= NF; i++) {
                    if ($i != "used" || $(i + 1) != "=") continue
                    value = $(i + 2)
                    if (value !~ /^[0-9]+([.][0-9]+)?[KMG]$/) exit
                    unit = substr(value, length(value))
                    divisor = (unit == "K" ? 1048576 : (unit == "M" ? 1024 : 1))
                    printf "%.1f GB\n", value / divisor
                    exit
                }
            }
        ')
        details+=(--set cpu.swap drawing=on label="${swap_used:-Unavailable}")
    fi

    sketchybar "${details[@]}"
}

PRESSURE_LEVEL=$(sysctl -n kern.memorystatus_vm_pressure_level 2>/dev/null)
if [ "$SENDER" = popup_opening ]; then
    refresh_details "$PRESSURE_LEVEL"
    exit $?
fi

# HOST_CPU_LOAD_INFO returns four cumulative uint32 values: user, system, idle, nice.
CPU_TICKS=$(/usr/bin/osascript -l JavaScript <<'JXA' | /usr/bin/base64 -D | /usr/bin/od -An -N16 -tu4
ObjC.import('Foundation');
ObjC.bindFunction('mach_host_self', ['unsigned int', []]);
ObjC.bindFunction('host_statistics', ['int', ['unsigned int', 'int', 'void *', 'void *']]);
ObjC.bindFunction('memset', ['void *', ['void *', 'int', 'unsigned long']]);
const ticks = $.NSMutableData.dataWithLength(16);
const count = $.NSMutableData.dataWithLength(4);
$.memset(count.mutableBytes, 4, 1);
if ($.host_statistics($.mach_host_self(), 3, ticks.mutableBytes, count.mutableBytes) !== 0) {
    throw new Error('Unable to read CPU ticks');
}
ObjC.unwrap(ticks.base64EncodedStringWithOptions(0));
JXA
)

CPU_PERCENT=--
HISTORY=()
TICKS_FILE="$CPU_RUNTIME_DIR/sketchybar-cpu.ticks"
if read -r CPU_USER CPU_SYSTEM CPU_IDLE CPU_NICE <<< "$CPU_TICKS" && [ -n "$CPU_NICE" ]; then
    NOW=$(date +%s)
    if [ -r "$TICKS_FILE" ]; then
        CPU_SAMPLE=$(awk -v now="$NOW" -v user_ticks="$CPU_USER" -v kernel_ticks="$CPU_SYSTEM" \
            -v idle_ticks="$CPU_IDLE" -v nice_ticks="$CPU_NICE" '
            function delta(current, previous, difference) {
                difference = current - previous
                return difference < 0 ? difference + 4294967296 : difference
            }
            NF == 5 && now - $1 > 12 { print "gap"; exit }
            NF == 5 && now > $1 {
                busy = delta(user_ticks, $2) + delta(kernel_ticks, $3) + delta(nice_ticks, $5)
                total = busy + delta(idle_ticks, $4)
                if (total > 0) printf "%.0f %.5f\n", 100 * busy / total, busy / total
            }
        ' "$TICKS_FILE")
        if [ "$CPU_SAMPLE" = gap ]; then
            HISTORY=(--push cpu.history)
            for ((point = 0; point < 90; point++)); do HISTORY+=(0); done
        elif [ -n "$CPU_SAMPLE" ]; then
            read -r CPU_PERCENT POINT <<< "$CPU_SAMPLE"
            # Six points per four-second sample give the 90-point graph a one-minute window.
            HISTORY=(--push cpu.history "$POINT" "$POINT" "$POINT" "$POINT" "$POINT" "$POINT")
        fi
    fi
    printf '%s %s %s %s %s\n' "$NOW" "$CPU_USER" "$CPU_SYSTEM" "$CPU_IDLE" "$CPU_NICE" > "$TICKS_FILE"
fi

TOTAL_BYTES=$(sysctl -n hw.memsize 2>/dev/null)
MEMORY=$(vm_stat | awk -v total="$TOTAL_BYTES" '
    /page size of/ { page_size = $8 }
    /^Anonymous pages:/ { anonymous = $3 }
    /^Pages wired down:/ { wired = $4 }
    /^Pages occupied by compressor:/ { compressed = $5 }
    /^Pages purgeable:/ { purgeable = $3 }
    END {
        if (total <= 0 || !page_size || anonymous == "" || wired == "" || compressed == "" || purgeable == "") exit
        used = (anonymous + wired + compressed - purgeable) * page_size
        if (used < 0 || used > total) exit
        printf "%.0f\n%.1f / %.0f GB\n", 100 * used / total, used / 1073741824, total / 1073741824
    }
')
{
    IFS= read -r MEM_PERCENT
    IFS= read -r MEM_USAGE
} <<< "$MEMORY"

case "$PRESSURE_LEVEL" in
    1) PRESSURE="Normal pressure" ;;
    2) PRESSURE="Elevated pressure" ;;
    4) PRESSURE="High pressure" ;;
    *) PRESSURE="Pressure unavailable" ;;
esac

sketchybar --set "$NAME" label="$CPU_PERCENT% · ${MEM_PERCENT:---}%" \
    --set cpu.memory label="${MEM_USAGE:-Memory usage unavailable} · $PRESSURE" \
    "${HISTORY[@]}"

if sketchybar --query "$NAME" | jq -e '.popup.drawing == "on"' >/dev/null; then
    refresh_details "$PRESSURE_LEVEL"
fi
