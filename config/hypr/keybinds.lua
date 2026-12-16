local programs = require("programs")
local terminal = programs.terminal
local fileManager = programs.fileManager
local menu = programs.menu
local browser = programs.browser

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
local closeWindowBind = hl.bind(mainMod .. " + BACKSPACE", hl.dsp.window.close())
-- closeWindowBind:set_enabled(false)
-- hl.bind(
-- 	mainMod .. " + M",
-- 	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
-- )
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.window.float({ action = "toggle" }))
-- Clipboard history (cliphist, watchers started in autostart.lua) in a rofi list; Enter copies and pastes (clipboard-menu.sh)
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("~/.config/hypr/menus/clipboard-menu.sh"))
-- Notification panel (swaync); SHIFT toggles Do Not Disturb
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -d -sw"))
-- Open this Hyprland config folder in VS Code
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("code ~/.config/hypr"))

-- Lock screen (hyprlock, styled in hyprlock.conf). pidof stops a second instance.
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))
-- Power menu (wlogout). pidof stops a second instance.
hl.bind("ALT + F4", hl.dsp.exec_cmd("pidof wlogout || wlogout -p layer-shell -s -b 3 -T 250 -B 250 -L 390 -R 390"))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(menu))
-- Searchable list of the scripts in scripts/; Enter runs the selected one (script-menu.sh)
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("~/.config/hypr/menus/script-menu.sh"))

-- Open the menu on the first empty workspace, so the app gets a workspace of its own
hl.bind(mainMod .. " + SHIFT + RETURN", function()
	hl.dispatch(hl.dsp.focus({ workspace = "empty" }))
	hl.dispatch(hl.dsp.exec_cmd(menu))
end)

-- Open the menu so the app joins the focused window's group (a group is created if needed).
-- group.auto_group is off (group.lua), so the next window opened within 60s is added explicitly.
-- The group is only created once the app opens, so cancelling the menu leaves nothing behind.
local pendingTarget, pendingSince
hl.bind(mainMod .. " + CTRL + RETURN", function()
	local w = hl.get_active_window()
	pendingTarget, pendingSince = w and w.address, os.time()
	hl.dispatch(hl.dsp.exec_cmd(menu))
end)
hl.on("window.open", function(win)
	local target = pendingTarget and hl.get_window("address:" .. pendingTarget)
	pendingTarget = nil
	if not target or os.time() - pendingSince > 60 then
		return
	end
	if not target.group then
		hl.dispatch(hl.dsp.group.toggle({ window = "address:" .. target.address }))
		target = hl.get_window("address:" .. target.address)
	end
	if target.group then
		target.group:add(win)
	end
end)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + X", hl.dsp.layout("togglesplit")) -- dwindle only
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.layout("swapsplit")) -- dwindle only: swap the two halves (left <-> right, top <-> bottom)

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))

-- Multi-monitor
-- Move active window to the monitor in that direction with mainMod + SHIFT + h/j/k/l
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ monitor = "l" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ monitor = "r" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.move({ monitor = "u" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.move({ monitor = "d" }))
-- Move the whole current workspace to the monitor in that direction with mainMod + CTRL + h/j/k/l
hl.bind(mainMod .. " + CTRL + h", hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mainMod .. " + CTRL + l", hl.dsp.workspace.move({ monitor = "r" }))
hl.bind(mainMod .. " + CTRL + k", hl.dsp.workspace.move({ monitor = "u" }))
hl.bind(mainMod .. " + CTRL + j", hl.dsp.workspace.move({ monitor = "d" }))
-- Focus the monitor to the left/right with mainMod + , / .
hl.bind(mainMod .. " + comma", hl.dsp.focus({ monitor = "l" }))
hl.bind(mainMod .. " + period", hl.dsp.focus({ monitor = "r" }))

--toggle workspace
hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "previous" }))

-- Windows-style window switcher (snappy-switcher, daemon started in autostart.lua)
-- --mod alt: the popup closes and switches when ALT is released
hl.bind("ALT + TAB", hl.dsp.exec_cmd("snappy-switcher next --mod alt"))
hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd("snappy-switcher prev --mod alt"))

-- screen maximize minimize
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = 1, action = "toggle" }))
hl.bind(mainMod .. " + A", hl.dsp.window.fullscreen({ mode = 0, action = "toggle" }))

--toggle workspace

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
-- Move active window to the first empty workspace
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.window.move({ workspace = "empty" }))

