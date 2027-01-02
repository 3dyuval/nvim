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
  { "folke/persistence.nvim", enabled = true },
  { "LazyVim/LazyVim" },
  { "st-eez/osaka-jade.nvim", enabled = true },
  { "folke/tokyonight.nvim", enabled = true },
  { "catppuccin/nvim", name = "catppuccin", enabled = true },
  { "sainnhe/gruvbox-material", enabled = true },
  { "motaz-shokry/gruvbox.nvim", enabled = true },
  { "rebelot/kanagawa.nvim", enabled = true },
  { "rose-pine/neovim", name = "rose-pine", enabled = true },
  { "sainnhe/everforest", enabled = true },
  { "alexmozaidze/palenight.nvim", enabled = true },
  { "hylophile/flatwhite.nvim", enabled = false },
  { "loctvl842/monokai-pro.nvim", enabled = true },
  { "marko-cerovac/material.nvim", enabled = true },
  { "shaunsingh/nord.nvim", name = "nord", enabled = true },
  { "AlexvZyl/nordic.nvim", enabled = false },
  { "ribru17/bamboo.nvim", enabled = true },
  { "kepano/flexoki-neovim", name = "flexoki", enabled = true },
  { "tahayvr/matteblack.nvim", enabled = true },
  { "bjarneo/aether.nvim", enabled = true },
  { "bjarneo/hackerman.nvim", enabled = true },
  { "3dyuval/flatdeep.nvim", enabled = true },
  { "3dyuval/retro-fallout.nvim" },
  { "briones-gabriel/darcula-solid.nvim", enabled = true },
  { "zenbones-theme/zenbones.nvim", dependencies = { "rktjmp/lush.nvim" }, enabled = true },
  { "navarasu/onedark.nvim", enabled = false },
  { "EdenEast/nightfox.nvim", enabled = false },
  { "MagicDuck/grug-far.nvim", keys = {}, opts = { hooks = { on_after_replace_all = _1_ } }, config = _4_ },
  { "folke/trouble.nvim", keys = {} },
  { "lewis6991/gitsigns.nvim", opts = { on_attach = _5_ } },
}
