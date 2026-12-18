-- [nfnl] fnl/plugins/otter.fnl
local function _1_(_, opts)
  require("otter").setup(opts)
  local function _2_()
    return pcall(require("otter").activate, { "typescript" }, true, true, nil)
  end
  return vim.api.nvim_create_autocmd("FileType", { pattern = "markdown", callback = _2_ })
end
return {
  {
    "jmbuhr/otter.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    ft = "markdown",
    opts = {},
    config = _1_,
  },
}