-- Groups (tabbed windows)
hl.bind(mainMod .. " + G", hl.dsp.group.toggle()) -- make/unmake a group
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.window.move({ out_of_group = true })) -- pull window out
hl.bind(mainMod .. " + CTRL + G", hl.dsp.group.lock()) -- lock/unlock (no args = toggle the active window's group)
hl.bind(mainMod .. " + bracketright", hl.dsp.group.next()) -- SUPER + ]
hl.bind(mainMod .. " + bracketleft", hl.dsp.group.prev()) -- SUPER + [

-- Merge every window on the current workspace into the focused window's group
hl.bind(mainMod .. " + ALT + G", function()
	local target = hl.get_active_window()
	if not target then
		return
	end
	if not target.group then
		hl.dispatch(hl.dsp.group.toggle({ window = "address:" .. target.address }))
		target = hl.get_window("address:" .. target.address)
	end
	if not target.group then
		return
	end
	for _, w in pairs(hl.get_windows({ workspace = hl.get_active_workspace() })) do
		if w.address ~= target.address and not w.group then
			target.group:add(w)
		end
	end
end)

-- Jump straight to tab N with SUPER + ALT + 1..9
for i = 1, 9 do
	hl.bind(mainMod .. " + ALT + " .. i, hl.dsp.group.active({ index = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- 0.57 window.minimize event: when an app or taskbar asks to minimize a window, park it in
-- special:minimized; an unminimize request brings it back to the current workspace.
-- SUPER+I shows/hides the minimized windows.
hl.on("window.minimize", function(win, minimized)
	if minimized then
		hl.dispatch(hl.dsp.window.move({ window = "address:" .. win.address, workspace = "special:minimized", follow = false }))
	else
		hl.dispatch(hl.dsp.window.move({ window = "address:" .. win.address, workspace = hl.get_active_workspace() }))
	end
end)
hl.bind(mainMod .. " + I", hl.dsp.workspace.toggle_special("minimized"))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Resize mode: SUPER + R, then h/j/k/l (or arrows) to resize, Escape/Enter/SUPER + R to leave
local resizeStep = 40
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
	for _, keys in ipairs({ { "h", "left" }, { "l", "right" }, { "k", "up" }, { "j", "down" } }) do
		local dx = (keys[2] == "left" and -resizeStep) or (keys[2] == "right" and resizeStep) or 0
		local dy = (keys[2] == "up" and -resizeStep) or (keys[2] == "down" and resizeStep) or 0
		for _, key in ipairs(keys) do
			hl.bind(key, hl.dsp.window.resize({ x = dx, y = dy, relative = true }), { repeating = true })
		end
	end
	hl.bind("escape", hl.dsp.submap("reset"))
	hl.bind("RETURN", hl.dsp.submap("reset"))
	hl.bind(mainMod .. " + R", hl.dsp.submap("reset"))
end)

-- Screenshots with grimblast, copied to the clipboard (and so into the cliphist history)
-- Menu with the three screenshot types (screenshot-menu.sh)
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("~/.config/hypr/menus/screenshot-menu.sh"))
-- Wallpaper picker: thumbnails of ~/Pictures/Wallpapers in rofi, applied with hyprpaper (wallpaper-menu.sh)
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("~/.config/hypr/menus/wallpaper-menu.sh"))
hl.bind("Print", hl.dsp.exec_cmd("grimblast --notify copy screen")) -- entire screen
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grimblast --notify --freeze copy area")) -- drag to select an area (or click a window)
hl.bind("ALT + Print", hl.dsp.exec_cmd("grimblast --notify copy active")) -- focused window

-- Laptop multimedia keys for volume and LCD brightness (osd/osd.py changes the level and shows it mid-screen)
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py volume up"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py volume down"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py volume mute"),
	{ locked = true, repeating = true }
)
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py volume mute"), { locked = true })
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py brightness up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py brightness down"), { locked = true, repeating = true })

-- Same without media keys: SUPER + =/- for volume, SUPER + SHIFT + =/- for brightness
hl.bind(
	mainMod .. " + equal",
	hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py volume up"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + minus",
	hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py volume down"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + SHIFT + equal",
	hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py brightness up"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + SHIFT + minus",
	hl.dsp.exec_cmd("~/.config/hypr/osd/osd.py brightness down"),
	{ locked = true, repeating = true }
)

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
