(local lset vim.keymap.set)

(lset :n :<leader>rk (. (require :utils.editor) :reload_keymaps) {:desc "Reload keymaps"})

(lset :n :<leader>rb
      (fn []
        (let [file (vim.fn.expand "%:p")
              test-file (file:gsub "(%.[^.]+)$" ".test%1")]
          (vim.cmd (.. "split | terminal bun test " test-file))))
      {:desc "Bun test (current file)"})

(lset :n :<leader>st ":ScratchIssues <CR>"
      {:desc "Scratch: All Issues"})

(lset :n :<leader>?
      (fn [] ((. (require :which-key) :show) {:global false}))
      {:desc "Which-key: this buffer's keymaps"})

(lset :n :<leader>gG ":DiffviewGraph<CR>"
      {:desc "Diffview graph"})

(lset :n :<leader>gn
      (fn [] (vim.cmd (.. "Neogit kind=vsplit cwd=" (vim.fn.expand "%:p:h"))))
      {:desc "Neogit (side)"})

(lset :n :<leader>gc
      ":Neogit commit<CR>"
      {:desc "Neogit commit"})

(lset :n :<leader>gl
      (fn [] (vim.cmd "Neogit log a"))
      {:desc "Neogit log"})


(lset :n :<leader>gs ":Gitsigns stage_hunk<CR>"
      {:desc "Stage hunk (Gitsigns)"})

(fn reset-hunk-head [range?]
  (let [gs (require :gitsigns)
        rng (when range? [(vim.fn.line ".") (vim.fn.line "v")])]
    (gs.change_base "HEAD" false
      (fn []
        (gs.reset_hunk rng nil
          (fn [] (gs.change_base nil false)))))))

(lset :n :<leader>gx (fn [] (reset-hunk-head false))
      {:desc "Reset hunk (incl. staged)"})
(lset :x :<leader>gx (fn [] (reset-hunk-head true))
      {:desc "Reset hunk (incl. staged)"})

(lset :n :<leader>gh (fn [] (vim.cmd "DiffviewFileHistory ."))
      {:desc "Diffview repo log"})
(lset :n :P (fn [] ((. (require :hover) :open)))
                   {:desc "Hover"})

;; LazyVim's <leader>cf omits lsp_format, so filetypes with only an LSP formatter
;; (e.g. json) report "No formatter available"; force the LSP fallback.
(lset [:n :x] :<leader>cf
      (fn [] ((. (require :conform) :format) {:lsp_format :fallback}))
      {:desc "Format"})
