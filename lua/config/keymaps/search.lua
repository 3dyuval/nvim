-- [nfnl] fnl/config/keymaps/search.fnl
local lset = vim.keymap.set
local _local_1_ = require("config.keymaps.register")
local del_very_lazy = _local_1_["del-very-lazy"]
del_very_lazy("n", { "<leader>fE" })
local function _2_()
  return require("utils.picker-extensions").open_explorer({
    layout = { preset = "sidebar" },
    focus = "list",
    auto_close = false,
  })
end
lset("n", "<leader>sE", _2_, { desc = "Explorer (persistent, no auto-close)" })
local function _3_()
  local grug_far = require("grug-far")
  local entry = grug_far.get_last_history_entry()
  return grug_far.open({ prefills = entry })
end
lset("n", "<leader>rg", _3_, { desc = "Find and replace - last search (GrugFar)" })
local function _4_()
  return require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } })
end
lset("n", "<leader>rG", _4_, { desc = "Find and replace - current file (GrugFar)" })
local function _5_()
  return require("workspace.grug-history").pick()
end
lset("n", "<leader>rt", _5_, { desc = "Find and replace - history picker (GrugFar)" })
local function _6_()
  return require("grug-far").with_visual_selection({ visualSelectionUsage = "prefill-search" })
end
lset("v", "<leader>rg", _6_, { desc = "Find and replace - selection as search (GrugFar)" })
local function _7_()
  return require("grug-far").with_visual_selection({ visualSelectionUsage = "operate-within-range" })
end
lset("v", "<leader>rG", _7_, { desc = "Find and replace - within selection (GrugFar)" })
local function _8_()
  return Snacks.picker.buffers({ layout = { preset = "fullscreen" } })
end
lset("n", "<leader>fF", _8_, { desc = "Buffers (fullscreen)" })
local function _9_()
  return vim.cmd("Yazi")
end
lset("n", "<C-/>", _9_, { desc = "Yazi at current file" })
local function _10_()
  local last = vim.fn.getreg("/")
  return vim.api.nvim_feedkeys(("/" .. last), "t", false)
end
lset("n", "<M-/>", _10_, { desc = "Search prefilled with last term" })
local function _11_()
  return Snacks.picker.grep()
end
return lset("n", "<leader>/", _11_, { desc = "Grep (top level)" })
