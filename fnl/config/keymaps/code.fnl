(local {: register} (require :config.keymaps.register))
(local code (require :utils.code))
(local editor (require :utils.editor))
(local files (require :utils.files))

(register "<leader>c"
  {:group "Code"
   :O {:cmd code.organize_imports_and_fix  :desc "Organize Imports + Fix All Diagnostics"}
   :i {:cmd code.add_missing_imports            :desc "Add missing imports"}
   :I {:cmd code.add_missing_and_remove_unused  :desc "Add missing + remove unused imports"}
   :u {:cmd code.remove_unused_imports     :desc "Remove unused imports"}
   :F {:cmd code.fix_all                   :desc "Fix all diagnostics"}
   :V {:cmd code.select_ts_version         :desc "Select TS workspace version"}
   :x {:cmd files.smart_references         :desc "Smart References"}
   :L {:cmd "<Cmd>LspInfo<CR>"             :desc "LSP Info"}})

;; TS checks live on grT/grG in TS/JS buffers only; elsewhere grT stays LSP
;; go-to-definition (list).
(local ts-check-group (vim.api.nvim_create_augroup :ts_check_keymaps {:clear true}))
(vim.api.nvim_create_autocmd :FileType
  {:pattern [:typescript :typescriptreact :javascript :javascriptreact :vue]
   :group ts-check-group
   :callback (fn [ev]
               (vim.keymap.set :n :grT editor.typescript_check
                               {:buffer ev.buf :desc "TypeScript check (tsc)"})
               (vim.keymap.set :n :grG editor.typescript_check_go
                               {:buffer ev.buf :desc "TypeScript check (tsgo)"}))})
