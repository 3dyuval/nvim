;; dir.lua (builtin, 0.13+) is the read-only directory viewer: `-` and
;; `:edit <dir>` work out of the box. These keep the keybindings oil.nvim
;; used to provide before it was dropped.
(vim.keymap.set :n :<leader>o-
                (fn [] (vim.cmd.edit (vim.fn.fnameescape (vim.fn.expand "%:p:h"))))
                {:desc "Dir listing (parent dir)"})
(vim.keymap.set :n :<leader>oo
                (fn [] (vim.cmd.edit (vim.fn.fnameescape (vim.fn.getcwd))))
                {:desc "Dir listing (cwd)"})

{}
