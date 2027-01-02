-- [nfnl] fnl/config/keymaps/history.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
local function _2_()
  return Snacks.picker.git_log_file()
end
local function _3_()
  return Snacks.picker.git_log()
end
return register(
  "<leader>h",
  {
    group = "History",
    s = { cmd = _2_, desc = "Git log (current file)" },
    l = { cmd = _3_, desc = "Git log" },
    f = { cmd = "<Cmd>DiffviewFileHistory .<CR>", desc = "Diffview file history (all files)" },
    u = { cmd = "<Cmd>undolist<CR>", desc = "View undo list" },
  }
)
