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

(fn ts-fence-open? [line]
  (or (line:match "^```%s*[Tt][Ss]%s*$")
      (line:match "^```%s*[Tt]ypescript%s*$")))

(fn extract-md-ts-blocks [buf]
  (let [lines (vim.api.nvim_buf_get_lines buf 0 -1 false)
        blocks []]
    (var in-ts false)
    (var current nil)
    (var start-line nil)
    (each [i line (ipairs lines)]
      (if (and in-ts (line:match "^```%s*$"))
          (do (table.insert blocks {:body (table.concat current "\n")
                                    :start start-line
                                    :end-line i})
              (set in-ts false)
              (set current nil)
              (set start-line nil))
          in-ts
          (table.insert current line)
          (ts-fence-open? line)
          (do (set in-ts true)
              (set current [])
              (set start-line i))))
    blocks))

;; Concatenate every ts fence into a plain importable module.
;; Build artifact — tests import from this, tests are not in this.
(fn write-extracted-module [md-file blocks]
  (let [dir (vim.fn.fnamemodify md-file ":h")
        base (vim.fn.fnamemodify md-file ":t:r")
        out (.. dir "/." base ".extracted.ts")
        parts []]
    (each [_ blk (ipairs blocks)]
      (table.insert parts blk.body))
    (vim.fn.writefile (vim.split (table.concat parts "\n\n") "\n") out)
    out))

;; Find the hand-written test sibling that imports the extracted module.
;; Prefer .test-d.ts (type tests), fall back to .test.ts (runtime).
(fn find-test-sibling [md-file]
  (let [dir (vim.fn.fnamemodify md-file ":h")
        base (vim.fn.fnamemodify md-file ":t:r")
        d (.. dir "/" base ".test-d.ts")
        r (.. dir "/" base ".test.ts")]
    (if (= (vim.fn.filereadable d) 1) d
        (= (vim.fn.filereadable r) 1) r
        nil)))

(fn run-vitest [name]
  (let [file (vim.fn.expand "%:p")
        is-md (file:match "%.md$")
        md-blocks (when is-md (extract-md-ts-blocks (vim.api.nvim_get_current_buf)))
        test-file (if is-md
                      (do
                        (when (and md-blocks (> (length md-blocks) 0))
                          (write-extracted-module file md-blocks))
                        (find-test-sibling file))
                      (if (file:match "%.test%.")
                          file
                          (.. (vim.fn.fnamemodify file ":r") ".test."
                              (vim.fn.fnamemodify file ":e"))))
        root (or (vim.fs.root file [:bunfig.toml :package.json]) (vim.fn.getcwd))]
    (if (and is-md (not test-file))
        (vim.notify "No .test-d.ts or .test.ts sibling for this md" vim.log.levels.WARN)
        (let [cmd (if name [:bunx :vitest :run test-file :-t name]
                           [:bunx :vitest :run test-file])]
          (vim.cmd :split)
          (vim.cmd :enew)
          (vim.fn.jobstart cmd {:term true :cwd root})
          (let [buf (vim.api.nvim_get_current_buf)
                label (.. "vitest " (vim.fn.fnamemodify test-file ":t")
                          (if name (.. " -t " name) ""))]
            (each [_ b (ipairs (vim.api.nvim_list_bufs))]
              (when (and (not= b buf)
                         (= (vim.fn.fnamemodify (vim.api.nvim_buf_get_name b) ":t") label))
                (vim.api.nvim_buf_delete b {:force true})))
            (pcall vim.api.nvim_buf_set_name buf label))))))

;; Keep the md's extracted module in sync on save.
(vim.api.nvim_create_autocmd :BufWritePost
  {:pattern "*.md"
   :callback (fn [args]
               (let [buf args.buf
                     file (vim.api.nvim_buf_get_name buf)
                     blocks (extract-md-ts-blocks buf)]
                 (when (> (length blocks) 0)
                   (write-extracted-module file blocks))))})

(lset :n :<leader>rb
      (fn []
        (let [file (vim.fn.expand "%:p")]
          (if (file:match "%.md$")
              (run-vitest nil)
              (let [name (export-name)]
                (when (not name)
                  (vim.notify "No enclosing exported function, running whole file"
                              vim.log.levels.WARN))
                (run-vitest name)))))
      {:desc "Vitest (function under cursor / md test sibling)"})

(lset :n :<leader>rB (fn [] (run-vitest nil))
      {:desc "Vitest (whole file)"})

(fn resolve-test-file [file]
  (if (file:match "%.md$")
      (let [blocks (extract-md-ts-blocks (vim.api.nvim_get_current_buf))]
        (when (> (length blocks) 0) (write-extracted-module file blocks))
        (find-test-sibling file))
      (if (file:match "%.test%.")
          file
          (.. (vim.fn.fnamemodify file ":r") ".test."
              (vim.fn.fnamemodify file ":e")))))

(lset :n :<leader>rq
      (fn []
        (let [file (vim.fn.expand "%:p")
              test-file (resolve-test-file file)]
          (if (not test-file)
              (vim.notify "No test sibling for this file" vim.log.levels.WARN)
              ((. (require :workspace.pkg-scripts) :file-to-qf) test-file))))
      {:desc "Vitest -> quickfix (current file)"})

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
