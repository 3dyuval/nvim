-- [nfnl] fnl/config/keymaps/diagnostics.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
return register(
  "<leader>x",
  {
    x = { cmd = "<Cmd>Trouble diagnostics toggle<CR>", desc = "Diagnostics (Trouble)" },
    X = { cmd = "<Cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Buffer Diagnostics (Trouble)" },
    L = { cmd = "<Cmd>Trouble loclist toggle<CR>", desc = "Location List (Trouble)" },
    Q = { cmd = "<Cmd>Trouble qflist toggle<CR>", desc = "Quickfix List (Trouble)" },
    s = { cmd = "<Cmd>Trouble symbols toggle<CR>", desc = "Symbols (Trouble)" },
    S = { cmd = "<Cmd>Trouble lsp toggle<CR>", desc = "LSP references/definitions (Trouble)" },
    t = { cmd = "<Cmd>Trouble todo toggle<CR>", desc = "Todo (Trouble)" },
    T = { cmd = "<Cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<CR>", desc = "Todo/Fix/Fixme" },
  }
)
