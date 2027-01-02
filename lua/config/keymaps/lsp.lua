-- [nfnl] fnl/config/keymaps/lsp.fnl
local lsp_nudges = { ["<leader>ca"] = "gra  (code action)", gD = "grt  (go to definition)", gR = "grr  (references)" }
for lhs, target in pairs(lsp_nudges) do
  local function _1_()
    return vim.notify(
      ("Deprecated keymap \226\128\148 use " .. target),
      vim.log.levels.WARN,
      { title = "LSP keymap moved" }
    )
  end
  vim.keymap.set("n", lhs, _1_, { desc = ("moved -> " .. target), silent = true })
end
local function goto_definition_first()
  local function _2_(o)
    local it = o.items[1]
    if it then
      vim.fn.setqflist({}, " ", { title = o.title, items = { it } })
      return vim.cmd("cfirst")
    else
      return nil
    end
  end
  return vim.lsp.buf.definition({ on_list = _2_ })
end
vim.keymap.set("n", "grt", goto_definition_first, { desc = "Go to definition (first)" })
vim.keymap.set("n", "grT", vim.lsp.buf.definition, { desc = "Go to definition (list)" })
local function _4_()
  if vim.bo.filetype == "vue" then
    return require("lsp.vue-symbols").pick("bottom")
  else
    return require("snacks").picker.lsp_symbols({ layout = "bottom" })
  end
end
return vim.keymap.set("n", "grs", _4_, { desc = "Symbols" })
