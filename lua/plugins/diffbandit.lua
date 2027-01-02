-- [nfnl] fnl/plugins/diffbandit.fnl
return {
  "CoreyKaylor/diffbandit.nvim",
  build = ":DiffBandit native install",
  cmd = { "DiffBandit" },
  opts = {
    navigation = { help_key = "?" },
    git = { file_keys = { next = "<S-A>", prev = "<S-E>" }, log = { keys = { toggle_all = "t" } } },
  },
}
