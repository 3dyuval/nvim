(local js-filetypes [:javascript :typescript :javascriptreact :typescriptreact])

(fn setup-virtual-text []
  ((. (require :nvim-dap-virtual-text) :setup)
   {:enabled true
    :enabled_commands true
    :highlight_changed_variables true
    :highlight_new_as_changed false
    :show_stop_reason true
    :commented false
    :only_first_definition true
    :all_references false
    :display_callback (fn [variable _buf _stackframe _node options]
                        (if (= options.virt_text_pos :inline)
                            (.. " = " variable.value)
                            (.. variable.name " = " variable.value)))
    :virt_text_pos (if (= (vim.fn.has :nvim-0.10) 1) :inline :eol)
    :all_frames false
    :virt_lines false}))

(fn js-debug-adapter [path]
  {:type :server
   :host :localhost
   :port "${port}"
   :executable {:command :node :args [path "${port}"]}})

(fn prompt-url []
  (let [co (coroutine.running)]
    (coroutine.create
      (fn []
        (vim.ui.input {:prompt "Enter URL: " :default "http://localhost:3000"}
                      (fn [url]
                        (when (and url (not= url ""))
                          (coroutine.resume co url))))))))

(fn _chrome-configs []
  [{:type :pwa-chrome
    :request :launch
    :name "Launch & Debug Chrome"
    :url prompt-url
    :webRoot (vim.fn.getcwd)
    :protocol :inspector
    :sourceMaps true
    :userDataDir false}])

(fn node-configs []
  [{:name "Debug current file (node)"
    :type :pwa-node
    :request :launch
    :program "${file}"
    :cwd "${fileDirname}"
    :sourceMaps true
    :skipFiles ["<node_internals>/**" "**/node_modules/**"]}])

(fn load-launch-json [dap]
  (let [path (.. (vim.fn.getcwd) "/.vscode/launch.json")]
    (when (not= (vim.fn.filereadable path) 0)
      (set dap.configurations.javascript [])
      (set dap.configurations.typescript [])
      (let [(ok err) (pcall #((. (require :dap.ext.vscode) :load_launchjs)
                              path
                              {:pwa-node js-filetypes
                               :pwa-chrome js-filetypes
                               :node [:javascript :typescript]}))]
        (when (not ok)
          (let [msg (tostring err)]
            (if (or (msg:match :json) (msg:match :parse))
                (vim.notify (.. "DAP: JSON parsing error in launch.json. Try using JSON5 syntax or check for syntax errors.\nError: "
                                msg)
                            vim.log.levels.ERROR)
                (vim.notify (.. "DAP: Failed to load launch.json: " msg)
                            vim.log.levels.WARN))))))))

(fn override-chrome-executable [dap]
  (let [chrome-path (if (= (vim.fn.has :mac) 1)
                        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
                        "/usr/bin/chromium")
        user-data-dir (or (os.getenv :LOCALDATADIR) "/tmp/chrome-debug-profile")]
    (if (= (vim.fn.executable chrome-path) 0)
        (vim.notify (.. "DAP: Chrome not found at " chrome-path)
                    vim.log.levels.WARN)
        (each [_ ft (ipairs [:javascript :typescript])]
          (each [_ config (pairs (or (. dap.configurations ft) []))]
            (when (and (= config.type :pwa-chrome)
                       (not config.runtimeExecutable))
              (set config.runtimeExecutable chrome-path)
              (set config.runtimeArgs (or config.runtimeArgs []))
              (vim.list_extend config.runtimeArgs
                               [(.. "--user-data-dir=" user-data-dir)
                                "--ignore-certificate-errors"])))))))

