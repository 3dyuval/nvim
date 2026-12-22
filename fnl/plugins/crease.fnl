;; crease.nvim - LSP/treesitter/indent folding with syntax-colored fold lines.
;; Replaces nvim-ufo. Fold COMMANDS stay native (zR/zr/zM/zm, zH/zI and the
;; treewalker fold-walk <M-h>/<M-i>) since crease drives Vim's own fold levels.
;; Caret step keys are disabled: `i` (crease default `l` was remapped, now
;; dropped) keeps its global HAEI meaning, and the on-fold-line editing keys
;; (x/r/v) are disabled so the cut operator (x), inner-textobject prefix (r)
;; and visual (v) keep their global meaning.
{1 "MarcusSanchez/crease.nvim"
 :event "BufReadPost"
 :opts
 {:keys
  {:caret
   {:l false
    :i false
    :x false
    :X false
    :r false
    :v false}}}}
