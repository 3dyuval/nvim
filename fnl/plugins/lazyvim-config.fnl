[{1 "folke/flash.nvim" :enabled false}
 ;; mini.ai binds il/in/al/an/i{letter}/a{letter} on every char, which makes
 ;; `i` in visual wait a full timeoutlen before resolving. Textobject prefixes
 ;; are t/s here; mini.ai is not needed.
 {1 "nvim-mini/mini.ai" :enabled false}
 ;; dashboard "S" restores the last session
 {1 "folke/persistence.nvim" :enabled true}
 {1 "LazyVim/LazyVim"}

 ;; colorschemes used by omarchy themes
 {1 "st-eez/osaka-jade.nvim" :lazy true}
 {1 "folke/tokyonight.nvim" :lazy true}
 {1 "catppuccin/nvim" :name :catppuccin :lazy true}
 {1 "sainnhe/gruvbox-material" :lazy true}
 {1 "motaz-shokry/gruvbox.nvim" :lazy true}
 {1 "rebelot/kanagawa.nvim" :lazy true}
 {1 "rose-pine/neovim" :name :rose-pine :lazy true}
 {1 "sainnhe/everforest" :lazy true}
 {1 "alexmozaidze/palenight.nvim" :lazy true}
 {1 "hylophile/flatwhite.nvim" :enabled false}
 {1 "loctvl842/monokai-pro.nvim" :lazy true}
 {1 "marko-cerovac/material.nvim" :enabled true}
 {1 "shaunsingh/nord.nvim" :name :nord :lazy true}
 {1 "AlexvZyl/nordic.nvim" :enabled false}
 {1 "ribru17/bamboo.nvim" :lazy true}
 {1 "kepano/flexoki-neovim" :name :flexoki :lazy true}
 {1 "tahayvr/matteblack.nvim" :lazy true}
 {1 "bjarneo/aether.nvim" :lazy true}
 {1 "bjarneo/hackerman.nvim" :lazy true}
 {1 "3dyuval/flatdeep.nvim" :lazy true}
 {1 "3dyuval/retro-fallout.nvim" :lazy true}
 {1 "briones-gabriel/darcula-solid.nvim" :lazy true}
 {1 "zenbones-theme/zenbones.nvim" :dependencies ["rktjmp/lush.nvim"] :lazy true}
 {1 "navarasu/onedark.nvim" :enabled false}
 {1 "EdenEast/nightfox.nvim" :enabled false}

 ;; opt out of LazyVim keymaps; ours are bound explicitly
 {1 "MagicDuck/grug-far.nvim"
  :keys []
  ;; After replace-all, roll the replacement into search and clear
  ;; replacement, so chained replaces don't need retyping (issue #604).
  :opts {:hooks {:on_after_replace_all
                 (fn [inst]
                   (let [{: inputs} (inst:get_status_info)]
                     (when (and inputs.replacement (not= inputs.replacement ""))
                       (set inputs.search inputs.replacement)
                       (set inputs.replacement "")
                       (inst:update_input_values inputs true))))}}
  :config (fn [_ opts]
            ((. (require :grug-far) :setup) opts)
            (pcall vim.keymap.del [:n :x] :<leader>sr))}
 {1 "folke/trouble.nvim" :keys [{1 :<leader>cs 2 false}]}
 {1 "lewis6991/gitsigns.nvim" :opts {:on_attach (fn [])}}]
