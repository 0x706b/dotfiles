local M = {}

M.init = function()
  vim.cmd.colorscheme("cendre")

  local colors = require("cendre").colors
  M.galaxyline_colors = {
    bg = colors.bg0,
    bg0 = colors.bg1,
    bg1 = colors.bg2,
    fg = colors.fg,
    fg0 = colors.fg_dim,
    fg1 = colors.fg_dim,
    fg2 = colors.fg_dim,
    b = {
      red = colors.error,
      yellow = colors.warn,
      blue = colors.info,
    },
    n = {
      red = colors.cinder,
      yellow = colors.brass,
      blue = colors.info,
      green = colors.sap,
      magenta = colors.potassium,
    },
    git = {
      add = colors.sap,
      change = colors.brass,
      delete = colors.cinder,
    },
  }
end

return M
