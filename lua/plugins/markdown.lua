-- [nfnl] fnl/plugins/markdown.fnl
local text_ft = { "markdown", "text", "feature", "gitcommit" }
local render_ft = vim.list_extend(vim.list_slice(text_ft), { "typescript", "typescriptreact", "vue" })
local function _1_(_, opts)
  opts.linters_by_ft = (opts.linters_by_ft or {})
  opts.linters_by_ft["markdown"] = {}
  opts.linters_by_ft["markdown.mdx"] = {}
  return opts
end
local function _2_(_, opts)
  return require("render-markdown").setup(opts)
end
return {
  {
    "iamcco/markdown-preview.nvim",
    keys = { { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Markdown preview" } },
  },
  { "folke/todo-comments.nvim", cmd = { "TodoTrouble" }, event = "LazyFile", opts = {} },
  { "mfussenegger/nvim-lint", opts = _1_ },
  {
    "tadmccorkle/markdown.nvim",
    enabled = true,
    ft = text_ft,
    opts = { mappings = { inline_surround_delete = "gsd", inline_surround_change = "gsc" } },
    keys = {
      { "<leader>pf", "<cmd>MDTaskToggle<cr>", ft = text_ft, desc = "Toggle task checkbox" },
      { "<leader>pl", "<cmd>MDListItemBelow<cr>", ft = text_ft, desc = "Add list item below" },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = render_ft,
    opts = {
      enabled = true,
      file_types = render_ft,
      code = { width = "block", right_pad = 1, sign = false },
      heading = {
        icons = {
          "\243\176\178\161 ",
          "\243\176\178\163 ",
          "\243\176\178\165 ",
          "\243\176\178\167 ",
          "\243\176\178\169 ",
          "\243\176\178\171 ",
        },
        sign = false,
      },
      overrides = {
        filetype = {
          typescript = { enabled = false },
          typescriptreact = { enabled = false },
          vue = { enabled = false },
        },
      },
    },
    keys = {},
    config = _2_,
  },
}
