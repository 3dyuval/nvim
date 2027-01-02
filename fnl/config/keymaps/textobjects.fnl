;; HAEI text objects: r = inner (native i), t = around (native a).
;; Loaded last so visual X (replace) wins over the cut in natives.fnl.
(local lset vim.keymap.set)
(local code (require :utils.code))

(lset [:o :v] :r :i {:desc "Inner (i)"})
(lset [:o :v] :t :a {:desc "Around (a)"})
(lset [:o :v] :X :r {:desc "Replace"})

(each [key name (pairs {"(" "parentheses"
                        ")" "parentheses"
                        "[" "brackets"
                        "]" "brackets"
                        "{" "braces"
                        "}" "braces"
                        "<" "angle brackets"
                        ">" "angle brackets"
                        "\"" "quotes"
                        "'" "single quotes"
                        :w "word"
                        :W "WORD"
                        :p "paragraph"
                        :b "block"
                        :B "Block"})]
  (lset [:o :x] (.. :r key) (.. :i key) {:desc (.. "Inner " name)})
  (lset [:o :x] (.. :t key) (.. :a key) {:desc (.. "Around " name)}))

(each [key [object name] (pairs {:d [:w "word"] :D [:W "WORD"]})]
  (lset [:o :v] (.. :r key) (.. :i object) {:desc (.. "Inner " name)})
  (lset [:o :v] (.. :t key) (.. :a object) {:desc (.. "Around " name)}))

(lset [:o :x] "r`" code.select_fenced_code_block_inner {:desc "Inner code block"})
(lset [:o :x] "t`" code.select_fenced_code_block_around {:desc "Around code block"})
(lset [:n :o :v] :te code.select_self_closing_tag {:desc "Select self-closing tag"})
