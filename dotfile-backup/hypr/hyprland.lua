-- =============================================================================
-- Hyprland Lua Configuration (~/.config/hypr/hyprland.lua)
-- Layout: US (QWERTY) / French (AZERTY) | Corners: Square (rounding = 0) | Keybinds: Niri
-- =============================================================================

------------------
---- MONITORS ----
------------------
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = 1.2,
})

-------------------
---- AUTOSTART ----
-------------------
local function start_kb_notify()
	hl.exec_cmd(
		[[sh -c 'pkill -f "^nc -U .*socket2\.sock"; last=""; nc -U "$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while IFS= read -r line; do case "$line" in activelayout\>\>*) layout="${line#*,}"; if [ "$layout" != "$last" ]; then last="$layout"; notify-send -u low -t 1500 -h string:x-dunst-stack-tag:kb-layout "Keyboard Layout" "$layout"; if [ "$layout" = "French" ]; then hyprctl switchxkblayout all 1 >/dev/null; else hyprctl switchxkblayout all 0 >/dev/null; fi; fi;; esac; done']]
	)
end

hl.on("hyprland.start", function()
	-- hl.exec_cmd("noctalia-shell")
	hl.exec_cmd("waybar")
	hl.exec_cmd("waypaper --restore")
	start_kb_notify()
end)

hl.on("config.reloaded", function()
	start_kb_notify()
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
hl.env("XCURSOR_SIZE", "12")
hl.env("HYPRCURSOR_SIZE", "12")

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
	general = {
		gaps_in = 0,
		gaps_out = 0,
		border_size = 1,

		col = {
			active_border = "rgba(7fc8ffff)",
			inactive_border = "rgba(505050ff)",
		},

		resize_on_border = true,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 0,
		rounding_power = 0,

		active_opacity = 0.95,
		inactive_opacity = 0.93,

		shadow = {
			enabled = true,
			range = 30,
			render_power = 3,
			color = "rgba(00000077)",
			offset = { 0, 5 },
		},

		blur = {
			enabled = true,
			size = 6,
			passes = 4,
			xray = false,
			vibrancy = 0.1696,
		},
	},

	animations = {
		enabled = true,
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		new_status = "master",
	},

	scrolling = {
		fullscreen_on_one_column = true,
		column_width = 0.5,
		explicit_column_widths = "0.33333, 0.5, 0.66667",
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
	},

	binds = {
		workspace_back_and_forth = false,
		allow_workspace_cycles = false,
		scroll_event_delay = 150,
	},
})

----------------
---- CURVES ----
----------------
hl.curve("smoothOut", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("smoothInOut", { type = "bezier", points = { { 0.4, 0 }, { 0.2, 1 } } })
hl.curve("fluentDecel", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 450, dampening = 34 })

