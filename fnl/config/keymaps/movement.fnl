(local map vim.keymap.set)

;; SPEC.md Layer 1 — direction primitives (HAEI).
(map [:n :o :x] :h :h {:desc "Left"})
(map [:n :o :x] :a :j {:desc "Down"})
(map [:n :o :x] :e :k {:desc "Up"})
(map [:n :o :x] :i :l {:desc "Right"})

(map [:n :v] :<PageDown> "<C-d>zz" {:desc "Scroll down"})
(map [:n :v] :<PageUp> "<C-u>zz" {:desc "Scroll up"})
(map [:n :o :x] :<M-o> :E {:desc "End of WORD forward"})
;; o/O stay native (open line below/above); use <C-o>/<C-i> for jumplist.
(map :n :gs (. (require :utils.code) :jump_to_matching_tag)
      {:desc "Jump to matching tag"})
(map :n "]s" "]s" {:desc "Next misspelled word"})
(map :n "[s" "[s" {:desc "Prev misspelled word"})
(map :n "]t" (fn [] ((. (require :todo-comments) :jump_next)))
      {:desc "Next Todo Comment"})
(map :n "[t" (fn [] ((. (require :todo-comments) :jump_prev)))
      {:desc "Previous Todo Comment"})

(fn trouble-or-quickfix [dir quickfix]
  (fn []
    (let [trouble (require :trouble)]
      (if (trouble.is_open)
          ((. trouble dir) {:skip_groups true :jump true})
          (let [(ok err) (pcall quickfix)]
            (when (not ok) (vim.notify err vim.log.levels.ERROR)))))))
(map :n "]q" (trouble-or-quickfix :next vim.cmd.cnext)
      {:desc "Next Trouble/Quickfix Item"})
(map :n "[q" (trouble-or-quickfix :prev vim.cmd.cprev)
      {:desc "Previous Trouble/Quickfix Item"})

;; TODO: re-bind treewalker to ( and ) (prev / next sibling), freeing HAEI
;; capitals for native insert/append and screen-top. Will need to move the
;; current ( / ) paragraph nav to another key.
;; Treewalker bindings disabled pending rewrite — reclaims H/I/E/A and
;; <M-h>/<M-i> so native I (insert line start), A (append end of line),
;; E (end of WORD forward) and H (top of screen) work again.

;; HAEI capitals enter insert mode in the four positions:
;;   H = start of line (native I)   I = end of line (native A)
;;   A = before cursor (native i)   E = after cursor  (native a)
(map :n :H :I {:desc "Insert at start of line"})
(map :n :I :A {:desc "Insert at end of line (append)"})
(map :n :A :i {:desc "Insert before cursor"})
(map :n :E :a {:desc "Insert after cursor (append)"})
;; (fn treewalk-skip-folded [dir] ...)
;; (map :n :H (treewalk-skip-folded :left) ...)
;; (map :n :I (treewalk-skip-folded :right) ...)
;; (fn goto-enclosing-node-start [] ...)
;; (map :n :<M-h> ...)
;; (map :n :<M-i> ...)
;; (map :n :E ...)
;; (map :n :A "<cmd>Treewalker Down<cr>" ...)

;; SPEC.md Layer 2 G3 — folds = z-prefix + horizontal HAEI.
(map :n :zh :zc {:desc "Close fold (one)" :noremap true})
(map :n :zi :zo {:desc "Open fold (one)" :noremap true})
(map :n :zH :zM {:desc "Close all folds" :noremap true})
(map :n :zI :zR {:desc "Open all folds" :noremap true})

(map [ :n :o :x ] "k" :t {:desc "Till before"} )
(map [ :n :o :x ] "K" :T {:desc "Till before backward"} )

;; SPEC.md Layer 2 G1 — word motions are native w/b, pinned here so the
;; retired keymaps.lua no longer owns them. B = prev WORD.
(map [ :n :o :x ] :w :w {:desc "Word forward" :noremap true})
(map [ :n :o :x ] :b :b {:desc "Word back" :noremap true})
(map [ :n :o :x ] :B :B {:desc "WORD back" :noremap true})

;; comment nav on braces; the freed ( ) take the braces' old paragraph moves
;; (normal only, so d( / d) sentence deletes stay native).
(map [ :n :o :x ] "{" "[m" {:desc "Prev comment start" :noremap true})
(map [ :n :o :x ] "}" "]m" {:desc "Next comment start" :noremap true})
(map :n "(" "{" {:desc "Prev paragraph" :noremap true})
(map :n ")" "}" {:desc "Next paragraph" :noremap true})
;; diagnostics on brackets (o/x too: d]] deletes up to the next diagnostic).
(map [ :n :o :x ] "[[" "[d" {:desc "Prev diagnostic" :noremap true})
(map [ :n :o :x ] "]]" "]d" {:desc "Next diagnostic" :noremap true})

;; buffer paging, wraps at ends.
(map :n :<C-k> "<cmd>bprevious<cr>" {:desc "Previous buffer"})
(map :n :<C-y> "<cmd>bnext<cr>" {:desc "Next buffer"})

;; change nav (hunk in file), global.
;; if vim.wo.diff (diffview/conflicts), then native ]c/[c; else gitsigns nav_hunk.
;; on <C-Up/Down>, not g-prefix. overrides LazyVim resize — load after it.
(local gs (require :gitsigns))
(map :n :<C-Down>
      (fn []
        (if vim.wo.diff
            (vim.cmd.normal {1 "]c" :bang true})
            (gs.nav_hunk "next" {:target "all"})))
      {:desc "Next git hunk"})
(map :n :<C-Up>
      (fn []
        (if vim.wo.diff
            (vim.cmd.normal {1 "[c" :bang true})
            (gs.nav_hunk "prev" {:target "all"})))
      {:desc "Prev git hunk"})

;; MCP virtual-text nav.
;; targets nvim-mcp 'mcp_virtual_text' extmark ns.
;; not ]d/[d diagnostics.
(map :n "]i" (fn [] ((. (require :workspace.mcp-virtual-text) :next)))
      {:desc "Next MCP virtual text"})
(map :n "[i" (fn [] ((. (require :workspace.mcp-virtual-text) :prev)))
      {:desc "Prev MCP virtual text"})
;; <leader>ii (cross-buffer quickfix list) lives in the inspect group
;; (config/keymaps/inspect.fnl) with the other <leader>i* inspect keys.

;; quickfix list next/prev (alternative to ]q/[q), error-safe at the ends.
(map :n "]l"
      (fn []
        (let [(ok err) (pcall vim.cmd.cnext)]
          (when (not ok) (vim.notify err vim.log.levels.ERROR))))
      {:desc "Next quickfix item"})
(map :n "[l"
      (fn []
        (let [(ok err) (pcall vim.cmd.cprev)]
          (when (not ok) (vim.notify err vim.log.levels.ERROR))))
      {:desc "Prev quickfix item"})

;; scroll one line (HAEI vertical: a=down, e=up).
;; explicit, else <C-S-A/E> fall through to native scroll on unmapped key.
(map :n :<C-S-A> "<C-e>" {:desc "Scroll line down"})
(map :n :<C-S-E> "<C-y>" {:desc "Scroll line up"})


