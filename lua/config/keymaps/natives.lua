-- [nfnl] fnl/config/keymaps/natives.fnl
local map = vim.keymap.set
local function _1_()
  local function _2_()
    vim.cmd("nohlsearch")
    vim.cmd("diffupdate")
    vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
    return vim.cmd("mode")
  end
  return map("n", "<C-l>", _2_, { desc = "Redraw / clear search / clear multicursors" })
end
vim.schedule(_1_)
map({ "n", "x" }, "gX", "X", { desc = "Delete before cursor" })
map({ "n", "x" }, "gK", "K", { desc = "Lookup keyword" })
map({ "n", "x" }, "gh", "K", { desc = "Lookup keyword" })
map({ "n", "x" }, "d", '"_d', { desc = "Delete (black hole)" })
map("n", "dd", '"_dd', { desc = "Delete line (black hole)" })
map({ "n", "x" }, "D", '"_D', { desc = "Delete to EOL (black hole)" })
map({ "n", "x" }, "c", '"_c', { desc = "Change (black hole)" })
map("n", "cc", '"_cc', { desc = "Change line (black hole)" })
map({ "n", "x" }, "C", '"_C', { desc = "Change to EOL (black hole)" })
map({ "n", "x" }, "x", "d", { desc = "Cut (into register)" })
map("n", "xx", "dd", { desc = "Cut line (into register)" })
map({ "n", "x" }, "X", "D", { desc = "Cut to EOL (into register)" })
map("x", "p", '"_dP', { desc = "Paste over selection (keep yank)" })
map("x", "P", '"_dp', { desc = "Paste over selection (keep yank)" })
local function add_attribute()
  local ok, node = pcall(vim.treesitter.get_node)
  local tag = (ok and node)
  while tag and (tag:type() ~= "start_tag") and (tag:type() ~= "self_closing_tag") do
    tag = tag:parent()
  end
  if not tag then
    return vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("i<CR>", true, false, true), "n", false)
  else
    local attr = node
    while attr and (attr:type() ~= "attribute") and (attr:type() ~= "directive_attribute") do
      attr = attr:parent()
    end
    local _, _0, ter, tec = tag:range()
    local function _3_()
      if attr then
        local _1, _2, aer, aec = attr:range()
        return { aer, aec }
      else
        return { ter, (tec - 1) }
      end
    end
    local _let_4_ = _3_()
    local row = _let_4_[1]
    local col = _let_4_[2]
    vim.api.nvim_buf_set_text(0, row, col, row, col, { " " })
    vim.api.nvim_win_set_cursor(0, { (row + 1), (col + 1) })
    return vim.cmd("startinsert")
  end
end
map("n", "<C-j>", add_attribute, { desc = "Add attribute to tag (smart)" })
map("n", "'", "gv", { desc = "Repeat last visual selection" })
return map({ "n", "i", "v" }, "<F1>", "<nop>", { desc = "Disabled" })
