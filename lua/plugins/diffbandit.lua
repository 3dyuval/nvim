-- [nfnl] fnl/plugins/diffbandit.fnl
return {
  "CoreyKaylor/diffbandit.nvim",
  build = ":DiffBandit native install",
  cmd = { "DiffBandit", "DiffBanditLaunch" },
  opts = { navigation = { help_key = "?" } },
}
