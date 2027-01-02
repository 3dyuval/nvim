(fn swap-keys [buf desc-next desc-prev]
  (let [opts {:buffer buf :nowait true :silent true :noremap true}
        feed (fn [k] (fn [] (vim.api.nvim_feedkeys k :n false)))]
    (vim.keymap.set :n :a (feed :j) (vim.tbl_extend :force opts {:desc desc-next}))
    (vim.keymap.set :n :e (feed :k) (vim.tbl_extend :force opts {:desc desc-prev}))
    (vim.keymap.set :n :j "<Nop>" opts)
    (vim.keymap.set :n :k "<Nop>" opts)))

(vim.api.nvim_create_autocmd [:BufWinEnter :BufEnter]
  {:group (vim.api.nvim_create_augroup :DiffBanditHAEI {:clear true})
   :callback (fn [ev]
               (let [name (vim.api.nvim_buf_get_name ev.buf)]
                 (when name
                   (if (name:match "diffbandit%-changes%-")
                       (swap-keys ev.buf "Next file" "Previous file")
                       (name:match "diffbandit%-git%-log$")
                       (swap-keys ev.buf "Next commit" "Previous commit")
                       (name:match "diffbandit%-git%-reflog$")
                       (swap-keys ev.buf "Next entry" "Previous entry")))))})

{}
