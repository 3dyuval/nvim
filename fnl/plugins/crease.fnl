;; crease.nvim - LSP/treesitter/indent folding with syntax-colored fold lines.
;; Replaces nvim-ufo. Fold COMMANDS stay native (zR/zr/zM/zm, zH/zI and the
;; treewalker fold-walk <M-h>/<M-i>) since crease drives Vim's own fold levels.
;; Caret keys are remapped for HAEI: `i` steps right (crease default `l`), and
;; the on-fold-line editing keys (x/r/v) are disabled so the cut operator (x),
;; inner-textobject prefix (r) and visual (v) keep their global meaning.
{1 "MarcusSanchez/crease.nvim"
 :event "BufReadPost"
 :opts
 {:keys
  {:caret
   {:l false
    :i true
    :x false
    :X false
    :r false
    :v false}}}}
