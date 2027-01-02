-- [nfnl] fnl/plugins/which-key.fnl
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    spec = {},
    triggers = { { "<auto>", mode = "nxs" } },
    plugins = {
      presets = {
        g = false,
        motions = false,
        nav = false,
        operators = false,
        text_objects = false,
        windows = false,
        z = false,
      },
      registers = false,
      spelling = false,
    },
  },
}
