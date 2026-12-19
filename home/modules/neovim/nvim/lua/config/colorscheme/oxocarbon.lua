local M = {}

M.init = function()
  vim.opt.background = "dark"
  vim.cmd.colorscheme("oxocarbon")

  local colors = require("oxocarbon").oxocarbon

  M.galaxyline_colors = {
    bg = colors.base00,
    bg0 = colors.base00,
    bg1 = colors.base01,
    fg = colors.base05,
    fg0 = colors.base05,
    fg1 = colors.base05,
    fg2 = colors.base04,
    b = {
      red = colors.base10,
      yellow = colors.base09,
      blue = colors.base11,
    },
    n = {
      red = colors.base10,
      yellow = colors.base09,
      blue = colors.base11,
      green = colors.base13,
      magenta = colors.base14,
    },
    git = {
      add = colors.base13,
      change = colors.base09,
      delete = colors.base10,
    },
  }
end

return M
