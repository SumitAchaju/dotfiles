#!/usr/bin/env bash
# Bluetooth dropdown for waybar (rofi + bluetoothctl), like the blueman tray menu.
# Pick a device to connect/disconnect, scan for new ones, or toggle the adapter.

THEME="$HOME/.config/waybar/scripts/menu.rasi"
menu() { rofi -dmenu -i -theme "$THEME" -p "$1" "${@:2}"; }
notify() { notify-send -a "Bluetooth" -t 3000 "$@"; }

I_ON=$'\U000F00AF' I_OFF=$'\U000F00B2' I_CONNECTED=$'\U000F00B1'
I_SCAN=$'\U000F0450' I_GEAR=$'\U000F0493' I_CHECK=$'\U000F012C' I_DEVICE=$'\U000F00AF'

# Only one menu at a time; clicking the icon again closes it
pkill -x rofi && exit 0

if ! bluetoothctl show | grep -q "Powered: yes"; then
    choice=$(printf '%s\n' "$I_ON  Turn Bluetooth on" "$I_GEAR  Bluetooth settings" | menu "Bluetooth")
    case "$choice" in
        *"Turn Bluetooth on") rfkill unblock bluetooth; bluetoothctl power on >/dev/null && notify "Bluetooth on" ;;
        *"Bluetooth settings") blueman-manager & ;;
    esac
    exit 0
fi

# Paired devices first, then anything found by a previous scan
entries=()
macs=()
connected=()
while read -r _ mac name; do
    [ -z "$mac" ] && continue
    info=$(bluetoothctl info "$mac")
    if grep -q "Connected: yes" <<<"$info"; then
        entries+=("$I_CONNECTED  $name  $I_CHECK")
        connected+=("$mac")
    elif grep -q "Paired: yes" <<<"$info"; then
        entries+=("$I_DEVICE  $name")
    else
        entries+=("$I_DEVICE  $name  (new)")
    fi
    macs+=("$mac")
done < <(bluetoothctl devices | grep '^Device')

actions=("$I_OFF  Turn Bluetooth off" "$I_SCAN  Scan for devices" "$I_GEAR  Bluetooth settings")
choice=$(printf '%s\n' "${entries[@]}" "${actions[@]}" | menu "Bluetooth" -format i)
[ -z "$choice" ] && exit 0

n=${#entries[@]}
if [ "$choice" -ge "$n" ]; then
    case "${actions[$((choice - n))]}" in
        *"Turn Bluetooth off") bluetoothctl power off >/dev/null && notify "Bluetooth off" ;;
        *"Scan for devices")
            notify "Scanning for 8 seconds…"
            bluetoothctl --timeout 8 scan on >/dev/null
            exec "$0"
            ;;
        *"Bluetooth settings") blueman-manager & ;;
    esac
    exit 0
fi

mac=${macs[$choice]}
name=$(bluetoothctl info "$mac" | sed -n 's/^\s*Name: //p')
if printf '%s\n' "${connected[@]}" | grep -Fxq "$mac"; then
    bluetoothctl disconnect "$mac" >/dev/null && notify "Disconnected" "$name"
    exit 0
fi

# New devices need pairing + trust first so they reconnect automatically later
if ! bluetoothctl info "$mac" | grep -q "Paired: yes"; then
    notify "Pairing…" "$name"
    bluetoothctl --timeout 20 pair "$mac" >/dev/null && bluetoothctl trust "$mac" >/dev/null
fi

if out=$(bluetoothctl --timeout 15 connect "$mac" 2>&1) && grep -q "Connection successful" <<<"$out"; then
    notify "Connected" "$name"
else
    notify -u critical "Couldn't connect to $name" "Try pairing it from Bluetooth settings"
fi
