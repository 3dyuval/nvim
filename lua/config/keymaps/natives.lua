-- [nfnl] fnl/config/keymaps/natives.fnl
local lset = vim.keymap.set
local function _1_()
  local function _2_()
    vim.cmd("nohlsearch")
    vim.cmd("diffupdate")
    vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
    return vim.cmd("mode")
  end
  return lset("n", "<C-l>", _2_, { desc = "Redraw / clear search / clear multicursors" })
end
vim.schedule(_1_)
lset({ "n", "x" }, "gX", "X", { desc = "Delete before cursor" })
lset({ "n", "x" }, "gK", "K", { desc = "Lookup keyword" })
lset({ "n", "x" }, "gh", "K", { desc = "Lookup keyword" })
lset({ "n", "x" }, "d", '"_d', { desc = "Delete (black hole)" })
lset("n", "dd", '"_dd', { desc = "Delete line (black hole)" })
lset({ "n", "x" }, "D", '"_D', { desc = "Delete to EOL (black hole)" })
lset({ "n", "x" }, "c", '"_c', { desc = "Change (black hole)" })
lset("n", "cc", '"_cc', { desc = "Change line (black hole)" })
lset({ "n", "x" }, "C", '"_C', { desc = "Change to EOL (black hole)" })
lset({ "n", "x" }, "x", "d", { desc = "Cut (into register)" })
lset("n", "xx", "dd", { desc = "Cut line (into register)" })
lset({ "n", "x" }, "X", "D", { desc = "Cut to EOL (into register)" })
lset("x", "p", '"_dP', { desc = "Paste over selection (keep yank)" })
lset("x", "P", '"_dp', { desc = "Paste over selection (keep yank)" })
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
lset("n", "<C-j>", add_attribute, { desc = "Add attribute to tag (smart)" })
lset("n", "'", "gv", { desc = "Repeat last visual selection" })
return lset({ "n", "i", "v" }, "<F1>", "<nop>", { desc = "Disabled" })
