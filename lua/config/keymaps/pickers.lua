-- [nfnl] fnl/config/keymaps/pickers.fnl
local lset = vim.keymap.set
local function _1_()
  return vim.cmd("Yazi")
end
lset("n", "<leader><leader>", _1_, { desc = "Yazi at current file" })
local function _2_()
  return require("workspace.picker-extensions").open_explorer({
    layout = { preset = "sidebar" },
    focus = "list",
    auto_close = false,
  })
end
lset("n", "<leader>sr", _2_, { desc = "Explorer (persistent, no auto-close)" })
local function _3_()
  return Snacks.picker.grep()
end
lset("n", "<leader>/", _3_, { desc = "Grep (top level)" })
local function _4_()
  return Snacks.picker.git_files()
end
return lset("n", "<leader>sg", _4_, { desc = "Find git files" })
