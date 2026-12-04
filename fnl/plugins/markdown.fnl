(local text-ft [:markdown :text :feature :gitcommit])
(local render-ft (vim.list_extend (vim.list_slice text-ft) [:typescript :typescriptreact :vue]))

[{1 "iamcco/markdown-preview.nvim"
  :keys [{1 :<leader>mp 2 :<cmd>MarkdownPreviewToggle<cr> :ft :markdown :desc "Markdown preview"}]}

 {1 "folke/todo-comments.nvim"
  :cmd [:TodoTrouble]
  :event :LazyFile
  :opts {}}

 {1 "mfussenegger/nvim-lint"
  :opts (fn [_ opts]
          (set opts.linters_by_ft (or opts.linters_by_ft {}))
          (tset opts.linters_by_ft :markdown [])
          (tset opts.linters_by_ft :markdown.mdx [])
          opts)}

 {1 "tadmccorkle/markdown.nvim"
  :enabled true
  :ft text-ft
  :opts {:mappings {:inline_surround_delete :gsd
                    :inline_surround_change :gsc}}
  :keys [{1 :<leader>pf 2 :<cmd>MDTaskToggle<cr> :ft text-ft :desc "Toggle task checkbox"}
         {1 :<leader>pl 2 :<cmd>MDListItemBelow<cr> :ft text-ft :desc "Add list item below"}]}

 {1 "MeanderingProgrammer/render-markdown.nvim"
  :ft render-ft
  :opts {:enabled true
         :file_types render-ft
         :code {:sign false :width :block :right_pad 1}
         :heading {:sign false
                   :icons ["󰲡 " "󰲣 " "󰲥 " "󰲧 " "󰲩 " "󰲫 "]}
         :overrides {:filetype {:typescript {:enabled false}
                                :typescriptreact {:enabled false}
                                :vue {:enabled false}}}}
  :keys []
  :config (fn [_ opts]
            ((. (require :render-markdown) :setup) opts))}]
