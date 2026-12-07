-- Pull in the wezterm API
local wezterm = require 'wezterm'

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices

config.default_prog = { "/run/current-system/sw/bin/fish" }

-- For example, changing the color scheme:
-- Follow system dark/light mode (`darkmode` toggle); reloads on change
local function scheme_for(appearance)
  if appearance:find 'Light' then
    return 'GruvboxLight'
  end
  return 'GruvboxDark'
end
config.color_scheme = scheme_for(wezterm.gui and wezterm.gui.get_appearance() or 'Dark')

-- Font size per host (hostname as in nixos/hosts/<host>)
local font_sizes = {
  xps9350      = { font = 24, frame = 27 },
  latitude5450 = { font = 16, frame = 17 },
}
local sizes = font_sizes[wezterm.hostname()] or { font = 12, frame = 12 }
config.font_size = sizes.font
config.window_frame = { font_size = sizes.frame }

-- and finally, return the configuration to wezterm
return config
