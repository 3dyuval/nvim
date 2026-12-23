-- [nfnl] fnl/workspace/dir.fnl
local function _1_()
  return vim.cmd.edit(vim.fn.fnameescape(vim.fn.expand("%:p:h")))
end
vim.keymap.set("n", "<leader>o-", _1_, { desc = "Dir listing (parent dir)" })
local function _2_()
  return vim.cmd.edit(vim.fn.fnameescape(vim.fn.getcwd()))
end
vim.keymap.set("n", "<leader>oo", _2_, { desc = "Dir listing (cwd)" })
return {}
