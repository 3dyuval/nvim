-- [nfnl] fnl/plugins/crease.fnl
return {
  "MarcusSanchez/crease.nvim",
  event = "BufReadPost",
  opts = { keys = { caret = { i = true, X = false, l = false, r = false, v = false, x = false } } },
}
