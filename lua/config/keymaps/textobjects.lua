-- [nfnl] fnl/config/keymaps/textobjects.fnl
local map = vim.keymap.set
local code = require("utils.code")
map({ "o", "v" }, "r", "i", { desc = "Inner (i)" })
map({ "o", "v" }, "t", "a", { desc = "Around (a)" })
map({ "o", "v" }, "X", "r", { desc = "Replace" })
for key, name in pairs({
  ["("] = "parentheses",
  [")"] = "parentheses",
  ["["] = "brackets",
  ["]"] = "brackets",
  ["{"] = "braces",
  ["}"] = "braces",
  ["<"] = "angle brackets",
  [">"] = "angle brackets",
  ['"'] = "quotes",
  ["'"] = "single quotes",
  w = "word",
  W = "WORD",
  p = "paragraph",
  b = "block",
  B = "Block",
}) do
  map({ "o", "x" }, ("r" .. key), ("i" .. key), { desc = ("Inner " .. name) })
  map({ "o", "x" }, ("t" .. key), ("a" .. key), { desc = ("Around " .. name) })
end
for key, _1_ in pairs({ d = { "w", "word" }, D = { "W", "WORD" } }) do
  local object = _1_[1]
  local name = _1_[2]
  map({ "o", "v" }, ("r" .. key), ("i" .. object), { desc = ("Inner " .. name) })
  map({ "o", "v" }, ("t" .. key), ("a" .. object), { desc = ("Around " .. name) })
end
map({ "o", "x" }, "r`", code.select_fenced_code_block_inner, { desc = "Inner code block" })
map({ "o", "x" }, "t`", code.select_fenced_code_block_around, { desc = "Around code block" })
return map({ "n", "o", "v" }, "te", code.select_self_closing_tag, { desc = "Select self-closing tag" })
