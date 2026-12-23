{1 "Isrothy/neominimap.nvim"
 :version "v3.*.*"
 :lazy false
 :init (fn []
         (set vim.opt.wrap false)
         (set vim.opt.sidescrolloff 36)
         ;; No sign column in minimap windows — its auto-gutter was the empty
         ;; left strip in files with signs (e.g. Vue). Dropping sign-mode git
         ;; annotations in exchange.
         (set vim.g.neominimap {:auto_enable false
                                :layout "float"
                                :git {:enabled false}
                                :winopt (fn [opt _winid]
                                          (set opt.signcolumn "no"))
                                :float {:minimap_width 10
                                        :max_minimap_height 12
                                        :window_border "rounded"
                                        :margin {:right 1 :top 1}}}))}
