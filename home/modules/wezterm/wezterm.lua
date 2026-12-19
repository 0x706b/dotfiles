local wezterm = require 'wezterm'

local config = wezterm.config_builder()

config.color_scheme_dirs = { wezterm.config_dir .. '/themes' }
config.color_scheme = 'kanagawa-dragon'
-- config.force_reverse_video_cursor = true -- kanagawa dragon

config.inactive_pane_hsb = {
  saturation = 0.75
}

config.font = wezterm.font 'PragmataPro Mono Liga'

-- config.freetype_interpreter_version = 35
-- config.freetype_load_flags = 'NO_HINTING'
-- config.freetype_load_target = 'Light'
-- config.dpi = 92
config.line_height = 1.0

config.enable_tab_bar = false
config.term = "wezterm"

return config
