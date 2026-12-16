#!/usr/bin/env bash
# Wi-Fi dropdown for waybar (rofi + nmcli), like the nm-applet tray menu.
# Pick a network to connect (asks for a password if it's new), pick the connected one to disconnect.

THEME="$HOME/.config/waybar/scripts/menu.rasi"
menu() { rofi -dmenu -i -theme "$THEME" -p "$1" "${@:2}"; }
notify() { notify-send -a "Wi-Fi" -t 3000 "$@"; }

# Only one menu at a time; clicking the icon again closes it
pkill -x rofi && exit 0

if [ "$(nmcli radio wifi)" != "enabled" ]; then
    choice=$(printf '󰖩  Turn Wi-Fi on\n󰒓  Network settings' | menu "Wi-Fi")
    case "$choice" in
        *"Turn Wi-Fi on") nmcli radio wifi on && notify "Wi-Fi on" ;;
        *"Network settings") nm-connection-editor & ;;
    esac
    exit 0
fi

signal_icon() {
    local s=$1
    if [ "$s" -ge 80 ]; then echo "󰤨"
    elif [ "$s" -ge 60 ]; then echo "󰤥"
    elif [ "$s" -ge 40 ]; then echo "󰤢"
    elif [ "$s" -ge 20 ]; then echo "󰤟"
    else echo "󰤯"; fi
}

# nmcli -t escapes ':' inside fields as '\:'; swap it out before splitting, restore after
declare -A seen
entries=()
ssids=()
current=""
while IFS=$'\x02' read -r inuse ssid security signal; do
    ssid=${ssid//$'\x01'/:}
    [ -z "$ssid" ] && continue          # hidden networks
    [ -n "${seen[$ssid]}" ] && continue # same SSID on several access points
    seen[$ssid]=1
    lock=""; [ -n "$security" ] && [ "$security" != "--" ] && lock="  󰌾"
    mark="   "; if [ "$inuse" = "*" ]; then mark="  󰄬"; current=$ssid; fi
    entry="$(signal_icon "$signal")  $ssid$lock$mark"
    if [ "$inuse" = "*" ]; then # connected network goes first
        entries=("$entry" "${entries[@]}"); ssids=("$ssid" "${ssids[@]}")
    else
        entries+=("$entry"); ssids+=("$ssid")
    fi
done < <(nmcli -t -f IN-USE,SSID,SECURITY,SIGNAL dev wifi list --rescan no |
    sed 's/\\:/\x01/g' | tr ':' '\002')

actions=("󰖪  Turn Wi-Fi off" "󰑐  Rescan" "󰒓  Network settings")
choice=$(printf '%s\n' "${entries[@]}" "${actions[@]}" | menu "Wi-Fi" -format i)
[ -z "$choice" ] && exit 0

n=${#entries[@]}
if [ "$choice" -ge "$n" ]; then
    case "${actions[$((choice - n))]}" in
        *"Turn Wi-Fi off") nmcli radio wifi off && notify "Wi-Fi off" ;;
        *"Rescan") nmcli dev wifi list --rescan yes >/dev/null 2>&1; exec "$0" ;;
        *"Network settings") nm-connection-editor & ;;
    esac
    exit 0
fi

ssid=${ssids[$choice]}
if [ "$ssid" = "$current" ]; then
    nmcli con down id "$ssid" >/dev/null && notify "Disconnected" "$ssid"
    exit 0
fi

# Known network: just bring it up. New network: ask for a password if it's secured.
if nmcli -g NAME con show | grep -Fxq "$ssid"; then
    out=$(nmcli con up id "$ssid" 2>&1)
else
    security=$(nmcli -t -f SSID,SECURITY dev wifi list | sed 's/\\:/\x01/g' |
        awk -F: -v s="$ssid" '{gsub("\x01", ":", $1)} $1 == s {print $2; exit}')
    if [ -n "$security" ] && [ "$security" != "--" ]; then
        pass=$(menu "Password" -password -l 0 -theme-str 'entry { placeholder: "Password for '"${ssid//\"/}"'"; }')
        [ -z "$pass" ] && exit 0
        out=$(nmcli dev wifi connect "$ssid" password "$pass" 2>&1)
    else
        out=$(nmcli dev wifi connect "$ssid" 2>&1)
    fi
fi

if [ $? -eq 0 ]; then
    notify "Connected" "$ssid"
else
    notify -u critical "Couldn't connect to $ssid" "$out"
fi
