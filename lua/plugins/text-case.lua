-- [nfnl] fnl/plugins/text-case.fnl
local function _1_()
  return require("textcase").operator()
end
local function _2_()
  return require("textcase").operator()
end
local function _3_()
  return require("textcase").current_word("to_camel_case")
end
local function _4_()
  return require("textcase").current_word("to_lower_case")
end
local function _5_()
  return require("textcase").current_word("to_snake_case")
end
local function _6_()
  return require("textcase").current_word("to_dash_case")
end
local function _7_()
  return require("textcase").current_word("to_upper_case")
end
local function _8_()
  return require("textcase").current_word("to_title_dash_case")
end
local function _9_()
  return require("textcase").current_word("to_title_case")
end
local function _10_()
  return require("textcase").current_word("to_constant_case")
end
local function _11_()
  return require("textcase").current_word("to_pascal_case")
end
local function _12_()
  return require("textcase").setup({
    default_keymappings_enabled = true,
    prefix = "gu",
    enabled_methods = {
      "to_upper_case",
      "to_lower_case",
      "to_snake_case",
      "to_dash_case",
      "to_title_dash_case",
      "to_constant_case",
      "to_camel_case",
      "to_pascal_case",
      "to_title_case",
      "to_path_case",
    },
  })
end
return {
  "johmsalas/text-case.nvim",
  enabled = true,
  event = "VeryLazy",
  keys = {
    { "gu.", _1_, mode = "n", desc = "Text Case Operator" },
    { "gu.", _2_, mode = "x", desc = "Text Case Operator" },
    { "gul", _3_, mode = "n", desc = "toCamelCase" },
    { "guu", _4_, mode = "n", desc = "to lower" },
    { "gus", _5_, mode = "n", desc = "to_snake_case" },
    { "guk", _6_, mode = "n", desc = "to-kebab-case" },
    { "guU", _7_, mode = "n", desc = "to UPPER" },
    { "gud", _8_, mode = "n", desc = "to Title-Dash-Case" },
    { "gut", _9_, mode = "n", desc = "to Title Case" },
    { "guC", _10_, mode = "n", desc = "to CONSTANT_CASE" },
    { "guP", _11_, mode = "n", desc = "ToPascalCase" },
  },
  config = _12_,
}
