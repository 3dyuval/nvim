{1 "Olical/nfnl"
 :ft :fennel
 :config (fn []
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
