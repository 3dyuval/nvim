[{1 "niekdomi/conflict.nvim"
  :config (fn [] ((. (require :conflict) :setup)))}
 {1 "tpope/vim-fugitive"
  :lazy false}
 {1 "lewis6991/gitsigns.nvim"
  :event :BufReadPre}
 {1 "ruifm/gitlinker.nvim"
  :dependencies ["nvim-lua/plenary.nvim"]
  :opts {}
  :keys [{1 :<leader>gy :desc "Copy git link"}]}
 {1 "pabloariasal/webify.nvim"
  :cmd [:OpenFileInRepo :OpenLineInRepo :YankFileUrl :YankLineUrl]}]
