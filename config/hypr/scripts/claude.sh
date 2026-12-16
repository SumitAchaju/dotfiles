#!/usr/bin/env bash
# desc: Open Claude Code in a folder (type a path or pick one)
# Suggests every folder under ~ at any depth (hidden folders and build/dependency dirs skipped); you can also type any path, ~ works.

THEME="$HOME/.config/hypr/menus/script-menu.rasi"

dir=$(fd -t d --no-ignore-vcs -E node_modules -E __pycache__ -E target -E venv . "$HOME" 2>/dev/null \
      | sed -e "s|^$HOME|~|" -e 's|/$||' | sort \
      | rofi -dmenu -i -p "Open in Claude" -theme "$THEME")

[ -z "$dir" ] && exit 0
dir="${dir/#\~/$HOME}"

if [ ! -d "$dir" ]; then
    notify-send -a "Claude" "Folder not found" "$dir"
    exit 1
fi

# ~/.local/bin may not be on Hyprland's PATH
claude=$(command -v claude || echo "$HOME/.local/bin/claude")

kitty --directory "$dir" "$claude"
