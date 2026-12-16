#!/usr/bin/env bash
# desc: Run one atbs app (api, admin, checkout, mobile) in its own kitty window
# Shows a second rofi menu with the four apps in ~/will/atbs/apps; Enter opens the selected one.
# Each window loads ~/.zshrc and keeps a shell open after its command stops, so errors stay readable.
# If that app's window is already open, it is focused instead of starting it again (no port clash).

APPS="$HOME/will/atbs/apps"
THEME="$HOME/.config/hypr/menus/script-menu.rasi"

if [ ! -d "$APPS" ]; then
    notify-send -a "atbs" "Project not found" "$APPS"
    exit 1
fi

# name | folder | command | description
entries=(
    "api|api|pnpm dev|wrangler dev · :8787"
    "admin|admin|pnpm dev|vite · :5173"
    "checkout|checkout|pnpm dev|vite · :5174"
    "mobile|member-app|adb wait-for-usb-device && adb reverse tcp:8081 tcp:8081 && adb reverse tcp:8787 tcp:8787 && pnpm android|expo run:android over USB"
)

rows=""
for e in "${entries[@]}"; do
    IFS='|' read -r name _ _ desc <<<"$e"
    running=""
    hyprctl clients -j | jq -e --arg c "atbs-$name" 'any(.[]; .class == $c)' >/dev/null && running="  ● running"
    rows+="$name  <span alpha=\"50%\">$desc$running</span>"$'\n'
done

# The script menu's rofi has just closed; wait so this one isn't killed with it
sleep 0.1
i=$(printf '%s' "$rows" | rofi -dmenu -i -markup-rows -format i -no-custom -theme "$THEME" -p "atbs") || exit 0
[ -n "$i" ] || exit 0

IFS='|' read -r name dir cmd _ <<<"${entries[$i]}"

# Already open? Focus it.
addr=$(hyprctl clients -j | jq -r --arg c "atbs-$name" '[.[] | select(.class == $c)][0].address // empty')
if [ -n "$addr" ]; then
    hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null
    exit 0
fi

if [ "$name" = "mobile" ] && ! adb devices | awk 'NR>1 && $2=="device"' | grep -q .; then
    notify-send -a "atbs" "No Android device" "Plug in the phone and allow USB debugging; the window waits for it"
    cmd="echo 'Waiting for Android device over USB...'; $cmd"
fi

setsid -f kitty --class "atbs-$name" --title "atbs: $name" --directory "$APPS/$dir" \
    zsh -ic "$cmd; echo; echo '[atbs: $name stopped]'; exec zsh" >/dev/null 2>&1
