-- [nfnl] fnl/config/keymaps/code.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
local code = require("utils.code")
local editor = require("utils.editor")
local files = require("utils.files")
register(
  "<leader>c",
  {
    group = "Code",
    O = { cmd = code.organize_imports_and_fix, desc = "Organize Imports + Fix All Diagnostics" },
    i = { cmd = code.add_missing_imports, desc = "Add missing imports" },
    I = { cmd = code.add_missing_and_remove_unused, desc = "Add missing + remove unused imports" },
    u = { cmd = code.remove_unused_imports, desc = "Remove unused imports" },
    F = { cmd = code.fix_all, desc = "Fix all diagnostics" },
    V = { cmd = code.select_ts_version, desc = "Select TS workspace version" },
    x = { cmd = files.smart_references, desc = "Smart References" },
    L = { cmd = "<Cmd>LspInfo<CR>", desc = "LSP Info" },
  }
)
local ts_check_group = vim.api.nvim_create_augroup("ts_check_keymaps", { clear = true })
local function _2_(ev)
  vim.keymap.set("n", "grT", editor.typescript_check, { buffer = ev.buf, desc = "TypeScript check (tsc)" })
  return vim.keymap.set("n", "grG", editor.typescript_check_go, { buffer = ev.buf, desc = "TypeScript check (tsgo)" })
end
return vim.api.nvim_create_autocmd(
  "FileType",
  {
    pattern = { "typescript", "typescriptreact", "javascript", "javascriptreact", "vue" },
    group = ts_check_group,
    callback = _2_,
  }
)
