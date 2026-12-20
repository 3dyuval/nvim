{1 "kawre/mochi.nvim"
 :version "*"
 :priority 1000
 :lazy false
 :config (fn []
           (vim.api.nvim_create_user_command
             :MetaView
             (fn [] ((. (require :workspace.meta) :open)))
             {:desc "MetaView: browse ~/learn repos"}))}
