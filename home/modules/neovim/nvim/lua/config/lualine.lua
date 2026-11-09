local colors = require("config.colorscheme.current_color").galaxyline_colors

local modes = {
  n = "normal",
  no = "normal",
  v = "visual (char)",
  V = "visual (line)",
  ["\22"] = "visual (block)",
  s = "select (char)",
  S = "select (line)",
  ["\19"] = "select (block)",
  i = "insert",
  ic = "completion",
  ix = "completion",
  R = "replace",
  Rc = "completion",
  Rx = "completion",
  c = "command",
  cv = "ex",
  ce = "normal ex",
  r = "hit enter",
  ["r?"] = "confirm",
  ["!"] = "command",
  t = "terminal",
}
local mode_colors = {
  n = colors.fg2,
  i = colors.n.green,
  v = colors.n.blue,
  V = colors.n.blue,
  ["\22"] = colors.n.blue,
  c = colors.n.red,
  no = colors.n.magenta,
  s = colors.n.yellow,
  S = colors.n.yellow,
  ["\19"] = colors.n.yellow,
  ic = colors.n.yellow,
  R = colors.n.magenta,
  Rv = colors.n.magenta,
  cv = colors.n.red,
  ce = colors.n.red,
  r = colors.n.blue,
  rm = colors.n.blue,
  ["r?"] = colors.n.blue,
  ["!"] = colors.n.red,
  t = colors.n.red,
}
local buffer_icons = {
  help = "  ",
  defx = "  ",
  nerdtree = "  ",
  denite = "  ",
  ["vim-plug"] = "  ",
  dbui = "  ",
  magit = "  ",
  NvimTree = "  ",
  ["coc-explorer"] = "  ",
}

local normal = { fg = colors.fg2, bg = colors.bg1 }

local function mode_color()
  return { fg = mode_colors[vim.fn.mode()] or colors.fg2, gui = "bold" }
end

local function has_file()
  return vim.fn.expand("%:t") ~= ""
end

local function in_git()
  return vim.bo.buftype ~= "terminal" and (vim.b.gitsigns_head or "") ~= ""
end

local function show_lsp()
  return vim.bo.filetype ~= "" and vim.bo.filetype ~= "dashboard"
end

local function has_diagnostic(severity)
  return function()
    return #vim.diagnostic.get(0, { severity = severity }) > 0
  end
end

local function escape(text)
  -- Lua function components are inserted into 'statusline' verbatim.
  return (text or ""):gsub("%%", "%%%%")
end

