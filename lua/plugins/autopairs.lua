-- [nfnl] fnl/plugins/autopairs.fnl
return {
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      check_ts = true,
      ts_config = { lua = { "string" }, javascript = { "template_string" }, typescript = { "template_string" } },
    },
  },
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    ft = { "html", "css", "javascript", "typescript", "javascriptreact", "typescriptreact", "vue", "svelte" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = { opts = { enable_close = true, enable_rename = true, enable_close_on_slash = false } },
  },
  {
    "3dyuval/tabout.nvim",
    priority = 1000,
    opts = {
      tabkey = "<Tab>",
      backwards_tabkey = "<S-Tab>",
      act_as_tab = true,
      default_tab = "<C-t>",
      default_shift_tab = "<C-d>",
      enable_backwards = true,
      ignore_beginning = true,
      exclude = {},
      act_as_shift_tab = false,
      completion = false,
    },
    lazy = false,
  },
  { "nvim-mini/mini.pairs", enabled = false },
}
