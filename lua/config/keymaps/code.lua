-- [nfnl] fnl/config/keymaps/code.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
local code = require("utils.code")
local editor = require("utils.editor")
return register(
  "<leader>c",
  {
    group = "Code",
    O = { cmd = code.organize_imports_and_fix, desc = "Organize Imports + Fix All Diagnostics" },
    i = { cmd = code.add_missing_imports, desc = "Add missing imports" },
    I = { cmd = code.add_missing_and_remove_unused, desc = "Add missing + remove unused imports" },
    u = { cmd = code.remove_unused_imports, desc = "Remove unused imports" },
    F = { cmd = code.fix_all, desc = "Fix all diagnostics" },
    V = { cmd = code.select_ts_version, desc = "Select TS workspace version" },
    t = { cmd = editor.typescript_check, desc = "TypeScript check (tsc)" },
    g = { cmd = editor.typescript_check_go, desc = "TypeScript check (tsgo)" },
    C = { cmd = ":Claude<CR>", desc = "Claude replace" },
  }
)
