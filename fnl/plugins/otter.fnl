[{1 "jmbuhr/otter.nvim"
  :dependencies ["nvim-treesitter/nvim-treesitter"]
  :ft "markdown"
  :opts {}
  :config (fn [_ opts]
            ((. (require :otter) :setup) opts)
            (vim.api.nvim_create_autocmd :FileType
              {:pattern "markdown"
               :callback (fn []
                           (pcall (. (require :otter) :activate)
                                  [:typescript] true true nil))}))}]
