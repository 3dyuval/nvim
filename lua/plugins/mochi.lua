-- [nfnl] fnl/plugins/mochi.fnl
local function _1_()
  local function _2_()
    return require("workspace.meta").open()
  end
  return vim.api.nvim_create_user_command("MetaView", _2_, { desc = "MetaView: browse ~/learn repos" })
end
return { "kawre/mochi.nvim", version = "*", priority = 1000, config = _1_, lazy = false }
