(local rounded {:style :rounded :padding [0 1]})

{1 "folke/noice.nvim"
 :event :VeryLazy
 :keys [{1 :<leader>sn 2 false}
        {1 :<leader>snl 2 false}
        {1 :<leader>snh 2 false}
        {1 :<leader>sna 2 false}
        {1 :<leader>snd 2 false}
        {1 :<leader>snt 2 false}
        ;; normal-mode <C-f> belongs to fff (find files)
        {1 :<c-f> 2 false :mode :n}]
 :opts {:cmdline {:view :cmdline_popup}
        ;; negative rows count up from the bottom of the editor
        :views {:cmdline_popup {:relative :editor
                                :position {:row -2 :col "50%"}
                                :size {:min_width 60 :width :auto :height :auto}
                                :border rounded}
                :cmdline_popupmenu {:relative :editor
                                    :position {:row -5 :col "50%"}
                                    :size {:width :auto :height :auto :max_height 10}
                                    :border rounded}
                :mini {:relative :editor
                       :position {:row -1 :col "100%"}
                       :align :message-right}
                :popup {:relative :editor :position {:row -10 :col "50%"}}
                :confirm {:relative :editor :position {:row -8 :col "50%"}}
                :hover {:relative :cursor :position {:row 1 :col 0}}
                :input {:relative :editor
                        :position {:row -2 :col "50%"}
                        :size {:min_width 60 :width :auto :height :auto}
                        :border rounded}}
        :presets {:bottom_search true
                  :command_palette false
                  :long_message_to_split true
                  :inc_rename false}
        ;; blink.cmp handles the cmdline popupmenu
        :popupmenu {:enabled false}
        :routes [{:filter {:event :msg_show :kind :emsg :find :E21}
                  :opts {:skip true}}]
        :lsp {:override {:vim.lsp.util.convert_input_to_markdown_lines false
                         :vim.lsp.util.stylize_markdown false
                         :cmp.entry.get_documentation false}}
        :commands {:all {:view :split
                         :opts {:enter true :format :details}
                         :filter {}
                         :filter_opts {:reverse true}}}}}
