-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- Laptop panel (main)
hl.monitor({
	output = "eDP-1",
	mode = "preferred",
	position = "auto",
	scale = "1.2",
})

-- External MSI monitor
hl.monitor({
	output = "HDMI-A-1",
	mode = "preferred",
	position = "auto-right",
	scale = "1",
	-- mirror = "eDP-1",
})

-- Fallback for any other monitor
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "1",
})
