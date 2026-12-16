#!/usr/bin/env bash
# Screenshot menu (SUPER + SHIFT + P): rofi list themed like the script menu.
# Every option uses grimblast and copies the screenshot to the clipboard.
# Pressing SUPER + SHIFT + P again while it's open closes it.

pkill -x rofi && exit 0

THEME="$HOME/.config/hypr/menus/script-menu.rasi"

choice=$(printf '%s\n' "󰩭  Select area" "󰍹  Entire screen" "󱂬  Active window" |
	rofi -dmenu -i -no-custom -format i -p Screenshot \
		-theme "$THEME" -theme-str 'entry { placeholder: "Search screenshot type"; }') || exit 0

sleep 0.2 # let rofi close so it isn't in the shot and focus returns to the window

case "$choice" in
0) grimblast --notify --freeze copy area ;;
1) grimblast --notify copy screen ;;
2) grimblast --notify copy active ;;
esac
