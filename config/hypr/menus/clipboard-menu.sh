#!/usr/bin/env bash
# Clipboard history (cliphist) in a rofi list themed like the script menu (SUPER + V).
# Enter/click copies the entry and pastes it into the focused window.
# Pressing SUPER + V again while it's open closes it.

pkill -x rofi && exit 0

THEME="$HOME/.config/hypr/menus/script-menu.rasi"

sel=$(cliphist list | rofi -dmenu -i -no-custom -p Clipboard -display-columns 2 \
	-theme "$THEME" -theme-str 'entry { placeholder: "Search clipboard"; }') || exit 0
[ -n "$sel" ] || exit 0

printf '%s\n' "$sel" | cliphist decode | wl-copy

# Terminals paste with CTRL+SHIFT+V, everything else with CTRL+V
case "$(hyprctl activewindow -j | jq -r '.class // empty')" in
kitty | Alacritty | foot | org.wezfurlong.wezterm | com.mitchellh.ghostty) mods="CTRL SHIFT" ;;
*) mods="CTRL" ;;
esac

sleep 0.15 # let focus return to the window after rofi closes
hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"$mods\", key = \"V\" })" >/dev/null
