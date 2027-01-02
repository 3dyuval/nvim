-- [nfnl] fnl/plugins/git.fnl
local function _1_()
  return require("conflict").setup()
end
return {
  { "niekdomi/conflict.nvim", config = _1_ },
  { "tpope/vim-fugitive", lazy = false },
  { "lewis6991/gitsigns.nvim", event = "BufReadPre" },
  {
    "ruifm/gitlinker.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = { { "<leader>gy", desc = "Copy git link" } },
  },
  { "pabloariasal/webify.nvim", cmd = { "OpenFileInRepo", "OpenLineInRepo", "YankFileUrl", "YankLineUrl" } },
}
