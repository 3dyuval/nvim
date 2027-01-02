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
  { "nvim-mini/mini.pairs", enabled = false },
}
