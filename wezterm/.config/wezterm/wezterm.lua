-- Initialize Configuration
local wezterm = require("wezterm")
local config = wezterm.config_builder()
-- Opaque: with transparency the wallpaper changes the black.
local opacity = 1

-- Font
config.font = wezterm.font_with_fallback({
	{
		family = "JetBrainsMono NF",
		weight = "Regular",
	},
	"SF Pro",
})
config.font_size = 12
config.line_height = 1.1

-- Colors
-- The same colours as Herdr (herdr/.config/herdr-app/themes/calm-dark.json) and SketchyBar.
config.color_schemes = {
	["Calm Dark"] = {
		background = "#111111",
		foreground = "#e0e0e0",
		cursor_bg = "#e0e0e0",
		cursor_border = "#e0e0e0",
		cursor_fg = "#111111",
		selection_bg = "#33414f",
		selection_fg = "#e0e0e0",
		split = "#262626",
		ansi = { "#454545", "#dc8c95", "#a6bd91", "#d8be87", "#96b2d7", "#b5a2ce", "#8cbdc3", "#e0e0e0" },
		brights = { "#8c8c8c", "#f0a5ad", "#bad5a2", "#ead2a1", "#b0cbef", "#cbb7e6", "#a4d5db", "#f2f2f2" },
		tab_bar = {
			background = "#000000",
			active_tab = { bg_color = "#262626", fg_color = "#e0e0e0" },
			inactive_tab = { bg_color = "#000000", fg_color = "#8f8f8f" },
			inactive_tab_hover = { bg_color = "#1a1a1a", fg_color = "#e0e0e0" },
			new_tab = { bg_color = "#000000", fg_color = "#8f8f8f" },
			new_tab_hover = { bg_color = "#1a1a1a", fg_color = "#e0e0e0" },
		},
	},
}
config.color_scheme = "Calm Dark"
config.window_frame = {
	active_titlebar_bg = "#000000",
	inactive_titlebar_bg = "#000000",
}

-- Shell (Windows: PowerShell 7+ instead of Windows PowerShell 5.1)
if wezterm.target_triple:find("windows") then
	config.default_prog = { "pwsh.exe", "-NoLogo" }
end

-- Window
-- config.initial_rows = 45
-- config.initial_cols = 180
config.window_decorations = "RESIZE"
config.window_background_opacity = opacity
config.macos_window_background_blur = 100
config.window_close_confirmation = "NeverPrompt"
config.win32_system_backdrop = "Acrylic"
-- config.max_fps = 144
-- config.animation_fps = 60
-- config.cursor_blink_rate = 250

config.window_padding = {
	left = 5,
	right = 5,
	top = 5,
	bottom = 5,
}

-- Tabs
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.show_tab_index_in_tab_bar = false
config.use_fancy_tab_bar = true

-- Keybindings
config.keys = {
	-- Remap paste for clipboard history compatibility
	-- { key = "v", mods = "CTRL", action = wezterm.action({ PasteFrom = "Clipboard" }) },
	{ key = '"', mods = "CTRL|SHIFT", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },
	{ key = "%", mods = "CTRL|SHIFT", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
	{ key = "8", mods = "CTRL", action = wezterm.action.PaneSelect },
	{ key = "h", mods = "CTRL", action = wezterm.action.ActivatePaneDirection("Left") },
	{ key = "j", mods = "CTRL", action = wezterm.action.ActivatePaneDirection("Down") },
	{ key = "k", mods = "CTRL", action = wezterm.action.ActivatePaneDirection("Up") },
	{ key = "l", mods = "CTRL", action = wezterm.action.ActivatePaneDirection("Right") },
}

return config
