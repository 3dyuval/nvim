-- [nfnl] fnl/config/keymaps/inspect.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
local del_very_lazy = _local_1_["del-very-lazy"]
del_very_lazy("n", { "<leader>ui", "<leader>uI" })
local function aerial_toggle()
  local aerial = require("aerial")
  aerial.toggle()
  return aerial.tree_open_all()
end
local function breadcrumb_pick()
  return require("dropbar.api").pick()
end
local function _2_()
  return require("textobject-hud").open()
end
local function _3_()
  vim.treesitter.inspect_tree()
  return vim.api.nvim_input("I")
end
local function _4_()
  return require("workspace.mcp-virtual-text").qf()
end
return register(
  "<leader>i",
  {
    group = "Inspect",
    o = { cmd = _2_, desc = "Textobject HUD" },
    p = { cmd = vim.show_pos, desc = "Inspect Pos" },
    t = { cmd = _3_, desc = "Inspect Tree" },
    i = { cmd = _4_, desc = "MCP virtual text (quickfix)" },
    a = { cmd = aerial_toggle, desc = "Aerial (Outline, expanded)" },
    h = { cmd = breadcrumb_pick, desc = "Breadcrumb pick (dropbar)" },
    f = { cmd = "<Cmd>AerialFocus<CR>", desc = "Aerial (Focus)" },
    c = { cmd = "<Cmd>AerialClose<CR>", desc = "Aerial (Close)" },
  }
)
