(local map vim.keymap.set)
(local test (require :workspace.test))

(map :n :<leader>rk (. (require :utils.editor) :reload_keymaps) {:desc "Reload keymaps"})

(map :n :<leader>rl "<Cmd>Leet run<CR>" {:desc "Leet run (test)"})

(map :n :<leader>rb
      (fn []
        (let [file (vim.fn.expand "%:p")]
          (if (file:match "%.md$")
              (test.run_vitest nil)
              (let [name (test.export_name)]
                (when (not name)
                  (vim.notify "No enclosing exported function, running whole file"
                              vim.log.levels.WARN))
                (test.run_vitest name)))))
      {:desc "Vitest (function under cursor / md test sibling)"})

(map :n :<leader>rB (fn [] (test.run_vitest nil))
      {:desc "Vitest (whole file)"})

(map :n :<leader>rq test.run_vitest_qf
      {:desc "Vitest -> quickfix (current file)"})

(fn show-shortcuts []
  ((. (require :which-key) :show) {:global false}))

(fn buffer-has-local-maps? []
  (let [buf (vim.api.nvim_get_current_buf)]
    (or (> (length (vim.api.nvim_buf_get_keymap buf :n)) 0)
        (> (length (vim.api.nvim_buf_get_keymap buf :x)) 0)
        (> (length (vim.api.nvim_buf_get_keymap buf :v)) 0)
        (> (length (vim.api.nvim_buf_get_keymap buf :i)) 0))))

(map :n :<leader>?
      show-shortcuts
      {:desc "Which-key: this buffer's keymaps"})

(map :n :?
      (fn []
        (if (buffer-has-local-maps?)
            (show-shortcuts)
            (vim.api.nvim_feedkeys :? :n false)))
      {:desc "Shortcuts / search backward"})

(map :n :<leader>gn
      (fn [] (vim.cmd (.. "Neogit kind=vsplit cwd=" (vim.fn.expand "%:p:h"))))
      {:desc "Neogit (side)"})

(map :n :<leader>gc
      ":Neogit commit<CR>"
      {:desc "Neogit commit"})

(map :n :<leader>gl "<Cmd>DiffBandit log<CR>"
      {:desc "DiffBandit log"})


(map :n :<leader>gs ":Gitsigns stage_hunk<CR>"
      {:desc "Stage hunk (Gitsigns)"})

(fn reset-hunk-head [range?]
  (let [gs (require :gitsigns)
        rng (when range? [(vim.fn.line ".") (vim.fn.line "v")])]
    (gs.change_base "HEAD" false
      (fn []
        (gs.reset_hunk rng nil
          (fn [] (gs.change_base nil false)))))))

(map :n :<leader>gx (fn [] (reset-hunk-head false))
      {:desc "Reset hunk (incl. staged)"})
(map :x :<leader>gx (fn [] (reset-hunk-head true))
      {:desc "Reset hunk (incl. staged)"})

(map :n :P (fn [] ((. (require :hover) :open)))
                   {:desc "Hover"})

(map :n :<C-S-P> (fn [] ((. (require :workspace.ts-expand) :step)))
      {:desc "Expand TS type one level deeper"})

;; LazyVim's <leader>cf omits lsp_format, so filetypes with only an LSP formatter
;; (e.g. json) report "No formatter available"; force the LSP fallback.
(map [:n :x] :<leader>cf
      (fn [] ((. (require :conform) :format) {:lsp_format :fallback}))
      {:desc "Format"})
