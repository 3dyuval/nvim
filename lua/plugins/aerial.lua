-- [nfnl] fnl/plugins/aerial.fnl
return {
  "stevearc/aerial.nvim",
  event = "BufEnter",
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
  opts = {
    layout = {
      mirror_scroll = true,
      max_height = math.huge,
      min_width = 30,
      max_width = math.huge,
      win = {
        backdrop = 0,
        border = "single",
        winhighlight = "Normal:AerialNormal,FloatBorder:AerialBorder,NormalFloat:AerialNormal,CursorLine:AerialCursorLine",
      },
    },
    backend = { "lsp", "treesitter" },
    filter_kind = {
      _ = { "Class", "Constructor", "Enum", "Function", "Interface", "Module", "Method", "Struct" },
      fennel = false,
    },
    lazy = true,
    attach_mode = "global",
    skip_builtins = true,
    show_indent_guides = true,
    sort = { "lsp", "treesitter" },
    preselect = true,
    jump = { scroll = "middle", border = "single" },
    link_tree_to_folds = false,
    open_automatic = false,
  },
}
