(local js-ft [:typescriptreact :javascriptreact :typescript :javascript])

(fn in-string-or-comment? []
  (let [(ok hit) (pcall (fn []
                          (var node (vim.treesitter.get_node))
                          (var found false)
                          (while (and node (not found))
                            (let [t (node:type)]
                              (when (or (t:match :string) (t:match :comment))
                                (set found true)))
                            (set node (node:parent)))
                          found))]
    (and ok hit)))

(fn drop-region-snippets [_ctx items]
  (vim.tbl_filter (fn [i] (not (or (= i.label "#region") (= i.label "#endregion"))))
                  items))

[{1 "rafamadriz/friendly-snippets" :lazy true}

 {1 "saghen/blink.cmp"
  :enabled true
  :dependencies ["ribru17/blink-cmp-spell"
                 "becknik/blink-cmp-luasnip-choice"
                 "archie-judd/blink-cmp-words"
                 {1 "saghen/blink.compat" :version "*" :opts {}}
                 "L3MON4D3/LuaSnip"]
  :opts
  {:snippets {:preset :luasnip}
   :sources
   {:min_keyword_length (fn [] (if (= vim.bo.filetype :markdown) 3 1))
    :per_filetype
    {:sql              [:dadbod :buffer]
     :markdown         [:lsp :snippets :buffer :spell :thesaurus]
     :elixir           [:lsp :buffer :snippets]
     :mysql            [:dadbod :buffer]
     :plsql            [:dadbod :buffer]
     :javascript       [:lsp :path :buffer]
     :javascriptreact  [:lsp :path :buffer]
     :typescript       [:lsp :path :snippets :buffer]
     :typescriptreact  [:lsp :path :snippets :buffer]
     :vue              [:lsp :path :snippets :buffer]
     :html             [:lsp :snippets :path :buffer]
     :css              [:lsp :path :buffer]
     :scss             [:lsp :path :buffer]
     :json             [:lsp :path :buffer]
     :sh               [:curl :jq :yq :lsp :path :snippets :buffer]
     :bash             [:curl :jq :yq :lsp :path :snippets :buffer]
     :zsh              [:curl :jq :yq :lsp :path :snippets :buffer]
     :amber            [:curl :jq :yq :lsp :path :buffer]
     :gitcommit        [:commitlint :snippets :buffer :path]
     :AvanteInput      [:avante_commands :avante_mentions :avante_files :avante_shortcuts]}
    :providers
    {:snippets
     {:score_offset 10
      :enabled (fn [] (not (in-string-or-comment?)))
      :transform_items drop-region-snippets}
     :choice  {:name "LuaSnip Choice Nodes" :module :blink-cmp-luasnip-choice :opts {}}
     :lsp     {:name :lsp :enabled true :module :blink.cmp.sources.lsp :fallbacks [:buffer] :score_offset 20}
     :dadbod  {:name :Dadbod :module :vim_dadbod_completion.blink}
     :curl    {:name :curl :module :blink.sources.curl}
     :jq      {:name :jq :module :blink.sources.jq}
     :yq      {:name :yq :module :blink.sources.jq}
     :commitlint {:name :commitlint :module :blink.sources.commitlint}
     :thesaurus  {:name :blink-cmp-words
                  :module :blink-cmp-words.thesaurus
                  :opts {:score_offset 0
                         :definition_pointers ["!" "&" "^"]
                         :similarity_pointers ["&" "^"]
                         :similarity_depth 2}}
     :dictionary {:name :blink-cmp-words
                  :module :blink-cmp-words.dictionary
                  :opts {:dictionary_search_threshold 3
                         :score_offset 0
                         :definition_pointers ["!" "&" "^"]}}
     :spell   {:name :Spell :module :blink-cmp-spell :opts {}}
     :avante_commands  {:name :avante_commands  :module :blink.compat.source :score_offset 90   :opts {}}
     :avante_files     {:name :avante_files     :module :blink.compat.source :score_offset 100  :opts {}}
     :avante_mentions  {:name :avante_mentions  :module :blink.compat.source :score_offset 1000 :opts {}}
     :avante_shortcuts {:name :avante_shortcuts :module :blink.compat.source :score_offset 1000 :opts {}}}}
   :keymap
   {:preset :default
    :<Tab>  []
    :<Up>   [:select_prev :fallback]
    :<Down> [:select_next :fallback]
    :<CR>   [:accept :snippet_forward :fallback]
    :<C-CR> [:fallback]}
   :cmdline
   {:enabled true
    :sources (fn [] (if (= (vim.fn.getcmdtype) ":") [:cmdline] []))
    :keymap {:preset :none
             :<Up>   [:select_prev :fallback]
             :<Down> [:select_next :fallback]
             :<Tab>  [:accept :fallback]
             :<C-e>  [:cancel :fallback]
             :<C-p>  [:select_prev :fallback]
             :<C-n>  [:select_next :fallback]}
    :completion {:list {:selection {:preselect true}}
                 :menu {:auto_show (fn [] (= (vim.fn.getcmdtype) ":"))}}}
   :completion
   {:list {:selection {:preselect false :auto_insert false}}
    :trigger {:show_on_insert true :prefetch_on_insert true :show_in_snippet false}
    :keyword {:range :full}
    :accept
    {:auto_brackets
     {:enabled true
      :default_brackets ["(" ")"]
      :kind_resolution {:enabled true :blocked_filetypes js-ft}
      :semantic_token_resolution {:enabled true :blocked_filetypes js-ft :timeout_ms 400}}}}}}]
