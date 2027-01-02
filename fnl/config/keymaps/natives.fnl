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

;; Smart add-attribute: insert ` =""` after the attribute under the cursor (or
;; before `>` if on none), then drop into insert between the quotes. Falls back
;; to a plain line split if the cursor isn't inside an html/vue tag.
(fn add-attribute []
  (let [(ok node) (pcall vim.treesitter.get_node)]
    (var tag (and ok node))
    (while (and tag
                (not= (tag:type) :start_tag)
                (not= (tag:type) :self_closing_tag))
      (set tag (tag:parent)))
    (if (not tag)
        (vim.api.nvim_feedkeys
          (vim.api.nvim_replace_termcodes "i<CR>" true false true) "n" false)
        (let []
          (var attr node)
          (while (and attr
                      (not= (attr:type) :attribute)
                      (not= (attr:type) :directive_attribute))
            (set attr (attr:parent)))
          (let [[_ _ ter tec] [(tag:range)]
                ;; insert after the current attribute, else just before `>`
                [row col] (if attr
                              (let [[_ _ aer aec] [(attr:range)]] [aer aec])
                              [ter (- tec 1)])]
            (vim.api.nvim_buf_set_text 0 row col row col [" "])
            (vim.api.nvim_win_set_cursor 0 [(+ row 1) (+ col 1)])
            (vim.cmd "startinsert"))))))

(lset :n :<C-j> add-attribute
      {:desc "Add attribute to tag (smart)"})

(lset :n "'" :gv {:desc "Repeat last visual selection"})
(lset [:n :i :v] :<F1> :<nop> {:desc "Disabled"})
