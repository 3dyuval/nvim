(local lset vim.keymap.set)

;; LazyVim maps <C-l> to window-right, clobbering Neovim 0.13's native <C-l>
;; (redraw / clear search / clear multicursors). It loads keymaps on VeryLazy,
;; so vim.schedule defers this past that callback to win the race. Closed
;; wontfix upstream: https://github.com/LazyVim/LazyVim/issues/7265
;; TODO: disable all LazyVim keymaps (defaults.keymaps = false, issue #238) and
;; drop this workaround.
(vim.schedule
  (fn []
    (lset :n :<C-l>
          (fn []
            (vim.cmd "nohlsearch")
            (vim.cmd "diffupdate")
            (vim.api.nvim_buf_clear_namespace 0
              (vim.api.nvim_create_namespace :nvim.multicursor) 0 -1)
            (vim.cmd "mode"))
          {:desc "Redraw / clear search / clear multicursors"})))

;; g-prefix restores native commands the Graphite/HAEI layer displaced.
;; X = delete operator, K = till-backward — so the natives move to g*.
(lset [:n :x] :gX :X {:desc "Delete before cursor"})
(lset [:n :x] :gK :K {:desc "Lookup keyword"})
(lset [:n :x] :gh :K {:desc "Lookup keyword"})

;; Deletes never touch the yank. Bare d/D/c/C/x route to the black hole so a
;; yank survives any delete; use y to grab text, d purely to remove.
(lset [:n :x] :d "\"_d" {:desc "Delete (black hole)"})
(lset :n :dd "\"_dd" {:desc "Delete line (black hole)"})
(lset [:n :x] :D "\"_D" {:desc "Delete to EOL (black hole)"})
(lset [:n :x] :c "\"_c" {:desc "Change (black hole)"})
(lset :n :cc "\"_cc" {:desc "Change line (black hole)"})
(lset [:n :x] :C "\"_C" {:desc "Change to EOL (black hole)"})

;; x is the real cut operator (into the unnamed register), so a delete goes to
;; the void but a cut is still available. As an operator it takes any motion or
;; text object: xrw cut inner word, xt( cut around parens, xx cut line, etc.
(lset [:n :x] :x :d {:desc "Cut (into register)"})
(lset :n :xx :dd {:desc "Cut line (into register)"})
(lset [:n :x] :X :D {:desc "Cut to EOL (into register)"})

;; Paste over a visual selection without the selection clobbering the register.
(lset :x :p "\"_dP" {:desc "Paste over selection (keep yank)"})
(lset :x :P "\"_dp" {:desc "Paste over selection (keep yank)"})

;; Insert newline at cursor without staying in insert mode.
(lset :n :<C-j>
      (fn []
        (vim.api.nvim_buf_set_text 0
          (- (vim.fn.line ".") 1) (vim.fn.col ".")
          (- (vim.fn.line ".") 1) (vim.fn.col ".")
          ["" ""])
        (vim.fn.cursor (+ (vim.fn.line ".") 1) 1))
      {:desc "Split line here"})
