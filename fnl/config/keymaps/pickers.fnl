(local lset vim.keymap.set)

(lset :n :<leader>ss
      (fn [] (Snacks.picker.pickers))
      {:desc "Pickers (all snacks pickers)"})

(lset :n :<leader><leader>
      (fn [] (Snacks.picker.resume))
      {:desc "Resume last picker"})

(lset :n :<leader>sr
      (fn []
        ((. (require :utils.picker-extensions) :open_explorer)
         {:layout {:preset :sidebar} :focus :list :auto_close false}))
      {:desc "Explorer (persistent, no auto-close)"})

(lset :n :<leader>/
      (fn [] (Snacks.picker.grep))
      {:desc "Grep (top level)"})

(lset :n :<leader>sg
      (fn [] (Snacks.picker.git_files))
      {:desc "Find git files"})

