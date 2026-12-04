(local js-ft [:typescriptreact :javascriptreact :typescript :javascript])

(fn filter-snippets [filetype file]
  (if (not (file:find :friendly-snippets 1 true))
      true
      (let [allowed {:typescript          [:javascript/typescript.json :javascript/tsdoc.json]
                     :typescriptreact     [:javascript/react-ts.json :javascript/typescript.json :javascript/tsdoc.json]
                     :elixir              [:elixir.json]
                     :sh                  [:shell/shell.json]
                     :bash                [:shell/shell.json]
                     :zsh                 [:shell/shell.json]
                     :fennel              [:fennel.json]
                     :lua                 [:lua/lua.json :lua/luadoc.json]}
            files (. allowed filetype)]
        (if (not files)
            false
            (do (var found false)
                (each [_ f (ipairs files) :until found]
                  (when (file:find f 1 true) (set found true)))
                found)))))

[{1 "rafamadriz/friendly-snippets" :lazy true}

 {1 "saghen/blink.cmp"
  :enabled true
  :dependencies ["ribru17/blink-cmp-spell"
                 "becknik/blink-cmp-luasnip-choice"
                 "archie-judd/blink-cmp-words"
                 {1 "saghen/blink.compat" :version "*" :opts {}}]
  :opts
  {:sources
   {:per_filetype
    {:sql              [:dadbod :buffer]
     :markdown         [:lsp :buffer :spell :thesaurus]
     :elixir           [:lsp :buffer :snippets]
     :mysql            [:dadbod :buffer]
     :plsql            [:dadbod :buffer]
     :javascript       [:lsp :path :buffer]
     :javascriptreact  [:lsp :path :buffer]
     :typescript       [:lsp :path :snippets :buffer]
     :typescriptreact  [:lsp :path :snippets :buffer]
     :vue              [:lsp :path :snippets :buffer]
     :html             [:lsp :path :buffer]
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
      :opts {:friendly_snippets false
             :search_paths [(.. (vim.fn.stdpath :config) :/snippets)
                            (.. (vim.fn.stdpath :data) :/lazy/friendly-snippets/snippets)]
             :filter_snippets filter-snippets}}
     :choice  {:name "LuaSnip Choice Nodes" :module :blink-cmp-luasnip-choice :opts {}}
     :lsp     {:name :lsp :enabled true :module :blink.cmp.sources.lsp :fallbacks [:buffer]}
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
   {:trigger {:show_on_insert true :prefetch_on_insert true}
    :keyword {:range :full}
    :accept
    {:auto_brackets
     {:enabled true
      :default_brackets ["(" ")"]
      :kind_resolution {:enabled true :blocked_filetypes js-ft}
      :semantic_token_resolution {:enabled true :blocked_filetypes js-ft :timeout_ms 400}}}}}}]