hl.animation({ leaf = "global", enabled = true, speed = 8, bezier = "smoothOut" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "smoothOut" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.5, bezier = "fluentDecel", style = "popin 80%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.5, spring = "easy" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "smoothOut", style = "popin 85%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.5, bezier = "smoothOut", style = "slide" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 4, bezier = "smoothOut" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 2.5, bezier = "easeInOutCubic" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "smoothOut" })
hl.animation({ leaf = "layers", enabled = true, speed = 4, bezier = "smoothOut", style = "popin 90%" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "smoothOut", style = "popin 90%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 3.5, bezier = "smoothInOut", style = "popin 92%" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 3.5, bezier = "smoothOut" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 3, bezier = "smoothInOut" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, spring = "easy", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4.5, bezier = "smoothOut", style = "slide" })

---------------------------------------
---- INPUT (FR / US LAYOUT SWITCH) ----
---------------------------------------
hl.config({
	input = {
		kb_layout = "us, fr",
		kb_variant = "",
		kb_model = "",
		kb_options = "grp:alt_shift_toggle",
		kb_rules = "",
		resolve_binds_by_sym = true,
		numlock_by_default = true,

		follow_mouse = 1,
		sensitivity = 0,

		touchpad = {
			tap_to_click = true,
			natural_scroll = true,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

local mod = "SUPER"

-- Applications & Launchers
hl.bind(mod .. " + Return", hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + T", hl.dsp.exec_cmd("kitty -- nvim ~/.config/hypr/hyprland.lua"))
hl.bind(mod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mod .. " + D", hl.dsp.exec_cmd("emacs"))
hl.bind(mod .. " + B", hl.dsp.exec_cmd("librewolf"))
hl.bind(mod .. " + N", hl.dsp.exec_cmd("spotify"))
hl.bind(mod .. " + R", hl.dsp.exec_cmd("pkill -x rofi || rofi -show drun"), { dont_inhibit = true })

hl.bind(mod .. " + P", hl.dsp.exec_cmd("~/.config/rofi/powermenu.sh"), { dont_inhibit = true })
hl.bind(mod .. " + H", hl.dsp.exec_cmd("noctalia-shell ipc call controlCenter toggle"))
hl.bind(mod .. " + W", hl.dsp.exec_cmd("waypaper"))

hl.bind(mod .. " + Y", hl.dsp.exec_cmd("kitty -- yazi"))
hl.bind(mod .. " + G", hl.dsp.exec_cmd("kitty -- agy --dangerously-skip-permissions"))
hl.bind(mod .. " + ALT + S", hl.dsp.exec_cmd("pkill orca || exec orca"), { locked = true })
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("pkill -USR2 waybar || exec waybar"))

-- Audio & Media (allow when locked)
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%+ -l 1.0"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })

-- Brightness
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("brightnessctl --class=backlight set +10%"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("brightnessctl --class=backlight set 10%-"),
	{ locked = true, repeating = true }
)

-- Close Window
hl.bind(mod .. " + Q", hl.dsp.window.close())

-- Focus Windows / Columns
hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + Home", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + End", hl.dsp.focus({ direction = "right" }))

-- Move Windows / Columns
hl.bind(mod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))
hl.bind(mod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + CTRL + Home", hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + CTRL + End", hl.dsp.window.move({ direction = "right" }))

-- Move Window to Workspace Up/Down (Niri Mod+Shift+I / Mod+Shift+U & Mod+Ctrl+Page_Down / Up)
hl.bind(mod .. " + SHIFT + I", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(mod .. " + SHIFT + U", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind(mod .. " + CTRL + Page_Down", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(mod .. " + CTRL + Page_Up", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind(mod .. " + CTRL + U", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(mod .. " + CTRL + I", hl.dsp.window.move({ workspace = "r-1" }))

-- Move Window to Monitor
hl.bind(mod .. " + SHIFT + CTRL + left", hl.dsp.window.move({ monitor = "l" }))
hl.bind(mod .. " + SHIFT + CTRL + down", hl.dsp.window.move({ monitor = "d" }))
hl.bind(mod .. " + SHIFT + CTRL + up", hl.dsp.window.move({ monitor = "u" }))
hl.bind(mod .. " + SHIFT + CTRL + right", hl.dsp.window.move({ monitor = "r" }))
hl.bind(mod .. " + SHIFT + CTRL + H", hl.dsp.window.move({ monitor = "l" }))
hl.bind(mod .. " + SHIFT + CTRL + J", hl.dsp.window.move({ monitor = "d" }))
hl.bind(mod .. " + SHIFT + CTRL + K", hl.dsp.window.move({ monitor = "u" }))
hl.bind(mod .. " + SHIFT + CTRL + L", hl.dsp.window.move({ monitor = "r" }))

-- Focus Workspaces Up/Down & Previous
hl.bind(mod .. " + Page_Down", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mod .. " + Page_Up", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mod .. " + I", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mod .. " + U", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind(mod .. " + O", hl.dsp.workspace.toggle_special("overview"))
hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", function()
	local win = hl.get_active_window()
	if win and win.workspace and win.workspace.name == "special:magic" then
		hl.dispatch(hl.dsp.window.move({ workspace = "r+0" }))
	else
		hl.dispatch(hl.dsp.window.move({ workspace = "special:magic" }))
	end
end)

-- Mouse Wheel Navigation (matching Niri wheel binds)
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mod .. " + CTRL + mouse_down", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(mod .. " + CTRL + mouse_up", hl.dsp.window.move({ workspace = "r-1" }))

hl.bind(mod .. " + mouse_right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + mouse_left", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + CTRL + mouse_right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + CTRL + mouse_left", hl.dsp.window.move({ direction = "left" }))

hl.bind(mod .. " + SHIFT + mouse_down", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + SHIFT + mouse_up", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + CTRL + SHIFT + mouse_down", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + CTRL + SHIFT + mouse_up", hl.dsp.window.move({ direction = "left" }))

-- Mouse Drag & Resize
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- French AZERTY & US QWERTY Number Row Workspaces (1-10)
local azerty_keys = {
	"ampersand", -- 1
	"eacute", -- 2
	"quotedbl", -- 3
	"apostrophe", -- 4
	"parenleft", -- 5
	"minus", -- 6
	"egrave", -- 7
	"underscore", -- 8
	"ccedilla", -- 9
	"agrave", -- 10 (0)
}

for i, key in ipairs(azerty_keys) do
	local num_key = tostring(i % 10)
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mod .. " + " .. num_key, hl.dsp.focus({ workspace = i }))
	hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
	hl.bind(mod .. " + SHIFT + " .. num_key, hl.dsp.window.move({ workspace = i }))
end

-- Switch Keyboard Layout (FR <-> US) with Mod+Shift+Space (in addition to Alt+Shift)
hl.bind(mod .. " + SHIFT + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))

-- Sizing, Fullscreen, Floating & Layout
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mod .. " + CTRL + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + C", hl.dsp.window.center())
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_raw("cyclenext", "floating"))
hl.bind(mod .. " + comma", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + period", hl.dsp.window.pseudo())
hl.bind(mod .. " + ALT + parenright", hl.dsp.exec_raw("resizeactive", "-5% 0"))
hl.bind(mod .. " + ALT + equal", hl.dsp.exec_raw("resizeactive", "5% 0"))
hl.bind(mod .. " + CTRL + R", hl.dsp.exec_raw("splitratio", "exact 1.0"))

-- Screenshots (saving to ~/Pictures/Screenshots like Niri + copying to clipboard)
-- See scripts/screenshot.sh: snaps regions to whole physical pixels to avoid blur at fractional scale
local screenshot = "$HOME/.config/hypr/scripts/screenshot.sh"
hl.bind("Print", hl.dsp.exec_cmd(screenshot .. " region"))
hl.bind(mod .. " + Print", hl.dsp.exec_cmd(screenshot .. " full"))
hl.bind("CTRL + Print", hl.dsp.exec_cmd(screenshot .. " window"))

-- Escape hatch, Quit & DPMS Power Off
hl.bind(mod .. " + Escape", hl.dsp.release_input_capture(), { dont_inhibit = true })
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())
hl.bind("CTRL + ALT + Delete", hl.dsp.exit())
hl.bind(mod .. " + SHIFT + P", hl.dsp.dpms("off"))

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Ignore maximize requests from all apps
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Fix XWayland drag issues
hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

-- Firefox Picture-in-Picture floating (ported from Niri)
hl.window_rule({
	name = "firefox-pip",
	match = {
		class = "firefox$",
		title = "^Picture-in-Picture$",
	},
	float = true,
})

-- Browsers opacity (1.0 active, 0.99 inactive - ported from Niri)
hl.window_rule({
	name = "browsers-opacity",
	match = {
		class = "(?i)(librewolf|firefox|zen|helium|chrom(e|ium)|brave|vivaldi|epiphany|qutebrowser|floorp|waterfox|thorium)",
	},
	opacity = "1.0 0.99",
})

-- Kitty opacity (0.80 active, 0.85 inactive - ported from Niri)
hl.window_rule({
	name = "kitty-opacity",
	match = { class = "^kitty$" },
	opacity = "0.80 0.85",
})

-- Krita opaque (1.0 - ported from Niri)
hl.window_rule({
	name = "krita-opacity",
	match = { class = "^krita$" },
	opacity = "1.0 1.0",
})

-- Rofi floating & borderless (ported from Niri)
hl.window_rule({
	name = "rofi-floating",
	match = { class = "(?i)^rofi$" },
	float = true,
	border_size = 0,
})

-- Floating TUI popups (impala, nmtui, bluetui, btop, etc.)
hl.window_rule({
	name = "tui-floating",
	match = { class = "^tui\\.floating\\." },
	float = true,
	center = true,
	size = "875 600",
})
