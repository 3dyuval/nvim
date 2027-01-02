{1 "folke/which-key.nvim"
 :event :VeryLazy
 :opts {:spec []
        ;; exclude operator-pending ("o") so cs([ etc. work
        :triggers [{1 :<auto> :mode :nxs}]
        :plugins {:spelling false
                  :presets {:operators false
                            :motions false
                            :text_objects false
                            :windows false
                            :nav false
                            :z false
                            :g false}
                  ;; register preview interferes with the command line
                  :registers false}}}
