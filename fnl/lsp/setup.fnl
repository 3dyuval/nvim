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
                 :vtsls
                 :vue_ls
                 :expert
                 :cssls
                 :html
                 :emmet_language_server
                 :jsonls
                 :fennel_ls])

(require :lsp.typescript)
(require :lsp.vue)
(require :lsp.servers)

;; --- Native replacement for LazyVim's nvim-lspconfig config layer ---
;; LazyVim's lsp/init.lua config fn is disabled in lua/plugins/lsp.lua. The only
;; behaviours of it that were actually live here were diagnostic styling and
;; inlay-hint enabling; its keymaps were all shadowed by our own. Reproduce the
;; meaningful parts natively.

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
;; bridge in lsp/vue.fnl lets vue_ls resolve hints through vtsls, so they work in SFCs now.
(vim.api.nvim_create_autocmd :LspAttach
                             {:callback (fn [ev]
                                          (let [client (vim.lsp.get_client_by_id ev.data.client_id)
                                                buf ev.buf]
                                            (when (and client
                                                       (client:supports_method :textDocument/inlayHint)
                                                       (= (. vim.bo buf :buftype) ""))
                                              (vim.lsp.inlay_hint.enable true {:bufnr buf}))))})
