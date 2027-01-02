-- [nfnl] fnl/config/keymaps/pickers.fnl
local lset = vim.keymap.set
local function _1_()
  return Snacks.picker.pickers()
end
lset("n", "<leader>ss", _1_, { desc = "Pickers (all snacks pickers)" })
local function _2_()
  return Snacks.picker.resume()
end
lset("n", "<leader><leader>", _2_, { desc = "Resume last picker" })
local function _3_()
  return require("utils.picker-extensions").open_explorer({
    layout = { preset = "sidebar" },
    focus = "list",
    auto_close = false,
  })
end
lset("n", "<leader>sr", _3_, { desc = "Explorer (persistent, no auto-close)" })
local function _4_()
  return Snacks.picker.grep()
end
lset("n", "<leader>/", _4_, { desc = "Grep (top level)" })
local function _5_()
  return Snacks.picker.git_files()
end
return lset("n", "<leader>sg", _5_, { desc = "Find git files" })
