(vim.lsp.config :lua_ls
                {:settings {:Lua {:runtime {:version :LuaJIT}
                                  :diagnostics {:globals [:vim]}
                                  :workspace {:checkThirdParty false}
                                  :hint {:arrayIndex :Disable}
                                  :telemetry {:enable false}}}})

;; expert (official Elixir LSP, successor to elixir_ls/Lexical/Next-LS) is
;; configured entirely by nvim-lspconfig's lsp/expert.lua: cmd {expert --stdio},
;; filetypes {elixir eelixir heex surface}, umbrella-aware root_dir. No override
;; needed — it takes no elixir_ls-style :settings (lint_on_save/use_dialyzer).
;; Install the binary with :MasonInstall expert. Note: no Dialyzer/DAP yet.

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
