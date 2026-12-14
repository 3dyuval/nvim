(local lset vim.keymap.set)

(lset :n :<leader>rk (. (require :utils.editor) :reload_keymaps) {:desc "Reload keymaps"})

(fn export-name []
  (let [(ok node) (pcall vim.treesitter.get_node)]
    (when (and ok node)
      (var n node)
      (while (and (n:parent) (not= (: (n:parent) :type) :program))
        (set n (n:parent)))
      (let [decl (if (= (n:type) :export_statement)
                     (. (n:field :declaration) 1)
                     n)
            target (when decl
                     (if (= (decl:type) :lexical_declaration)
                         (decl:named_child 0)
                         decl))
            name-node (when target (. (target:field :name) 1))]
        (when name-node
          (vim.treesitter.get_node_text name-node 0))))))

(fn run-bun-test [name]
  (let [file (vim.fn.expand "%:p")
        test-file (if (file:match "%.test%.")
                      file
                      (.. (vim.fn.fnamemodify file ":r") ".test."
                          (vim.fn.fnamemodify file ":e")))
        root (or (vim.fs.root file [:bunfig.toml :package.json]) (vim.fn.getcwd))
        cmd (if name [:bun :test test-file :-t name] [:bun :test test-file])]
    (vim.cmd :split)
    (vim.cmd :enew)
    (vim.fn.jobstart cmd {:term true :cwd root})
    (let [buf (vim.api.nvim_get_current_buf)
          label (.. "bun test " (vim.fn.fnamemodify test-file ":t")
                    (if name (.. " -t " name) ""))]
      (each [_ b (ipairs (vim.api.nvim_list_bufs))]
        (when (and (not= b buf)
                   (= (vim.fn.fnamemodify (vim.api.nvim_buf_get_name b) ":t") label))
          (vim.api.nvim_buf_delete b {:force true})))
      (pcall vim.api.nvim_buf_set_name buf label))))

(lset :n :<leader>rb
      (fn []
        (let [name (export-name)]
          (when (not name)
            (vim.notify "No enclosing exported function, running whole file"
                        vim.log.levels.WARN))
          (run-bun-test name)))
      {:desc "Bun test (function under cursor)"})

(lset :n :<leader>rB (fn [] (run-bun-test nil))
      {:desc "Bun test (whole file)"})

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

(lset :n :<C-S-P> (fn [] ((. (require :workspace.ts-expand) :step)))
      {:desc "Expand TS type one level deeper"})

;; LazyVim's <leader>cf omits lsp_format, so filetypes with only an LSP formatter
;; (e.g. json) report "No formatter available"; force the LSP fallback.
(lset [:n :x] :<leader>cf
      (fn [] ((. (require :conform) :format) {:lsp_format :fallback}))
      {:desc "Format"})
