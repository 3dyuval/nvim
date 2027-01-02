;; HAEI text objects: t = inner (native i), l = around (native a).
;; Native r is free for replace; native s is free for substitute.
(local map vim.keymap.set)
(local code (require :utils.code))

(map [:o :v] :t :i {:desc "Inner (i)"})
(map [:o :v] :l :a {:desc "Around (a)"})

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
  (map [:o :x] (.. :t key) (.. :i key) {:desc (.. "Inner " name)})
  (map [:o :x] (.. :l key) (.. :a key) {:desc (.. "Around " name)}))

(each [key [object name] (pairs {:d [:w "word"] :D [:W "WORD"]})]
  (map [:o :v] (.. :t key) (.. :i object) {:desc (.. "Inner " name)})
  (map [:o :v] (.. :l key) (.. :a object) {:desc (.. "Around " name)}))

(map [:o :x] "t`" code.select_fenced_code_block_inner {:desc "Inner code block"})
(map [:o :x] "l`" code.select_fenced_code_block_around {:desc "Around code block"})
(map [:n :o :v] :le code.select_self_closing_tag {:desc "Select self-closing tag"})
