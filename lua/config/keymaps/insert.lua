-- [nfnl] fnl/config/keymaps/insert.fnl
local map = vim.keymap.set
map("n", "s", "i", { desc = "Insert after cursor" })
map("n", "L", "I", { desc = "Insert at the start of line" })
map("n", "W", "A", { desc = "Insert at end of line" })
map("n", "S", "A", { desc = "Insert at end of line" })
map("n", "r", "i", { desc = "Insert before cursor" })
map("n", "t", "a", { desc = "Insert after cursor" })
map("n", "j", "o", { desc = "Open line below" })
map("n", "J", "O", { desc = "Open line above" })
return map("i", "<C-n>", "<Esc>", { desc = "Normal mode" })
