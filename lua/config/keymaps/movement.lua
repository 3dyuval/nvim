-- [nfnl] fnl/config/keymaps/movement.fnl
local map = vim.keymap.set
map({ "n", "o", "x" }, "h", "h", { desc = "Left" })
map({ "n", "o", "x" }, "a", "j", { desc = "Down" })
map({ "n", "o", "x" }, "e", "k", { desc = "Up" })
map({ "n", "o", "x" }, "i", "l", { desc = "Right" })
map({ "n", "v" }, "<PageDown>", "<C-d>zz", { desc = "Scroll down" })
map({ "n", "v" }, "<PageUp>", "<C-u>zz", { desc = "Scroll up" })
map({ "n", "o", "x" }, "<M-o>", "E", { desc = "End of WORD forward" })
map("n", "gs", require("utils.code").jump_to_matching_tag, { desc = "Jump to matching tag" })
map("n", "]s", "]s", { desc = "Next misspelled word" })
map("n", "[s", "[s", { desc = "Prev misspelled word" })
local function _1_()
  return require("todo-comments").jump_next()
end
map("n", "]t", _1_, { desc = "Next Todo Comment" })
local function _2_()
  return require("todo-comments").jump_prev()
end
map("n", "[t", _2_, { desc = "Previous Todo Comment" })
local function trouble_or_quickfix(dir, quickfix)
  local function _3_()
    local trouble = require("trouble")
    if trouble.is_open() then
      return trouble[dir]({ skip_groups = true, jump = true })
    else
      local ok, err = pcall(quickfix)
      if not ok then
        return vim.notify(err, vim.log.levels.ERROR)
      else
        return nil
      end
    end
  end
  return _3_
end
map("n", "]q", trouble_or_quickfix("next", vim.cmd.cnext), { desc = "Next Trouble/Quickfix Item" })
map("n", "[q", trouble_or_quickfix("prev", vim.cmd.cprev), { desc = "Previous Trouble/Quickfix Item" })
map("n", "H", "I", { desc = "Insert at start of line" })
map("n", "I", "A", { desc = "Insert at end of line (append)" })
map("n", "A", "i", { desc = "Insert before cursor" })
map("n", "E", "a", { desc = "Insert after cursor (append)" })
map("n", "zh", "zc", { desc = "Close fold (one)", noremap = true })
map("n", "zi", "zo", { desc = "Open fold (one)", noremap = true })
map("n", "zH", "zM", { desc = "Close all folds", noremap = true })
map("n", "zI", "zR", { desc = "Open all folds", noremap = true })
map({ "n", "o", "x" }, "k", "t", { desc = "Till before" })
map({ "n", "o", "x" }, "K", "T", { desc = "Till before backward" })
map({ "n", "o", "x" }, "w", "w", { desc = "Word forward", noremap = true })
map({ "n", "o", "x" }, "b", "b", { desc = "Word back", noremap = true })
map({ "n", "o", "x" }, "B", "B", { desc = "WORD back", noremap = true })
map({ "n", "o", "x" }, "{", "[m", { desc = "Prev comment start", noremap = true })
map({ "n", "o", "x" }, "}", "]m", { desc = "Next comment start", noremap = true })
map("n", "(", "{", { desc = "Prev paragraph", noremap = true })
map("n", ")", "}", { desc = "Next paragraph", noremap = true })
map({ "n", "o", "x" }, "[[", "[d", { desc = "Prev diagnostic", noremap = true })
map({ "n", "o", "x" }, "]]", "]d", { desc = "Next diagnostic", noremap = true })
map("n", "<C-k>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<C-y>", "<cmd>bnext<cr>", { desc = "Next buffer" })
local gs = require("gitsigns")
local function _6_()
  if vim.wo.diff then
    return vim.cmd.normal({ "]c", bang = true })
  else
    return gs.nav_hunk("next", { target = "all" })
  end
end
map("n", "<C-Down>", _6_, { desc = "Next git hunk" })
local function _8_()
  if vim.wo.diff then
    return vim.cmd.normal({ "[c", bang = true })
  else
    return gs.nav_hunk("prev", { target = "all" })
  end
end
map("n", "<C-Up>", _8_, { desc = "Prev git hunk" })
local function _10_()
  return require("workspace.mcp-virtual-text").next()
end
map("n", "]i", _10_, { desc = "Next MCP virtual text" })
local function _11_()
  return require("workspace.mcp-virtual-text").prev()
end
map("n", "[i", _11_, { desc = "Prev MCP virtual text" })
local function _12_()
  local ok, err = pcall(vim.cmd.cnext)
  if not ok then
    return vim.notify(err, vim.log.levels.ERROR)
  else
    return nil
  end
end
map("n", "]l", _12_, { desc = "Next quickfix item" })
local function _14_()
  local ok, err = pcall(vim.cmd.cprev)
  if not ok then
    return vim.notify(err, vim.log.levels.ERROR)
  else
    return nil
  end
end
map("n", "[l", _14_, { desc = "Prev quickfix item" })
map("n", "<C-S-A>", "<C-e>", { desc = "Scroll line down" })
return map("n", "<C-S-E>", "<C-y>", { desc = "Scroll line up" })
