(local lset vim.keymap.set)
(local files (require :utils.files))

(lset :n :<C-w>
      (fn []
        (let [win (vim.api.nvim_get_current_win)]
          (if (not= (. (vim.api.nvim_win_get_config win) :relative) "")
              (vim.api.nvim_win_close win false)
              (vim.fn.feedkeys
                (vim.api.nvim_replace_termcodes :<C-w> true false true) :n))))
      {:desc "Close float / window prefix"})

(lset :n :<C-s> files.save_and_stage_file {:desc "Save and stage file"})

(lset :n :<C-S-PageDown> "<Cmd>bnext<CR>" {:desc "Next buffer"})
(lset :n :<C-S-PageUp> "<Cmd>bprevious<CR>" {:desc "Previous buffer"})

(fn listed-buffer? [buf]
  (and (vim.api.nvim_buf_is_loaded buf) (. vim.bo buf :buflisted)))

(vim.api.nvim_create_autocmd :User
  {:pattern :BufferClose
   :group (vim.api.nvim_create_augroup :dashboard_on_last_close {:clear true})
   :callback (fn []
               (when (= 0 (length (vim.tbl_filter listed-buffer?
                                                  (vim.api.nvim_list_bufs))))
                 (vim.schedule (fn [] ((. (require :snacks) :dashboard))))))})
