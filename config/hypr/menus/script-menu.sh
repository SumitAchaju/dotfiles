#!/usr/bin/env bash
# Searchable rofi list of the scripts registered in ~/.config/hypr/scripts/ (SUPER + D).
# Every executable file in that folder is registered. Optional header lines in a script:
#   # desc: text shown next to the name
#   # terminal: true   run it in kitty (window stays open after it exits) instead of in the background

DIR="$HOME/.config/hypr/scripts"
THEME="$HOME/.config/hypr/menus/script-menu.rasi"

# Only one menu at a time; pressing the key again closes it
pkill -x rofi && exit 0

esc() { local s=${1//&/&amp;}; s=${s//</&lt;}; printf '%s' "${s//>/&gt;}"; }
header() { sed -n "s/^#[[:space:]]*$1:[[:space:]]*//p" "$2" | head -n1; }

scripts=()
rows=""
for f in "$DIR"/*; do
    [ -f "$f" ] && [ -x "$f" ] || continue
    scripts+=("$f")
    name=$(basename "$f"); name=${name%.*}
    desc=$(header desc "$f")
    rows+="$(esc "$name")${desc:+  <span alpha=\"50%\">$(esc "$desc")</span>}"$'\n'
done

if [ ${#scripts[@]} -eq 0 ]; then
    notify-send -a "Scripts" "No scripts registered" "Add executable files to $DIR"
    exit 0
fi

i=$(printf '%s' "$rows" | rofi -dmenu -i -markup-rows -format i -no-custom -theme "$THEME" -p "Scripts") || exit 0
[ -n "$i" ] || exit 0
f=${scripts[$i]}

if [ "$(header terminal "$f")" = "true" ]; then
    setsid -f kitty --hold --title "$(basename "$f")" "$f" >/dev/null 2>&1
else
    setsid -f "$f" >/dev/null 2>&1
fi
