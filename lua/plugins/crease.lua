-- [nfnl] fnl/plugins/crease.fnl
return {
  "MarcusSanchez/crease.nvim",
  event = "BufReadPost",
  opts = { keys = { caret = { X = false, i = false, l = false, r = false, v = false, x = false } } },
}
