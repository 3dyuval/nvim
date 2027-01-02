(local {: root-markers} (require :lsp.typescript))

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
                         :root_markers root-markers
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
