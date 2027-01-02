-- [nfnl] fnl/plugins/lazyvim-config.fnl
local function _1_(inst)
  local _let_2_ = inst:get_status_info()
  local inputs = _let_2_.inputs
  if inputs.replacement and (inputs.replacement ~= "") then
    inputs.search = inputs.replacement
    inputs.replacement = ""
    return inst:update_input_values(inputs, true)
  else
    return nil
  end
end
local function _4_(_, opts)
  require("grug-far").setup(opts)
  return pcall(vim.keymap.del, { "n", "x" }, "<leader>sr")
end
local function _5_() end
return {
  { "folke/flash.nvim", enabled = false },
  { "nvim-mini/mini.ai", enabled = false },
  { "folke/persistence.nvim", enabled = true },
  { "LazyVim/LazyVim" },
  { "st-eez/osaka-jade.nvim", lazy = true },
  { "folke/tokyonight.nvim", lazy = true },
  { "catppuccin/nvim", name = "catppuccin", lazy = true },
  { "sainnhe/gruvbox-material", lazy = true },
  { "motaz-shokry/gruvbox.nvim", lazy = true },
  { "rebelot/kanagawa.nvim", lazy = true },
  { "rose-pine/neovim", name = "rose-pine", lazy = true },
  { "sainnhe/everforest", lazy = true },
  { "alexmozaidze/palenight.nvim", lazy = true },
  { "hylophile/flatwhite.nvim", enabled = false },
  { "loctvl842/monokai-pro.nvim", lazy = true },
  { "marko-cerovac/material.nvim", enabled = true },
  { "shaunsingh/nord.nvim", name = "nord", lazy = true },
  { "AlexvZyl/nordic.nvim", enabled = false },
  { "ribru17/bamboo.nvim", lazy = true },
  { "kepano/flexoki-neovim", name = "flexoki", lazy = true },
  { "tahayvr/matteblack.nvim", lazy = true },
  { "bjarneo/aether.nvim", lazy = true },
  { "bjarneo/hackerman.nvim", lazy = true },
  { "3dyuval/flatdeep.nvim", lazy = true },
  { "3dyuval/retro-fallout.nvim", lazy = true },
  { "briones-gabriel/darcula-solid.nvim", lazy = true },
  { "zenbones-theme/zenbones.nvim", dependencies = { "rktjmp/lush.nvim" }, lazy = true },
  { "navarasu/onedark.nvim", enabled = false },
  { "EdenEast/nightfox.nvim", enabled = false },
  { "MagicDuck/grug-far.nvim", keys = {}, opts = { hooks = { on_after_replace_all = _1_ } }, config = _4_ },
  { "folke/trouble.nvim", keys = { { "<leader>cs", false } } },
  { "lewis6991/gitsigns.nvim", opts = { on_attach = _5_ } },
}
