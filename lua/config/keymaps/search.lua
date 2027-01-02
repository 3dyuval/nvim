-- [nfnl] fnl/config/keymaps/search.fnl
local lset = vim.keymap.set
local _local_1_ = require("config.keymaps.register")
local del_very_lazy = _local_1_["del-very-lazy"]
local function _2_()
  local grug_far = require("grug-far")
  local entry = grug_far.get_last_history_entry()
  return grug_far.open({ prefills = entry })
end
lset("n", "<leader>rg", _2_, { desc = "Find and replace - last search (GrugFar)" })
local function _3_()
  return require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } })
end
lset("n", "<leader>rG", _3_, { desc = "Find and replace - current file (GrugFar)" })
local function _4_()
  return require("workspace.grug-history").pick()
end
lset("n", "<leader>rt", _4_, { desc = "Find and replace - history picker (GrugFar)" })
local function _5_()
  return require("grug-far").with_visual_selection({ visualSelectionUsage = "prefill-search" })
end
lset("v", "<leader>rg", _5_, { desc = "Find and replace - selection as search (GrugFar)" })
local function _6_()
  return require("grug-far").with_visual_selection({ visualSelectionUsage = "operate-within-range" })
end
lset("v", "<leader>rG", _6_, { desc = "Find and replace - within selection (GrugFar)" })
local function _7_()
  return Snacks.picker.buffers({ layout = { preset = "fullscreen" } })
end
lset("n", "<leader>fF", _7_, { desc = "Buffers (fullscreen)" })
local function _8_()
  return vim.cmd("Yazi")
end
lset("n", "<C-/>", _8_, { desc = "Yazi at current file" })
local function _9_()
  local last = vim.fn.getreg("/")
  return vim.api.nvim_feedkeys(("/" .. last), "t", false)
end
lset("n", "<M-/>", _9_, { desc = "Search prefilled with last term" })
local function _10_()
  return Snacks.picker.lines()
end
lset("n", "<leader>sl", _10_, { desc = "Search buffer lines" })
lset("n", "<leader>sD", "<Cmd>ProjectDiagnostics<CR>", { desc = "Project Diagnostics" })
return lset(
  "v",
  "<leader>sF",
  require("utils.search").grug_far_selection_current_file,
  { desc = "Search/Replace selection in current file (Grug-far)" }
)
