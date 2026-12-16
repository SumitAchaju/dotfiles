#!/usr/bin/env bash
# desc: Open a folder in VS Code (type a path or pick one)
# Suggests every folder under ~ at any depth (hidden folders and build/dependency dirs skipped); you can also type any path, ~ works.

THEME="$HOME/.config/hypr/menus/script-menu.rasi"

dir=$(fd -t d --no-ignore-vcs -E node_modules -E __pycache__ -E target -E venv . "$HOME" 2>/dev/null \
      | sed -e "s|^$HOME|~|" -e 's|/$||' | sort \
      | rofi -dmenu -i -p "Open in Code" -theme "$THEME")

[ -z "$dir" ] && exit 0
dir="${dir/#\~/$HOME}"

if [ ! -d "$dir" ]; then
    notify-send -a "VS Code" "Folder not found" "$dir"
    exit 1
fi

code "$dir"
