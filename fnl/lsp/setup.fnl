;; Global capabilities for all servers.
;; Must merge blink.cmp's completion capabilities (snippetSupport, resolve,
;; etc.) -- a bare {positionEncoding} table REPLACES nvim's defaults and strips
;; textDocument.completion, which silently breaks schema-driven completion
;; (e.g. jsonls property suggestions from a $schema). get_lsp_capabilities with
;; include_nvim_defaults=true folds nvim defaults + blink caps + our override.
;; pcall-guarded so a missing/not-yet-loaded blink still yields nvim defaults.
(local capabilities
       (let [(ok blink) (pcall require :blink.cmp)]
         (if ok
             (blink.get_lsp_capabilities {:positionEncoding :utf-8} true)
             (vim.tbl_deep_extend :force
                                  (vim.lsp.protocol.make_client_capabilities)
                                  {:positionEncoding :utf-8}))))

(vim.lsp.config "*" {:capabilities capabilities :root_markers [:.git]})

;; Enable all servers
(vim.lsp.enable [:lua_ls
                 :rust_analyzer
                 :vtsls
                 :vue_ls
                :expert
                  :cssls
                  :html
                  :emmet_language_server
                  :jsonls
                  :kcl_lsp
                  :shuck
                  :fennel_ls
                  :clangd])

(vim.lsp.config :lua_ls
                {:settings {:Lua {:runtime {:version :LuaJIT}
                                  :diagnostics {:globals [:vim]}
                                  :workspace {:checkThirdParty false}
                                  :telemetry {:enable false}}}})

(vim.lsp.config :rust_analyzer
                {:settings {:rust-analyzer {:cargo {:allFeatures true
                                                    :loadOutDirsFromCheck true
                                                    :buildScripts {:enable true}}
                                            :checkOnSave {:command :clippy}
                                            :procMacro {:enable true}}}})

(local vue-plugin-location
       (.. (vim.fn.stdpath :data)
           "/mason/packages/vue-language-server/node_modules/@vue/language-server"))

;; 7044/7047: implicit-any spread/rest inference noise. 6133 (unused) was here
;; too but it hid unused imports/vars in .vue — kept now.
(local ignored-diag-codes {7047 true 7044 true})

