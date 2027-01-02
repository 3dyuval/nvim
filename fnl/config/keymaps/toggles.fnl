(local {: register} (require :config.keymaps.register))
(local map vim.keymap.set)

(register "<leader>ug"
  {:group "Git Signs"
   :g {:cmd "<leader>uG"                          :desc "Toggle Git Signs"}
   :l {:cmd ":Gitsigns toggle_linehl<CR>"         :desc "Toggle line highlights"}
   :n {:cmd ":Gitsigns toggle_numhl<CR>"          :desc "Toggle number highlights"}
   :w {:cmd ":Gitsigns toggle_word_diff<CR>"      :desc "Toggle word diff"}
   :b {:cmd ":Gitsigns toggle_current_line_blame<CR>" :desc "Toggle current line blame"}})

(map :n :<leader>ul (fn [] ((. (require :lensline) :toggle_view)))
      {:desc "Toggle lensline"})

(map :n :<leader>uD
      (fn []
        (let [current (. (vim.diagnostic.config) :virtual_text)]
          (if current
              (do (vim.diagnostic.config {:virtual_text false})
                  (vim.notify "Diagnostic virtual text off"))
              (do (vim.diagnostic.config {:virtual_text {:spacing 4 :source :if_many :prefix "●"}})
                  (vim.notify "Diagnostic virtual text on")))))
      {:desc "Toggle diagnostic virtual text"})

(map :n :<leader>ur (fn [] ((. (require :render-markdown) :buf_toggle)))
      {:desc "Toggle render markdown (buffer)"})

(map :n :<leader>uu "<cmd>DapVirtualTextToggle<CR>"
      {:desc "Toggle DAP virtual text"})

(map :n :<leader>uh
      (fn []
        (let [b (vim.api.nvim_get_current_buf)]
          (vim.lsp.inlay_hint.enable (not (vim.lsp.inlay_hint.is_enabled {:bufnr b}))
                                     {:bufnr b})))
      {:desc "Toggle inlay hints"})

(register "<leader>un"
  {:group "Notifications"
   :n {:cmd (fn [] ((. (require :snacks) :notifier :hide))) :desc "Dismiss All Notifications"}
   :a {:cmd ":NoiceAll<CR>"  :desc "Show all notifications"}
   :l {:cmd ":NoiceLast<CR>" :desc "Show last notification"}})

(map :n :<leader>unp
      (fn []
        (let [messages ((. (require :noice.message.manager) :get) {} {:history true :sort true})
              last (. messages (length messages))]
          (when last
            (vim.fn.setreg "+" (last:content))
            (vim.notify "Copied to clipboard"))))
      {:desc "Copy last notification to clipboard"})
