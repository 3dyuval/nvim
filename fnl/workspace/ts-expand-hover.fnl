(local ts (require :workspace.ts-expand))

(fn execute [params done]
  (let [bufnr params.bufnr
        client (ts.client bufnr)]
    (if (not client)
        (done)
        (let [[row col] params.pos
              line (or (. (vim.api.nvim_buf_get_lines bufnr (- row 1) row false) 1) "")
              offset (ts.offset line col)]
          (ts.quickinfo client bufnr row offset 0
                        (fn [base]
                          (if (and base base.canIncreaseVerbosityLevel)
                              (ts.quickinfo client bufnr row offset 1
                                            (fn [full]
                                              (if (and full full.displayString
                                                       (not= full.displayString base.displayString))
                                                  (done {:lines (vim.split (.. "```typescript\n"
                                                                               full.displayString
                                                                               "\n```")
                                                                           "\n")
                                                         :filetype :markdown})
                                                  (done))))
                              (done))))))))

{:name "TS expanded"
 :priority 1100
 :enabled (fn [bufnr] (not= nil (ts.client bufnr)))
 : execute}
