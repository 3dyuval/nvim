-- [nfnl] fnl/config/keymaps/insert.fnl
local lset = vim.keymap.set
lset("n", "s", "i", { desc = "Insert after cursor" })
lset("n", "L", "I", { desc = "Insert at the start of line" })
lset("n", "W", "A", { desc = "Insert at end of line" })
lset("n", "S", "A", { desc = "Insert at end of line" })
lset("n", "r", "i", { desc = "Insert before cursor" })
lset("n", "t", "a", { desc = "Insert after cursor" })
lset("n", "j", "o", { desc = "Open line below" })
lset("n", "J", "O", { desc = "Open line above" })
return lset("i", "<C-n>", "<Esc>", { desc = "Normal mode" })
