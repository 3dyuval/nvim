(local lset vim.keymap.set)

(lset [:n :x] :<leader>rs
      (fn [] ((. (require :workspace.kitty-send) :send)))
      {:desc "Kitty: send line/selection"})

(lset :n :<leader>rr
      (fn [] ((. (require :workspace.kitty-send) :open) :hsplit))
      {:desc "Kitty: open runner (bottom)"})

(lset :n :<leader>rR
      (fn [] ((. (require :workspace.kitty-send) :open) :vsplit))
      {:desc "Kitty: open runner (right)"})

(lset :n :<leader>rp
      (fn [] ((. (require :workspace.pkg-scripts) :pick)))
      {:desc "Run package.json script -> quickfix"})

(lset :n :<leader><leader>
      (fn [] (Snacks.picker.recent))
      {:desc "Recent files"})

(lset :n :<leader>ss
      (fn [] (Snacks.picker.pickers))
      {:desc "Pickers (all snacks pickers)"})

(lset :n :<leader>sr
      (fn [] (Snacks.picker.resume))
      {:desc "Resume last picker"})

(lset :n :<leader>fg
      (fn [] (Snacks.picker.git_files))
      {:desc "Find git files"})

