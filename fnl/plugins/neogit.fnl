(fn conflict-popup []
  ((. (require :utils.neogit-commands) :create_conflict_popup)))

(fn on-status-buffer [{: buf}]
  (vim.keymap.set :n :D conflict-popup
                  {:buffer buf :desc "File resolution popup" :nowait true})
  (pcall vim.keymap.del :n :m {:buffer buf})
  nil)

(fn on-rebase-buffer [{: buf}]
  (vim.keymap.set :n :z :u {:buffer buf :desc "Undo"}))

(fn log-popup [popup]
  (each [_ arg (ipairs popup.state.args)]
    (when (and (= arg.type :switch)
               (or (= arg.cli :graph) (= arg.cli :color) (= arg.cli :decorate)))
      (set arg.enabled true))))

(fn rebase-popup [popup]
  (popup:switch :g :Xtheirs "Accept theirs on conflicts" {:cli_prefix "-"})
  (popup:switch :p :Xours "Accept ours on conflicts" {:cli_prefix "-"})
  nil)

{1 "NeogitOrg/neogit"
 :cmd [:Neogit :NeogitResetState :NeogitConflictResolve]
 :dependencies ["nvim-lua/plenary.nvim"
                "dlyongemallo/diffview-plus.nvim"
                "folke/snacks.nvim"
                "3dyuval/git-resolve-conflict.nvim"]
 :config (fn [_ opts]
           ((. (require :utils.neogit-commands) :setup))
           (vim.api.nvim_create_autocmd :FileType
             {:pattern :NeogitStatus :callback on-status-buffer})
           (vim.api.nvim_create_autocmd :FileType
             {:pattern :NeogitRebaseTodo :callback on-rebase-buffer})
           ((. (require :neogit) :setup) opts))
 :opts {:graph_style :kitty
        :console_timeout 100
        :auto_show_console true
        :auto_show_console_on :error
        :auto_close_console false
        :filewatcher {:enabled true :debounce_ms 500}
        :integrations {:diffview true :telescope false :snacks true}
        :merge_editor {:kind :auto}
        :commit_view {:kind :vsplit}
        :log_view {:kind :tab :use_diffview true}
        :autoinstall true
        :builders {:NeogitLogPopup log-popup
                   :NeogitRebasePopup rebase-popup}
        :mappings {:popup {:m false
                           :M :MergePopup
                           :R :RemotePopup}
                   :status {:m false
                            :s :Stage
                            :<leader>q :Close
                            :Q false
                            :! :Command
                            ;; typed, so blink cmdline completion shows
                            :G (fn [] (vim.api.nvim_feedkeys ":Git" :t false))
                            :C :InitRepo
                            :D conflict-popup}
                   ;; plain letters clash with HAEI, so actions sit on Alt
                   :rebase_editor {:<M-e> :MoveUp
                                   :<M-a> :MoveDown
                                   :gk false
                                   :gj false
                                   :<M-p> :Pick
                                   :<M-r> :Reword
                                   :<M-s> :Squash
                                   :<M-f> :Fixup
                                   :<M-x> :Execute
                                   :<M-d> :Drop
                                   :<M-b> :Break
                                   :p false
                                   :r false
                                   :e false
                                   :s false
                                   :f false
                                   :x false
                                   :d false
                                   :b false}}}}
