-- [nfnl] fnl/config/keymaps.fnl
for _, lhs in ipairs({ "<leader>gd", "<leader> ", "<leader>:", "<leader>sb" }) do
  pcall(vim.keymap.del, "n", lhs)
end
require("config.keymaps.utils")
require("config.keymaps.insert")
require("config.keymaps.terminal")
require("config.keymaps.movement")
require("config.keymaps.markdown")
require("config.keymaps.pickers")
require("config.keymaps.history")
require("config.keymaps.natives")
require("config.keymaps.search")
require("config.keymaps.database")
require("config.keymaps.toggles")
require("config.keymaps.code")
require("config.keymaps.lsp")
require("config.keymaps.yank")
require("config.keymaps.inspect")
require("config.keymaps.surround")
require("config.keymaps.buffers")
require("config.keymaps.cmdline")
require("config.keymaps.git")
require("config.keymaps.github")
require("config.keymaps.diagnostics")
require("config.keymaps.textobjects")
for _, mode in ipairs({ "n", "x" }) do
  pcall(vim.keymap.del, mode, "s")
end
return nil
