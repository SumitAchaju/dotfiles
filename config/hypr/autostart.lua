-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
	hl.exec_cmd("waybar")
	hl.exec_cmd("swaync") -- notifications + panel (~/.config/swaync), plays a sound via notification-sound.sh
	hl.exec_cmd("snappy-switcher --daemon")
	hl.exec_cmd("wl-paste --type text --watch cliphist store") -- clipboard history, SUPER+V
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("hypridle") -- idle dim/lock/suspend, see hypridle.conf
	hl.exec_cmd("~/.config/hypr/battery/battery-warn.py") -- low-battery dialog at 10% and 5%
	hl.exec_cmd("~/.config/hypr/menus/wallpaper-start.sh") -- wallpaper picked with SUPER+W (menus/wallpaper-menu.sh): hyprpaper for images, mpvpaper for videos
end)
