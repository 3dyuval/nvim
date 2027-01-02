{1 "Olical/nfnl"
 :ft :fennel
 :config (fn []
           ;; Run stylua on the emitted lua twin after each fnl save, so the
           ;; compile->format cycle converges instead of churning on every
           ;; save (stylua collapses short tables nfnl emits multi-line).
           (vim.api.nvim_create_autocmd :BufWritePost
             {:pattern "*.fnl"
              :callback (fn [ev]
                          (let [src ev.file
                                dst (-> src
                                        (: :gsub "/fnl/" "/lua/")
                                        (: :gsub "%.fnl$" ".lua"))]
                            (when (= (vim.fn.filereadable dst) 1)
                              (vim.fn.jobstart [:stylua dst]
                                               {:cwd (vim.fn.getcwd)}))))}))}
