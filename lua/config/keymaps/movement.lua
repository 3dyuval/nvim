-- [nfnl] fnl/config/keymaps/movement.fnl
local lset = vim.keymap.set
lset({ "n", "o", "x" }, "h", "h", { desc = "Left" })
lset({ "n", "o", "x" }, "a", "j", { desc = "Down" })
lset({ "n", "o", "x" }, "e", "k", { desc = "Up" })
lset({ "n", "o", "x" }, "i", "l", { desc = "Right" })
lset({ "n", "v" }, "<PageDown>", "<C-d>zz", { desc = "Scroll down" })
lset({ "n", "v" }, "<PageUp>", "<C-u>zz", { desc = "Scroll up" })
lset({ "n", "o", "x" }, "<M-o>", "E", { desc = "End of WORD forward" })
lset("n", "o", "<C-o>", { desc = "Jumplist backward" })
lset("n", "O", "<C-i>", { desc = "Jumplist forward" })
lset("n", "gs", require("utils.code").jump_to_matching_tag, { desc = "Jump to matching tag" })
lset("n", "]s", "]s", { desc = "Next misspelled word" })
lset("n", "[s", "[s", { desc = "Prev misspelled word" })
local function _1_()
  return require("todo-comments").jump_next()
end
lset("n", "]t", _1_, { desc = "Next Todo Comment" })
local function _2_()
  return require("todo-comments").jump_prev()
end
lset("n", "[t", _2_, { desc = "Previous Todo Comment" })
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
lset("n", "]q", trouble_or_quickfix("next", vim.cmd.cnext), { desc = "Next Trouble/Quickfix Item" })
lset("n", "[q", trouble_or_quickfix("prev", vim.cmd.cprev), { desc = "Previous Trouble/Quickfix Item" })
local function treewalk_skip_folded(dir)
  local function _6_()
    local tw = require("treewalker")
    local origin = vim.api.nvim_win_get_cursor(0)
    tw[dir]()
    local guard = 50
    local stuck = false
    while not stuck and (guard > 0) and (vim.fn.foldclosed(vim.fn.line(".")) ~= -1) do
      guard = (guard - 1)
      local fold_start = vim.fn.foldclosed(vim.fn.line("."))
      tw.down()
      if vim.fn.foldclosed(vim.fn.line(".")) == fold_start then
        stuck = true
      else
      end
    end
    if stuck or (guard == 0) then
      return vim.api.nvim_win_set_cursor(0, origin)
    else
      return nil
    end
  end
  return _6_
end
lset("n", "H", treewalk_skip_folded("left"), { desc = "Treewalk out (skip folded)", silent = true })
lset("n", "I", treewalk_skip_folded("right"), { desc = "Treewalk in (skip folded)", silent = true })
local function goto_enclosing_node_start()
  if not pcall(vim.treesitter.get_parser, 0) then
    return false
  else
    local node = vim.treesitter.get_node()
    if not node then
      return false
    else
      local block = nil
      local iter = node
      while iter and not block do
        local sr, _, er, _0 = iter:range()
        if er > sr then
          block = iter
        else
          iter = iter:parent()
        end
      end
      if block then
        local sr, sc = block:range()
        vim.api.nvim_win_set_cursor(0, { (sr + 1), sc })
      else
      end
      return (block ~= nil)
    end
  end
end
local function _13_()
  if goto_enclosing_node_start() then
    pcall(vim.cmd, "normal! zc")
  else
  end
  return require("treewalker").left()
end
lset("n", "<M-h>", _13_, { desc = "Close enclosing fold + treewalk out", silent = true })
local function _15_()
  if goto_enclosing_node_start() then
    pcall(vim.cmd, "normal! zo")
  else
  end
  return require("treewalker").right()
end
lset("n", "<M-i>", _15_, { desc = "Open enclosing fold + treewalk in", silent = true })
local function _17_()
  if pcall(vim.treesitter.get_parser, 0) then
    local tw = require("treewalker")
    local row = vim.fn.line(".")
    tw.move_up()
    if row == vim.fn.line(".") then
      return tw.move_out()
    else
      return nil
    end
  else
    return nil
  end
end
lset("n", "E", _17_, { desc = "Treewalk prev sibling (else out)", silent = true })
lset("n", "A", "<cmd>Treewalker Down<cr>", { desc = "Treewalk next sibling", silent = true })
lset("n", "zh", "zc", { desc = "Close fold (one)", noremap = true })
lset("n", "zi", "zo", { desc = "Open fold (one)", noremap = true })
lset("n", "zH", "zM", { desc = "Close all folds", noremap = true })
lset("n", "zI", "zR", { desc = "Open all folds", noremap = true })
lset({ "n", "o", "x" }, "k", "t", { desc = "Till before" })
lset({ "n", "o", "x" }, "K", "T", { desc = "Till before backward" })
lset({ "n", "o", "x" }, "w", "w", { desc = "Word forward", noremap = true })
lset({ "n", "o", "x" }, "b", "b", { desc = "Word back", noremap = true })
lset({ "n", "o", "x" }, "B", "B", { desc = "WORD back", noremap = true })
lset({ "n", "o", "x" }, "{", "[m", { desc = "Prev comment start", noremap = true })
lset({ "n", "o", "x" }, "}", "]m", { desc = "Next comment start", noremap = true })
lset("n", "(", "{", { desc = "Prev paragraph", noremap = true })
lset("n", ")", "}", { desc = "Next paragraph", noremap = true })
lset({ "n", "o", "x" }, "[[", "[d", { desc = "Prev diagnostic", noremap = true })
lset({ "n", "o", "x" }, "]]", "]d", { desc = "Next diagnostic", noremap = true })
lset("n", "<C-k>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
lset("n", "<C-y>", "<cmd>bnext<cr>", { desc = "Next buffer" })
local gs = require("gitsigns")
local function _20_()
  if vim.wo.diff then
    return vim.cmd.normal({ "]c", bang = true })
  else
    return gs.nav_hunk("next", { target = "all" })
  end
end
lset("n", "<C-Down>", _20_, { desc = "Next git hunk" })
local function _22_()
  if vim.wo.diff then
    return vim.cmd.normal({ "[c", bang = true })
  else
    return gs.nav_hunk("prev", { target = "all" })
  end
end
lset("n", "<C-Up>", _22_, { desc = "Prev git hunk" })
local function _24_()
  return require("workspace.mcp-virtual-text").next()
end
lset("n", "]i", _24_, { desc = "Next MCP virtual text" })
local function _25_()
  return require("workspace.mcp-virtual-text").prev()
end
lset("n", "[i", _25_, { desc = "Prev MCP virtual text" })
local function _26_()
  local ok, err = pcall(vim.cmd.cnext)
  if not ok then
    return vim.notify(err, vim.log.levels.ERROR)
  else
    return nil
  end
end
lset("n", "]l", _26_, { desc = "Next quickfix item" })
local function _28_()
  local ok, err = pcall(vim.cmd.cprev)
  if not ok then
    return vim.notify(err, vim.log.levels.ERROR)
  else
    return nil
  end
end
lset("n", "[l", _28_, { desc = "Prev quickfix item" })
lset("n", "<C-S-A>", "<C-e>", { desc = "Scroll line down" })
return lset("n", "<C-S-E>", "<C-y>", { desc = "Scroll line up" })
