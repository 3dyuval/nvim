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

(lset :t :<C-w>
      (fn []
        (local win (vim.api.nvim_get_current_win))
        (vim.api.nvim_feedkeys
          (vim.api.nvim_replace_termcodes "<C-\\><C-n>" true false true) :n false)
        (vim.schedule (fn [] (pcall vim.api.nvim_win_close win false))))
      {:desc "Close terminal window"})
;; literals = kitty CSI-u for ctrl+shift+e/a (see ~/.config/kitty passthrough)
;;
(lset :t "\x1b[101;6u" "<C-\\><C-n><C-u>" {:desc "Scroll up in terminal"})
(lset :t "\x1b[97;6u"  "<C-\\><C-n><C-d>" {:desc "Scroll down in terminal"})

(each [key dir (pairs {:<C-h> :move_cursor_left
                       :<C-a> :move_cursor_down
                       :<C-e> :move_cursor_up
                       :<C-i> :move_cursor_right})]
  (lset :t key
        (fn []
          (vim.api.nvim_feedkeys
            (vim.api.nvim_replace_termcodes "<C-\\><C-n>" true false true) :n false)
          (vim.schedule (fn [] ((. (require :smart-splits) dir)))))
        {:desc (.. "Window " (string.gsub dir "move_cursor_" ""))}))

