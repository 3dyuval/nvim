;; This `config` replaces LazyVim's nvim-lspconfig config fn (lazy.nvim keeps
;; only the last `config` per plugin), so its formatter registration, keymaps,
;; diagnostics, inlay-hint and codelens setup never runs. Servers, diagnostics
;; and inlay hints live in fnl/lsp/; keymaps in fnl/config/keymaps/lsp.fnl.
{1 "neovim/nvim-lspconfig"
 :dependencies ["b0o/schemastore.nvim"]
 :config (fn [] (require :lsp.setup) nil)}
