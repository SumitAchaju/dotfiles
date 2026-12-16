hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,

		sensitivity = 0.5, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = true,
			scroll_factor = 0.25, -- lower = slower scrolling, default 1.0
		},
	},

	cursor = {
		warp_on_monitor_change = 1, -- 0.57: cursor jumps to the last focused window on SUPER+,/SUPER+. (-1 = follow warp_on_change_workspace)
	},

	binds = {
		drag_center_window = true, -- 0.57: center a mouse-dragged window under the cursor (already the default)
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

-- JExample per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})