(fn setup-ui [dap ui]
  (vim.schedule
    #(ui.setup {:mappings {:edit :m
                           :expand [:<CR> :<2-LeftMouse>]
                           :open :g
                           :remove :d
                           :repl :y
                           :toggle :s}}))
  (each [name sign (pairs {:DapBreakpoint {:text "🐞" :texthl :DiagnosticError}
                           :DapBreakpointCondition {:text "🔶" :texthl :DiagnosticWarn}
                           :DapBreakpointRejected {:text "🚫" :texthl :DiagnosticError}
                           :DapLogPoint {:text "📝" :texthl :DiagnosticInfo}
                           :DapStopped {:text "▶️"
                                        :texthl :DiagnosticOk
                                        :linehl :DapStoppedLine}})]
    (vim.fn.sign_define name sign))
  (vim.api.nvim_set_hl 0 :DapStoppedLine {:bg "#2d3748"})
  (set dap.listeners.before.attach.dapui_config #(ui.open))
  (set dap.listeners.before.launch.dapui_config #(ui.open))
  (set dap.listeners.before.event_terminated.dapui_config #(ui.close))
  (set dap.listeners.before.event_exited.dapui_config #(ui.close)))

(fn setup-keymaps [dap ui]
  (each [lhs [rhs desc] (pairs {:<leader>dd [#(dap.toggle_breakpoint) "Toggle Breakpoint"]
                                :<leader>dc [#(dap.continue) "Continue"]
                                :<leader>di [#(dap.step_into) "Step Into"]
                                :<leader>do [#(dap.step_over) "Step Over"]
                                :<leader>du [#(dap.step_out) "Step Out"]
                                :<leader>dr [#(dap.repl.open) "Open REPL"]
                                :<leader>dl [#(dap.run_last) "Run Last"]
                                :<leader>dq [#(do (dap.terminate) (ui.close)) "Terminate"]})]
    (vim.keymap.set :n lhs rhs {: desc})))

(fn config []
  (let [dap (require :dap)
        ui (require :dapui)
        js-debug-path (.. (vim.fn.stdpath :data)
                          "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js")
        (json5-ok json5) (pcall require :json5)]
    ((. (require :mason-nvim-dap) :setup)
     {:ensure_installed [:js-debug-adapter] :automatic_installation true})
    (dap.set_log_level :TRACE)
    (when json5-ok
      (tset (require :dap.ext.vscode) :json_decode json5.parse))
    (setup-virtual-text)
    (if (= (vim.fn.filereadable js-debug-path) 0)
        (vim.notify (.. "DAP: js-debug-adapter not found at " js-debug-path)
                    vim.log.levels.ERROR)
        (do
          (set dap.adapters.pwa-node (js-debug-adapter js-debug-path))
          (set dap.adapters.pwa-chrome (js-debug-adapter js-debug-path))
          (set dap.configurations.typescript (node-configs))
          (set dap.configurations.javascript dap.configurations.typescript)
          (load-launch-json dap)
          (vim.defer_fn #(override-chrome-executable dap) 100)
          (setup-ui dap ui)
          (setup-keymaps dap ui)))))

[{1 "Joakker/lua-json5"
  :build (fn []
           (when (not= (os.execute "./install.sh") 0)
             (vim.notify "lua-json5 build failed, falling back to regular JSON"
                         vim.log.levels.WARN)))
  :event :VeryLazy}
 {1 "mfussenegger/nvim-dap"
  :cmd [:DapContinue :DapToggleBreakpoint :DapStepInto :DapStepOver :DapStepOut :DapTerminate]
  :keys [{1 :<leader>dd :desc "Toggle Breakpoint"}
         {1 :<leader>dc :desc "Continue"}
         {1 :<leader>di :desc "Step Into"}
         {1 :<leader>do :desc "Step Over"}
         {1 :<leader>du :desc "Step Out"}
         {1 :<leader>dr :desc "Open REPL"}
         {1 :<leader>dl :desc "Run Last"}
         {1 :<leader>dq :desc "Terminate"}]
  :dependencies ["rcarriga/nvim-dap-ui"
                 "nvim-neotest/nvim-nio"
                 "theHamsta/nvim-dap-virtual-text"
                 "Joakker/lua-json5"
                 "jay-babu/mason-nvim-dap.nvim"]
  : config}]
