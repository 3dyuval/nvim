-- [nfnl] fnl/config/keymaps/textobjects.fnl
local map = vim.keymap.set
local code = require("utils.code")
map({ "o", "v" }, "t", "i", { desc = "Inner (i)" })
map({ "o", "v" }, "l", "a", { desc = "Around (a)" })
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
  map({ "o", "x" }, ("t" .. key), ("i" .. key), { desc = ("Inner " .. name) })
  map({ "o", "x" }, ("l" .. key), ("a" .. key), { desc = ("Around " .. name) })
end
for key, _1_ in pairs({ d = { "w", "word" }, D = { "W", "WORD" } }) do
  local object = _1_[1]
  local name = _1_[2]
  map({ "o", "v" }, ("t" .. key), ("i" .. object), { desc = ("Inner " .. name) })
  map({ "o", "v" }, ("l" .. key), ("a" .. object), { desc = ("Around " .. name) })
end
map({ "o", "x" }, "t`", code.select_fenced_code_block_inner, { desc = "Inner code block" })
map({ "o", "x" }, "l`", code.select_fenced_code_block_around, { desc = "Around code block" })
return map({ "n", "o", "v" }, "le", code.select_self_closing_tag, { desc = "Select self-closing tag" })
