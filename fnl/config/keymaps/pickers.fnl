(local lset vim.keymap.set)

(lset :n :<leader><leader>
      (fn [] (vim.cmd "Yazi"))
      {:desc "Yazi at current file"})

(lset :n :<leader>sr
      (fn []
        ((. (require :workspace.picker-extensions) :open_explorer)
         {:layout {:preset :sidebar} :focus :list :auto_close false}))
      {:desc "Explorer (persistent, no auto-close)"})

(lset :n :<leader>/
      (fn [] (Snacks.picker.grep))
      {:desc "Grep (top level)"})

(lset :n :<leader>sg
      (fn [] (Snacks.picker.git_files))
      {:desc "Find git files"})

