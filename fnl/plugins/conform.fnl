;; For ~/gc/*web* projects the prettier config lives one level ABOVE the
;; tsconfig.json (tsconfig is in client/, config at root), so anchor cwd there.
(fn prettier-cwd [self ctx]
  (let [tsdir (and (ctx.filename:find "/gc/[^/]*web[^/]*/")
                   (vim.fs.root ctx.filename :tsconfig.json))]
    (if tsdir
        (vim.fs.dirname tsdir)
        (((. (require :conform.util) :root_file)
          [:.prettierrc :.prettierrc.json :.prettierrc.cjs :prettier.config.js
           :package.json :.git])
         self ctx))))

{1 "stevearc/conform.nvim"
 :dependencies ["mason-org/mason.nvim"]
 :opts {:default_format_opts {:timeout_ms 3000
                              :async false
                              :quiet false
                              :lsp_format :fallback}
        ;; json is omitted on purpose: lsp_format routes it through jsonls
        :formatters_by_ft {:lua [:luafmt]
                           :fennel [:fnlfmt]
                           :dts [:zmk_keymap_formatter]
                           :dtsi [:zmk_keymap_formatter]
                           :elixir [:mix]
                           :typescript [:prettier]
                           :javascript [:prettier]
                           :typescriptreact [:prettier]
                           :javascriptreact [:prettier]
                           :html [:prettier]
                           :vue [:prettier]
                           :css [:prettier]
                           :scss [:prettier]}
        :formatters {:prettier {:cwd prettier-cwd :require_cwd false}
                     ;; Not on PATH, hence the absolute path. Off inside this
                     ;; config, where its reflow is too aggressive.
                     :fnlfmt {:command (vim.fn.expand "~/.luarocks/bin/fnlfmt")
                              :condition (fn [_ ctx]
                                           (not (vim.startswith ctx.filename
                                                                (vim.fn.stdpath :config))))}
                     :luafmt {:command :luafmt
                              :args [:--indent-count :2 :--stdin]
                              :stdin true}
                     :zmk_keymap_formatter {:command (.. (vim.fn.stdpath :config)
                                                         "/scripts/format-zmk.py")
                                            :stdin true
                                            :args []}}}}
