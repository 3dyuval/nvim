(fn paste-trimmed []
  (.. "<C-r>=trim(getreg('" (vim.fn.getcharstr) "'))<CR>"))

(vim.defer_fn
  (fn []
    (vim.keymap.set :c :<C-S-V> paste-trimmed
                    {:expr true :desc "Paste trimmed from register"}))
  1000)
