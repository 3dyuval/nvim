-- [nfnl] fnl/config/keymaps/database.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
register(
  "<leader>c",
  {
    d = {
      group = "Database",
      u = { cmd = ":DBUIToggle<CR>", desc = "Toggle DBUI" },
      f = { cmd = ":DBUIFindBuffer<CR>", desc = "Find DB buffer" },
      a = { cmd = ":DBUIAddConnection<CR>", desc = "Add connection" },
      r = { cmd = ":DBUIRenameBuffer<CR>", desc = "Rename buffer" },
      l = { cmd = ":DBUILastQueryInfo<CR>", desc = "Last query info" },
    },
  }
)
return register(
  "<leader>db",
  {
    u = { cmd = "<Cmd>DBUIToggle<CR>", desc = "Toggle DBUI" },
    f = { cmd = "<Cmd>DBUIFindBuffer<CR>", desc = "Find buffer" },
    r = { cmd = "<Cmd>DBUIRenameBuffer<CR>", desc = "Rename buffer" },
    q = { cmd = "<Cmd>DBUILastQueryInfo<CR>", desc = "Last query info" },
  }
)
