#!/usr/bin/env bash
# Starts the saved wallpaper (run at login from autostart.lua, and by wallpaper-menu.sh for live wallpapers).
# If live-wallpaper names a video, mpvpaper plays it on every monitor: looped, muted, cropped to fill the screen.
# Otherwise hyprpaper shows the image saved in hyprpaper.conf.

LIVE="$HOME/.config/hypr/live-wallpaper"

if [ -s "$LIVE" ] && command -v mpvpaper >/dev/null; then
	wall=$(head -n1 "$LIVE")
	if [ -f "$wall" ]; then
		# panscan=1.0 crops like hyprpaper's "cover"; hwdec=auto decodes on the GPU when it can
		setsid -f mpvpaper -o "no-audio loop panscan=1.0 hwdec=auto" ALL "$wall" >/dev/null 2>&1
		exit 0
	fi
fi

setsid -f hyprpaper >/dev/null 2>&1
