-- [nfnl] fnl/plugins/lualine.fnl
local icons =
  { prettier = "\238\154\180", biome = "\238\188\181", stylua = "\243\176\162\177", eslint = "\243\176\177\186" }
local config_files = {
  prettier = {
    ".prettierrc",
    ".prettierrc.json",
    ".prettierrc.yml",
    ".prettierrc.yaml",
    ".prettierrc.json5",
    ".prettierrc.js",
    ".prettierrc.cjs",
    ".prettierrc.mjs",
    ".prettierrc.toml",
    "prettier.config.js",
    "prettier.config.cjs",
    "prettier.config.mjs",
  },
  biome = { "biome.json", "biome.jsonc" },
  stylua = { ".stylua.toml", "stylua.toml" },
  eslint = { ".eslintrc", ".eslintrc.json", ".eslintrc.js", "eslint.config.js" },
}
local function buffer_formatters()
  return require("conform").list_formatters(0)
end
local function find_config(name)
  return vim.fs.find(config_files[name], { path = vim.fn.expand("%:p:h"), upward = true, limit = 1 })[1]
end
local function formatter_label(_1_)
  local name = _1_.name
  local _2_
  if not config_files[name] or find_config(name) then
    _2_ = " \238\151\188"
  else
    _2_ = " \243\177\129\189"
  end
  return ((icons[name] or "\243\176\137\191") .. _2_)
end
local function formatter_status()
  return table.concat(vim.tbl_map(formatter_label, buffer_formatters()), " ")
end
local function open_formatter_config()
  local formatter = buffer_formatters()[1]
  local name
  do
    local t_4_ = formatter
    if nil ~= t_4_ then
      t_4_ = t_4_.name
    else
    end
    name = t_4_
  end
  local path = (name and config_files[name] and find_config(name))
  if not name then
    return vim.notify("No formatters available", vim.log.levels.INFO)
  elseif path then
    return vim.cmd.edit(vim.fn.fnameescape(path))
  else
    return vim.notify(("No config file found for " .. name), vim.log.levels.WARN)
  end
end
local function _7_(_, opts)
  opts.winbar = {}
  opts.inactive_winbar = {}
  table.insert(opts.sections.lualine_b, { formatter_status, on_click = open_formatter_config })
  return opts
end
return { "nvim-lualine/lualine.nvim", opts = _7_ }
