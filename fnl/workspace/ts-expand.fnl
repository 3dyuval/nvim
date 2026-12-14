(local M {})
(local ns (vim.api.nvim_create_namespace :workspace.ts-expand))
(local state {:bufnr nil :mark nil :level 0 :text nil :max false :win nil})
(local max-levels 10)

(fn M.client [bufnr]
  (. (vim.lsp.get_clients {: bufnr :name :vtsls}) 1))

(fn M.quickinfo [client bufnr row offset level cb]
  (client:request :workspace/executeCommand
                  {:command :typescript.tsserverRequest
                   :arguments [:quickinfo
                               {:file (vim.api.nvim_buf_get_name bufnr)
                                :line row
                                : offset
                                :verbosityLevel level}]}
                  (fn [err res]
                    (cb (and (not err) res res.body)))
                  bufnr))

(fn M.offset [line col]
  (+ (vim.str_utfindex line :utf-16 (math.min col (length line))) 1))

(fn clear-mark []
  (when (and state.bufnr state.mark
             (vim.api.nvim_buf_is_valid state.bufnr))
    (pcall vim.api.nvim_buf_del_extmark state.bufnr ns state.mark))
  (set state.bufnr nil)
  (set state.mark nil)
  (set state.text nil)
  (set state.max false)
  (set state.level 0))

(fn mark-at? [bufnr row col]
  (when (and state.bufnr state.mark
             (= bufnr state.bufnr)
             (vim.api.nvim_buf_is_valid bufnr))
    (let [got (vim.api.nvim_buf_get_extmark_by_id bufnr ns state.mark
                                                  {:details true})
          start-row (. got 1)
          start-col (. got 2)
          details (. got 3)
          end-row (and details details.end_row)
          end-col (and details details.end_col)]
      (and start-row end-row
           (= row start-row) (= row end-row)
           (>= col start-col) (< col end-col)))))

(fn set-mark [bufnr row col-start col-end]
  (when (and state.bufnr state.mark (not= state.bufnr bufnr))
    (clear-mark))
  (let [opts {:end_row row :end_col col-end :hl_group :Visual}
        id (if state.mark
               (do (tset opts :id state.mark)
                   (vim.api.nvim_buf_set_extmark bufnr ns row col-start opts))
               (vim.api.nvim_buf_set_extmark bufnr ns row col-start opts))]
    (set state.bufnr bufnr)
    (set state.mark id)))

(fn word-range [bufnr row col]
  (let [line (or (. (vim.api.nvim_buf_get_lines bufnr row (+ row 1) false) 1) "")
        len (length line)
        is-word (fn [c] (and c (c:match "[%w_$]")))]
    (if (not (is-word (line:sub (+ col 1) (+ col 1))))
        nil
        (let [s (do (var i col)
                    (while (and (> i 0) (is-word (line:sub i i)))
                      (set i (- i 1)))
                    (if (is-word (line:sub (+ i 1) (+ i 1))) i (+ i 1)))
              e (do (var j (+ col 1))
                    (while (and (<= j len) (is-word (line:sub j j)))
                      (set j (+ j 1)))
                    (- j 1))]
          [s e line]))))

(fn close-floats []
  (when (and state.win (vim.api.nvim_win_is_valid state.win))
    (pcall vim.api.nvim_win_close state.win true))
  (set state.win nil)
  (pcall (fn [] ((. (require :hover.actions) :close) 0))))

(fn show [lines level]
  (close-floats)
  (let [(_ win) (vim.lsp.util.open_floating_preview lines :markdown
                                                    {:border :rounded
                                                     :focus false
                                                     :title (.. " TS type, level " level " ")})]
    (set state.win win)))

(fn fetch [client bufnr row offset level]
  (M.quickinfo client bufnr row offset level
               (fn [body]
                 (if (not (and body body.displayString))
                     (vim.notify "Nothing to expand" vim.log.levels.INFO)
                     (if (and (= body.displayString state.text)
                              body.canIncreaseVerbosityLevel
                              (< level max-levels))
                         (fetch client bufnr row offset (+ level 1))
                         (do
                           (set state.level level)
                           (set state.text body.displayString)
                           (set state.max (not body.canIncreaseVerbosityLevel))
                           (show (vim.split (.. "```typescript\n" body.displayString "\n```")
                                            "\n")
                                 level)))))))

(fn M.step []
  (let [bufnr (vim.api.nvim_get_current_buf)
        client (M.client bufnr)]
    (if (not client)
        (vim.notify "No tsserver client on this buffer" vim.log.levels.WARN)
        (let [[row1 col] (vim.api.nvim_win_get_cursor 0)
              row (- row1 1)
              range (word-range bufnr row col)]
          (if (not range)
              (do (clear-mark)
                  (vim.notify "No symbol under cursor" vim.log.levels.INFO))
              (let [[col-start col-end _line] range
                    offset (+ col-start 1)
                    on-mark (mark-at? bufnr row col)
                    float-alive (and state.win (vim.api.nvim_win_is_valid state.win))
                    advancing (and on-mark float-alive (not state.max))
                    level (if (not on-mark) 1
                              (and (not float-alive) (not= state.level 0)) state.level
                              state.max 1
                              (+ state.level 1))]
                (when (not on-mark) (clear-mark))
                (when (not advancing) (set state.text nil))
                (set-mark bufnr row col-start col-end)
                (fetch client bufnr row1 offset level)))))))

M
