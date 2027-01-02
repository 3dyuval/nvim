(local map vim.keymap.set)
(local editor (require :utils.editor))

(map :n :<leader>rk editor.reload_keymaps {:desc "Reload keymaps"})

