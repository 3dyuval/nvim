[{1 "folke/flash.nvim" :enabled false}
 ;; dashboard "S" restores the last session
 {1 "folke/persistence.nvim" :enabled true}
 {1 "LazyVim/LazyVim"}

 ;; colorschemes used by omarchy themes
 {1 "st-eez/osaka-jade.nvim" :enabled true}
 {1 "folke/tokyonight.nvim" :enabled true}
 {1 "catppuccin/nvim" :name :catppuccin :enabled true}
 {1 "sainnhe/gruvbox-material" :enabled true}
 {1 "motaz-shokry/gruvbox.nvim" :enabled true}
 {1 "rebelot/kanagawa.nvim" :enabled true}
 {1 "rose-pine/neovim" :name :rose-pine :enabled true}
 {1 "sainnhe/everforest" :enabled true}
 {1 "alexmozaidze/palenight.nvim" :enabled true}
 {1 "hylophile/flatwhite.nvim" :enabled false}
 {1 "loctvl842/monokai-pro.nvim" :enabled true}
 {1 "marko-cerovac/material.nvim" :enabled true}
 {1 "shaunsingh/nord.nvim" :name :nord :enabled true}
 {1 "AlexvZyl/nordic.nvim" :enabled false}
 {1 "ribru17/bamboo.nvim" :enabled true}
 {1 "kepano/flexoki-neovim" :name :flexoki :enabled true}
 {1 "tahayvr/matteblack.nvim" :enabled true}
 {1 "bjarneo/aether.nvim" :enabled true}
 {1 "bjarneo/hackerman.nvim" :enabled true}
 {1 "3dyuval/flatdeep.nvim" :enabled true}
 {1 "3dyuval/retro-fallout.nvim"}
 {1 "briones-gabriel/darcula-solid.nvim" :enabled true}
 {1 "zenbones-theme/zenbones.nvim" :dependencies ["rktjmp/lush.nvim"] :enabled true}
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
 {1 "folke/trouble.nvim" :keys []}
 {1 "lewis6991/gitsigns.nvim" :opts {:on_attach (fn [])}}]