local function filepath()
  local path = vim.fn.expand("%:p")
  local cwd = vim.fn.getcwd():gsub("/+$", "") .. "/"
  if path:sub(1, #cwd) == cwd then
    path = path:sub(#cwd + 1)
  end
  local width = math.floor(vim.fn.winwidth(0) / 3)
  if #path > width then
    path = "<" .. path:sub(-width - 2)
  end
  if (vim.bo.readonly and vim.bo.filetype ~= "help") or (vim.bo.modifiable and vim.bo.modified) then
    path = path .. " "
  end
  return escape(path)
end

local function icon_color()
  local _, color = require("nvim-web-devicons").get_icon_color(
    vim.fn.expand("%:t"),
    vim.fn.expand("%:e"),
    { default = true }
  )
  return { fg = color or colors.fg2 }
end

require("lualine").setup({
  options = {
    globalstatus = vim.o.laststatus == 3,
    theme = { normal = { c = normal }, inactive = { c = normal } },
    section_separators = "",
    component_separators = "",
  },
  sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {
      {
        function()
          return "▊"
        end,
        color = mode_color,
        padding = { left = 0, right = 1 },
      },
      {
        function()
          return modes[vim.fn.mode()] or vim.fn.mode()
        end,
        color = mode_color,
        padding = { left = 0, right = 1 },
      },
      {
        "branch",
        cond = in_git,
        icon = "<-",
        color = { fg = colors.bg, bg = colors.fg2, gui = "bold" },
        separator = { left = "", right = "" },
        padding = { left = 1, right = 1 },
      },
      {
        "diff",
        cond = function()
          return vim.fn.winwidth(0) > 100
        end,
        symbols = { added = " ", modified = "", removed = " " },
        diff_color = {
          added = { fg = colors.git.add },
          modified = { fg = colors.git.change },
          removed = { fg = colors.git.delete },
        },
      },
      { filepath, cond = has_file },
    },
    lualine_x = {
      { "fileformat", icons_enabled = false, cond = has_file, padding = { left = 0, right = 1 } },
      {
        function()
          return vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.o.encoding
        end,
        cond = has_file,
        padding = { left = 0, right = 1 },
      },
      { "filesize", cond = has_file, padding = { left = 0, right = 1 } },
      {
        function()
          return ""
        end,
        cond = has_file,
        padding = { left = 0, right = 1 },
      },
      { "filetype", cond = has_file, color = icon_color, padding = { left = 0, right = 1 } },
      {
        function()
          return string.format("%3d : %2d", vim.fn.line("."), vim.fn.col("."))
        end,
        color = { fg = colors.bg, bg = colors.fg2 },
        separator = { left = "", right = "" },
        padding = { left = 1, right = 1 },
      },
      { "progress", color = { gui = "bold" } },
      {
        function()
          return ""
        end,
        cond = has_diagnostic(vim.diagnostic.severity.ERROR),
        color = { fg = colors.b.red, bg = colors.bg1 },
        padding = 0,
      },
      {
        "diagnostics",
        sources = { "nvim_diagnostic" },
        sections = { "error" },
        symbols = { error = " " },
        color = { fg = colors.bg, bg = colors.b.red },
        diagnostics_color = { error = { fg = colors.bg, bg = colors.b.red } },
        update_in_insert = true,
        padding = 0,
      },
      {
        function()
          return ""
        end,
        cond = has_diagnostic(vim.diagnostic.severity.ERROR),
        color = function()
          return {
            fg = colors.b.red,
            bg = has_diagnostic(vim.diagnostic.severity.WARN)() and colors.b.yellow or colors.bg1,
          }
        end,
        padding = 0,
      },
      {
        function()
          return ""
        end,
        cond = function()
          return not has_diagnostic(vim.diagnostic.severity.ERROR)()
            and has_diagnostic(vim.diagnostic.severity.WARN)()
        end,
        color = { fg = colors.b.yellow, bg = colors.bg1 },
        padding = 0,
      },
      {
        "diagnostics",
        sources = { "nvim_diagnostic" },
        sections = { "warn" },
        symbols = { warn = " " },
        color = { fg = colors.bg, bg = colors.b.yellow },
        diagnostics_color = { warn = { fg = colors.bg, bg = colors.b.yellow } },
        update_in_insert = true,
        padding = 0,
      },
      {
        function()
          return ""
        end,
        cond = has_diagnostic(vim.diagnostic.severity.WARN),
        color = { fg = colors.b.yellow, bg = colors.bg1 },
        padding = 0,
      },
      {
        "diagnostics",
        sources = { "nvim_diagnostic" },
        sections = { "hint" },
        symbols = { hint = " " },
        color = { fg = colors.b.blue, bg = colors.bg1 },
        diagnostics_color = { hint = { fg = colors.b.blue, bg = colors.bg1 } },
        update_in_insert = true,
        padding = 0,
      },
    },
    lualine_y = {},
    lualine_z = {},
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = { { "filetype", icons_enabled = false, color = { fg = colors.fg1, gui = "bold" } } },
    lualine_x = {
      {
        function()
          return buffer_icons[vim.bo.filetype] or ""
        end,
        color = { fg = colors.fg1, gui = "bold" },
        padding = 0,
      },
    },
    lualine_y = {},
    lualine_z = {},
  },
})

vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach", "DiagnosticChanged" }, {
  group = vim.api.nvim_create_augroup("StatuslineRefresh", { clear = true }),
  callback = function()
    vim.schedule(function()
      require("lualine").refresh({ place = { "statusline" } })
    end)
  end,
})
