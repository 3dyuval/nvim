[{1 "L3MON4D3/LuaSnip"
  :enabled true
  :version "v2.*"
  :build "make install_jsregexp"
  :config (fn []
            (let [loader (require :luasnip.loaders.from_vscode)]
              (loader.lazy_load {:paths [(.. (vim.fn.stdpath :config) :/snippets)]})
              (loader.lazy_load {:paths [(.. (vim.fn.stdpath :data) :/lazy/friendly-snippets)]})))}]
