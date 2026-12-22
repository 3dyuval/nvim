-- [nfnl] fnl/config/keymaps/markdown.fnl
local base = "Checkmate "
local function register_checkmate(bufnr, prefix, node)
  for key, tail in pairs(node) do
    local lhs = (prefix .. key)
    if type(tail) == "string" then
      vim.keymap.set(
        "n",
        lhs,
        ("<Cmd>" .. base .. tail .. "<CR>"),
        { buffer = bufnr, silent = true, desc = (base .. tail) }
      )
    elseif (type(tail) == "table") and tail.fn then
      vim.keymap.set("n", lhs, tail.fn, { buffer = bufnr, desc = tail.desc })
    else
      register_checkmate(bufnr, lhs, tail)
    end
  end
  return nil
end
local function smart_check_or_create()
  local cm = require("checkmate")
  if cm.get_todo() then
    return cm.check()
  else
    return cm.create()
  end
end
local function toggle_or_create_checked()
  local cm = require("checkmate")
  if cm.get_todo() then
    return cm.toggle()
  else
    return cm.create({ target_state = "checked" })
  end
end
local tree = {
  ["<C-S-CR>"] = { fn = toggle_or_create_checked, desc = "Toggle todo (create checked if none)" },
  ["<leader>t"] = {
    ["<CR>"] = { fn = smart_check_or_create, desc = "Check todo (create if none)" },
    y = "check",
    x = "uncheck",
    c = "archive",
    l = "lint",
    ["="] = "cycle_next",
    ["-"] = "cycle_previous",
    X = "remove_all_metadata",
    ["]"] = "metadata jump_next",
    ["["] = "metadata jump_previous",
    v = "metadata select_value",
  },
}
local function register_links(bufnr)
  vim.keymap.set("n", "<leader>tl", "gliw", { buffer = bufnr, desc = "Add link to word" })
  return vim.keymap.set("v", "<leader>tl", "gl", { buffer = bufnr, desc = "Add link (visual)" })
end
local group = vim.api.nvim_create_augroup("checkmate_keymaps", { clear = true })
local function _4_(ev)
  return register_checkmate(ev.buf, "", tree)
end
vim.api.nvim_create_autocmd("FileType", { pattern = "markdown", group = group, callback = _4_ })
local function _5_(ev)
  return register_links(ev.buf)
end
return vim.api.nvim_create_autocmd(
  "FileType",
  { pattern = { "markdown", "text", "feature", "gitcommit" }, group = group, callback = _5_ }
)
