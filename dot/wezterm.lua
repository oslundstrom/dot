-- Pull in the wezterm API
local wezterm = require 'wezterm'

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices

config.default_prog = { "/run/current-system/sw/bin/fish" }

-- For example, changing the color scheme:
config.color_scheme = 'GruvboxLight'

config.font_size = 24
config.window_frame = { font_size = 27 }

-- and finally, return the configuration to wezterm
return config
