-- [nfnl] fnl/plugins/diffbandit.fnl
return {
  "CoreyKaylor/diffbandit.nvim",
  build = ":DiffBandit native install",
  cmd = { "DiffBandit" },
  opts = {
    navigation = { help_key = "?" },
    review = { keys = { inbox = "gT" } },
    folder = { keys = { refresh = "<C-r>" } },
    git = {
      file_keys = { next = "<S-A>", prev = "<S-E>" },
      log = { keys = { toggle_all = "t", toggle_details = "T", refresh = "<C-r>" } },
      panel = { keys = { toggle_panel = "T", refresh = "<C-r>" } },
    },
  },
}
