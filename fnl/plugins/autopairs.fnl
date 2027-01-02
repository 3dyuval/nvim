[{1 "windwp/nvim-autopairs"
  :event :InsertEnter
  :opts {:check_ts true
         :ts_config {:lua [:string]
                     :javascript [:template_string]
                     :typescript [:template_string]}}}
 {1 "windwp/nvim-ts-autotag"
  :event [:BufReadPre :BufNewFile]
  :ft [:html :css :javascript :typescript :javascriptreact :typescriptreact :vue :svelte]
  :dependencies ["nvim-treesitter/nvim-treesitter"]
  :opts {:opts {:enable_close true
                :enable_rename true
                :enable_close_on_slash false}}}
 {1 "3dyuval/tabout.nvim"
  :lazy false
  :priority 1000
  :opts {:tabkey :<Tab>
         :backwards_tabkey :<S-Tab>
         :act_as_tab true
         :act_as_shift_tab false
         :default_tab :<C-t>
         :default_shift_tab :<C-d>
         :enable_backwards true
         :completion false
         :ignore_beginning true
         :exclude []}}
 {1 "nvim-mini/mini.pairs"
  :enabled false}]
