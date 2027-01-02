-- [nfnl] fnl/config/keymaps/config.fnl
local map = vim.keymap.set
local editor = require("utils.editor")
return map("n", "<leader>rk", editor.reload_keymaps, { desc = "Reload keymaps" })
