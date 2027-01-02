;; HAEI text objects: r = inner (native i), t = around (native a).
;; Loaded last so visual X (replace) wins over the cut in natives.fnl.
(local map vim.keymap.set)
(local code (require :utils.code))

(map [:o :v] :r :i {:desc "Inner (i)"})
(map [:o :v] :t :a {:desc "Around (a)"})
(map [:o :v] :X :r {:desc "Replace"})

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
  (map [:o :x] (.. :r key) (.. :i key) {:desc (.. "Inner " name)})
  (map [:o :x] (.. :t key) (.. :a key) {:desc (.. "Around " name)}))

(each [key [object name] (pairs {:d [:w "word"] :D [:W "WORD"]})]
  (map [:o :v] (.. :r key) (.. :i object) {:desc (.. "Inner " name)})
  (map [:o :v] (.. :t key) (.. :a object) {:desc (.. "Around " name)}))

(map [:o :x] "r`" code.select_fenced_code_block_inner {:desc "Inner code block"})
(map [:o :x] "t`" code.select_fenced_code_block_around {:desc "Around code block"})
(map [:n :o :v] :te code.select_self_closing_tag {:desc "Select self-closing tag"})
