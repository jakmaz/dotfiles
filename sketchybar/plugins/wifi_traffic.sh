#!/bin/bash

interface=$1
mode=${2:-}
[[ "$mode" == reset || "$SENDER" == routine ]] || exit 0

state_file="${TMPDIR:-$HOME/Library/Caches}/sketchybar-wifi-traffic"
if [ "${3:-}" != locked ]; then
    exec lockf -k -t 1 "$state_file.lock" "$0" "$interface" "$mode" locked
fi

read -r received sent < <(netstat -ibn -I "$interface" 2>/dev/null | awk '
    $3 ~ /^<Link#/ && $7 ~ /^[0-9]+$/ && $10 ~ /^[0-9]+$/ { print $7, $10; exit }
')

download=
upload=
if [ -n "$sent" ]; then
    now=$(date +%s.%N)
    if [ "$mode" != reset ] && [ -r "$state_file" ]; then
        IFS=$'\t' read -r download upload < <(LC_ALL=C awk \
            -v iface="$interface" -v now="$now" -v received="$received" -v sent="$sent" '
            function speed(mbps) {
                if (mbps >= 1000) return sprintf("%.1f Gb/s", mbps / 1000)
                return sprintf("%.1f Mb/s", mbps)
            }
            $1 == iface {
                elapsed = now - $2
                if (elapsed > 0 && elapsed <= 3 && received >= $3 && sent >= $4) {
                    printf "%s\t%s\n", speed((received - $3) * 8 / elapsed / 1e6),
                                      speed((sent - $4) * 8 / elapsed / 1e6)
                }
            }
        ' "$state_file")
    fi
    printf '%s %s %s %s\n' "$interface" "$now" "$received" "$sent" > "$state_file"
else
    : > "$state_file"
fi

download=${download:-"— Mb/s"}
upload=${upload:-"— Mb/s"}
if [ "${download##* }" = "${upload##* }" ]; then
    download=${download% *}
fi

sketchybar --set wifi.traffic label="↓ $download · ↑ $upload"
