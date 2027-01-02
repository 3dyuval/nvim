-- [nfnl] fnl/plugins/comment.fnl
return {
  { "folke/ts-comments.nvim", enabled = false },
  {
    "numToStr/Comment.nvim",
    event = "VeryLazy",
    opts = {
      toggler = { line = "gcc", block = "gbc" },
      opleader = { line = "gc", block = "gb" },
      extra = { above = "gcO", below = "gco", eol = "gcA" },
    },
  },
}
