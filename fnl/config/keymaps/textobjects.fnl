(local map vim.keymap.set)
(local code (require :utils.code))

(map [:o :v] :t :i {:desc "Inner (i)"})
(map [:o :v] :s :a {:desc "Around (a)"})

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
  (map [:o :x] (.. :s key) (.. :a key) {:desc (.. "Around " name)}))

(each [key [object name] (pairs {:d [:w "word"] :D [:W "WORD"]})]
  (map [:o :v] (.. :t key) (.. :i object) {:desc (.. "Inner " name)})
  (map [:o :v] (.. :s key) (.. :a object) {:desc (.. "Around " name)}))

(map [:o :x] "t`" code.select_fenced_code_block_inner {:desc "Inner code block"})
(map [:o :x] "s`" code.select_fenced_code_block_around {:desc "Around code block"})
(map [:n :o :v] :se code.select_self_closing_tag {:desc "Select self-closing tag"})
