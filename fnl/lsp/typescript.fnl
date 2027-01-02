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
(local root-markers [:tsconfig.json :jsconfig.json :package.json :.git])

(vim.lsp.config :vtsls
                ;; vtsls is the TS companion for vue_ls's hybrid mode (mandatory since
                ;; Volar 3.0 removed takeover mode). It attaches to .vue and loads
                ;; @vue/typescript-plugin so vue_ls can forward tsserver requests to it.
                {:root_markers root-markers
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

{: root-markers}
