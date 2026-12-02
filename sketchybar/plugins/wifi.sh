#!/bin/bash

case "$SENDER" in
    mouse.clicked|mouse.exited.global) exec "${0%/*}/details_popup.sh" "$NAME" ;;
esac

read_signal() {
    WIFI_INTERFACE="$1" osascript -l JavaScript 2>/dev/null <<'JXA'
ObjC.import('CoreWLAN');
const environment = $.NSProcessInfo.processInfo.environment;
const name = ObjC.unwrap(environment.objectForKey('WIFI_INTERFACE'));
const wifi = $.CWWiFiClient.sharedWiFiClient.interfaceWithName(name);
const rssi = Number(wifi.rssiValue);
const channel = wifi.wlanChannel;
const bands = ['', '2.4 GHz', '5 GHz', '6 GHz'];
const band = channel && bands[Number(channel.channelBand)];
[rssi < 0 ? rssi + ' dBm' : '', band].filter(Boolean).join(' · ');
JXA
}

interface=$(networksetup -listallhardwareports | awk '
    /^Hardware Port: (Wi-Fi|AirPort)$/ { getline; print $2; exit }
')

read -r link address < <(ifconfig "$interface" 2>/dev/null | awk '
    $1 == "status:" { link = $2 }
    $1 == "inet" && !ipv4 { ipv4 = $2 }
    $1 == "inet6" && !ipv6 && $2 !~ /^fe[89ab][0-9a-f]:/ { ipv6 = $2 }
    $1 == "inet6" && !link_local { link_local = $2 }
    END {
        address = ipv4 ? ipv4 : ipv6
        print (link ? link : "inactive"), (address ? address : link_local)
    }
')

icon="􀙈"
ssid=
signal=
traffic=(drawing=off)
address_icon=off
address_label="Not connected"
if [ "$link" = active ]; then
    icon="􀙇"
    address_label="${address:-No local IP}"
    if [ -n "$address" ]; then
        address_icon=on
    fi

    ssid=$(ipconfig getsummary "$interface" | awk '
        /^[[:space:]]*SSID[[:space:]]*:/ {
            sub(/^[[:space:]]*SSID[[:space:]]*:[[:space:]]*/, "")
            print
            exit
        }
    ')
    case "$ssid" in
        "<redacted>"|"(null)") ssid= ;;
    esac

    traffic_script="${0%/*}/wifi_traffic.sh"
    traffic=(drawing=on "script=\"$traffic_script\" $interface")
    if [ "$SENDER" = popup_opening ]; then
        "$traffic_script" "$interface" reset
        signal=$(read_signal "$interface")
    elif sketchybar --query "$NAME" | jq -e '.popup.drawing == "on"' >/dev/null; then
        signal=$(read_signal "$interface")
    fi
fi

network_drawing=off
signal_drawing=off
if [ -n "$ssid" ]; then
    network_drawing=on
fi
if [ -n "$signal" ]; then
    signal_drawing=on
fi

sketchybar --set "$NAME" icon="$icon" \
    --set "$NAME.traffic" "${traffic[@]}" \
    --set "$NAME.signal" drawing="$signal_drawing" label="$signal" \
    --set "$NAME.network" drawing="$network_drawing" label="$ssid" \
    --set "$NAME.address" icon.drawing="$address_icon" label="$address_label"