;; Root on the nearest tsconfig/jsconfig (then package.json) BEFORE .git. The
;; global "*" config roots on .git, but this monorepo has .git at ~/gc/web while
;; the actual Vue app + tsconfig.json (path aliases @/*, @RuleBuilder/*) lives in
;; client/. Rooting at .git made vtsls miss client/tsconfig.json and fall back to
;; implicitProjectConfig — no aliases, weak inference, scans server/ too: the slow
;; + incomplete .vue completion. tsconfig/jsconfig first re-roots vtsls at client/.
(local ts-root-markers [:tsconfig.json :jsconfig.json :package.json :.git])

(vim.lsp.config :lua-language-server
                ;; TODO: hide table indices inlay hints
                {:settings {}}

                )
(vim.lsp.config :vtsls
                ;; vtsls is the TS companion for vue_ls's hybrid mode (mandatory since
                ;; Volar 3.0 removed takeover mode). It attaches to .vue and loads
                ;; @vue/typescript-plugin so vue_ls can forward tsserver requests to it.
                {:root_markers ts-root-markers
                 :filetypes [:typescript
                             :typescriptreact
                             :javascript
                             :javascriptreact
                             :vue]
                 :settings {:vtsls {:autoUseWorkspaceTsdk false
                                    :tsserver {:globalPlugins [{:name "@vue/typescript-plugin"
                                                                :location vue-plugin-location
                                                                :languages [:vue]
                                                                :configNamespace :typescript}]}}
                            :typescript {:preferences {:importModuleSpecifier :relative}
                                         :inlayHints {:parameterNames {:enabled :literals}
                                                      :parameterTypes {:enabled true}
                                                      :variableTypes {:enabled false}
                                                      :propertyDeclarationTypes {:enabled false}
                                                      :enumMemberValues {:enabled true}}}
                            :javascript {:implicitProjectConfig {:checkJs true
                                                                 :strictNullChecks false
                                                                 :strictFunctionTypes false}
                                         :lib [:ES2020 :DOM]}}
                 :handlers {:textDocument/publishDiagnostics (fn [err
                                                                  result
                                                                  ctx]
                                                               (when (and result
                                                                          result.diagnostics)
                                                                 (set result.diagnostics
                                                                      (vim.tbl_filter (fn [d]
                                                                                        (not (. ignored-diag-codes
                                                                                                d.code)))
                                                                                      result.diagnostics)))
                                                               ((. vim.lsp.handlers
                                                                   :textDocument/publishDiagnostics) err
                                                                                                                                                                                         result
                                                                                                                                                                                         ctx))
                            :textDocument/documentSymbol (fn [err
                                                              result
                                                              ctx
                                                              config]
                                                           ;; Filter flat import/keyword symbols vtsls returns for Vue <script setup>
                                                           ;; All symbols are kind 5 (Class) so filter by name pattern instead
                                                           (let [result (if (and result
                                                                                 (= (. vim.bo
                                                                                       ctx.bufnr
                                                                                       :filetype)
                                                                                    :vue))
                                                                            (vim.tbl_filter (fn [sym]
                                                                                              (let [n sym.name]
                                                                                                (not (or (= n
                                                                                                            :import)
                                                                                                         (= n
                                                                                                            :from)
                                                                                                         (= n
                                                                                                            :export)
                                                                                                         (vim.startswith n
                                                                                                                         "import ")
                                                                                                         (vim.startswith n
                                                                                                                         :script)))))
                                                                                            result)
                                                                            result)]
                                                             ((. vim.lsp.handlers
                                                                 :textDocument/documentSymbol) err
                                                                                                                                                                                 result
                                                                                                                                                                                 ctx
                                                                                                                                                                                 config)))}})

;; Hybrid mode is mandatory since Volar 3.0 (takeover mode removed in #5248).
;; vue_ls owns template/CSS and forwards TS requests to vtsls. It produces NO
;; usable document symbols in this mode — the .vue outline comes from treesitter
;; (aerial.nvim), not LSP. rename is owned by vtsls; documentSymbol on vue_ls is
;; disabled so the picker doesn't query a server that returns nothing.
;;
;; The tsserver/request handler is the forwarding bridge current vue-language-
;; server (3.3.x) requires: for features vue_ls fronts but needs tsserver for
;; (completion, inlay hints, signature help, template-side code actions) it emits
;; a tsserver/request; without this handler those requests never resolve and
;; HANG — which is why .vue autocomplete returned nothing. Forward each to vtsls
;; via typescript.tsserverRequest and notify the body back on tsserver/response.
(fn tsserver-request-handler [_ result ctx]
  (let [vtsls (. (vim.lsp.get_clients {:bufnr ctx.bufnr :name :vtsls}) 1)]
    (when vtsls
      (let [vue (vim.lsp.get_client_by_id ctx.client_id)
            [[id command payload]] result]
        (vtsls:exec_cmd
          {:title "vue_request_forward"
           :command "typescript.tsserverRequest"
           :arguments [command payload]}
          {:bufnr ctx.bufnr}
          (fn [_ r]
            (let [response (and r r.body)]
              (vue:notify "tsserver/response" [[id response]]))))))))

(vim.lsp.config :vue_ls {:filetypes [:vue]
                         :root_markers ts-root-markers
                         :init_options {:vue {:hybridMode true}}
                         :settings {:vue {:complete {:casing {:tags :kebab
                                                              :props :kebab}}}}
                         :on_init (fn [client]
                                    (tset client.handlers "tsserver/request"
                                          tsserver-request-handler)
                                    ;; vtsls is the sole authority for nav/hover on .vue (it attaches
                                    ;; directly and answers those). Keep them disabled on vue_ls so
                                    ;; grr/gra/gd don't double-answer. Completion/inlay/signatureHelp
                                    ;; stay ON — they route through the bridge above.
                                    (each [_ cap (ipairs [:renameProvider
                                                          :documentSymbolProvider
                                                          :referencesProvider
                                                          :definitionProvider
                                                          :implementationProvider
                                                          :typeDefinitionProvider
                                                          :hoverProvider])]
                                      (tset client.server_capabilities cap
                                            false)))})

;; expert (official Elixir LSP, successor to elixir_ls/Lexical/Next-LS) is
;; configured entirely by nvim-lspconfig's lsp/expert.lua: cmd {expert --stdio},
;; filetypes {elixir eelixir heex surface}, umbrella-aware root_dir. No override
;; needed — it takes no elixir_ls-style :settings (lint_on_save/use_dialyzer).
;; Install the binary with :MasonInstall expert. Note: no Dialyzer/DAP yet.

;; nvim-lspconfig ships lsp/shuck.lua (filetypes {bash sh zsh}, root_markers
;; {.shuck.toml .git}) which Neovim 0.11 auto-loads. Override ONLY :cmd to pass a
;; global --config (rubocop-style, like conform); do NOT set :filetypes here or it
;; narrows {bash sh zsh} → drops zsh. Project-local .shuck.toml still layers on top.
(vim.lsp.config :shuck
                {:cmd ["shuck" "server" "--config"
                       (.. (vim.fn.stdpath :config) "/formatters/shuck.toml")]})

(vim.lsp.config :cssls
                ;; Dropped :vue — cssls misparsed <script> blocks into junk document
                ;; symbols. vue_ls handles <style> blocks itself in non-hybrid mode.
                {:filetypes [:css :scss :less]
                 :settings {:css {:validate true}
                            :scss {:validate true}
                            :less {:validate true}}})

(vim.lsp.config :jsonls
                {:settings {:json {:schemas ((. (require :schemastore) :json
                                                :schemas))
                                   :validate {:enable true}}}})

(vim.lsp.config :kcl_lsp {:cmd [(vim.fn.expand "~/.local/bin/kcl-language-server")
                                :server
                                :-s]
                          :filetypes [:kcl]
                          :root_markers [:.git]
                          :single_file_support true})

;; PlatformIO (embedded C/C++). platformio.ini is the project root: rooting on it
;; anchors clangd at the PlatformIO project even inside a monorepo where .git
;; lives higher up. clangd reads compile_commands.json — regenerate it after
;; adding libs/sources with `pio run -t compiledb`. --query-driver whitelists the
;; PlatformIO-bundled toolchains (~/.platformio/packages/toolchain-*/bin/*-gcc)
;; so clangd can extract their system includes + target arch; without it those
;; are dropped and every framework header shows as unresolved. GCC-only flags
;; clangd rejects are stripped via a project-root .clangd (Remove:), not here.
(vim.lsp.config :clangd
                {:cmd ["clangd"
                       (.. "--query-driver="
                           (vim.fn.expand "~/.platformio/packages/toolchain-*/bin/*-gcc")
                           ",/usr/bin/*")]
                 :filetypes [:c :cpp :objc :objcpp :cuda]
                 ;; No :.git fallback on purpose: clangd should attach ONLY inside
                 ;; PlatformIO projects (or where a compile db / .clangd already
                 ;; exists), never for stray .cpp files in an unrelated git repo.
                 :root_markers [:platformio.ini
                                :compile_commands.json
                                :.clangd]})

;; --- LSP keymap migration → Neovim 0.11 native gr* defaults ---
;; Old custom keys now noop and notify the native replacement, to retrain
;; muscle memory. (Definition has no gr* default, so gd stays functional below.)
(local lsp-nudges {:<leader>ca "gra  (code action)"
                   :gD "grt  (go to definition)"
                   :gR "grr  (references)"})

(each [lhs target (pairs lsp-nudges)]
  (vim.keymap.set :n lhs
                  (fn []
                    (vim.notify (.. "Deprecated keymap — use " target)
                                vim.log.levels.WARN {:title "LSP keymap moved"}))
                  {:desc (.. "moved -> " target) :silent true}))

;; grt natively does type_definition; remap it to go-to-definition instead,
;; which is template-aware in Vue (jumps to component files). No bare custom gd.
;; grt jumps straight to the first result; grT keeps the full quickfix list.
(fn goto-definition-first []
  (vim.lsp.buf.definition {:on_list (fn [o]
                                      (let [it (. o.items 1)]
                                        (when it
                                          (vim.fn.setqflist {} " "
                                                            {:title o.title
                                                             :items [it]})
                                          (vim.cmd :cfirst))))}))

(vim.keymap.set :n :grt goto-definition-first
                {:desc "Go to definition (first)"})

(vim.keymap.set :n :grT vim.lsp.buf.definition
                {:desc "Go to definition (list)"})

;; grs: document-symbols picker lives on onoma.nvim's spec now
;; (fnl/plugins/onoma.fnl → Snacks.picker.get_symbols).

;; --- Native replacement for LazyVim's nvim-lspconfig config layer ---
;; LazyVim's lsp/init.lua config fn is disabled in lua/plugins/lsp.lua. The only
;; behaviours of it that were actually live here were diagnostic styling and
;; inlay-hint enabling; its keymaps were all shadowed by our own. Reproduce the
;; meaningful parts natively so server setup stays 100% in this file.

;; Diagnostic styling (was the sole real contribution of LazyVim's LSP opts).
(vim.diagnostic.config {:underline true
                        :update_in_insert false
                        :severity_sort true
                        :virtual_text false
                        :signs {:text {vim.diagnostic.severity.ERROR " "
                                       vim.diagnostic.severity.WARN " "
                                       vim.diagnostic.severity.HINT " "
                                       vim.diagnostic.severity.INFO " "}}})

;; Enable inlay hints on attach. .vue is no longer excluded: the tsserver/request
;; bridge above lets vue_ls resolve hints through vtsls, so they work in SFCs now.
(vim.api.nvim_create_autocmd :LspAttach
                             {:callback (fn [ev]
                                          (let [client (vim.lsp.get_client_by_id ev.data.client_id)
                                                buf ev.buf]
                                            (when (and client
                                                       (client:supports_method :textDocument/inlayHint)
                                                       (= (. vim.bo buf :buftype) ""))
                                              (vim.lsp.inlay_hint.enable true {:bufnr buf}))))})

;; Keymaps that were declared in lua/plugins/lsp.lua via LazyVim's keys spec but
;; never actually mapped (the spec path was broken). Define them natively.
(vim.keymap.set :n :<leader>cx
                (fn [] ((. (require :utils.files) :smart_references)))
                {:desc "Smart References"})

(vim.keymap.set :n :<leader>cL "<cmd>LspInfo<cr>"
                {:desc "LSP Info"})

