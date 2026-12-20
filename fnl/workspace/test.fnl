;; Test-file resolution and vitest runners. Keymaps live in config/keymaps;
;; this is the logic they call.
(local M {})

(fn export-name []
  "Treesitter: name of the enclosing top-level declaration, or nil."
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

(set M.export_name export-name)

(fn find-test-sibling [md-file]
  "Hand-written test sibling that imports the .otter.ts module.
  Prefer .test-d.ts, fall back to .test.ts."
  (let [dir (vim.fn.fnamemodify md-file ":h")
        base (vim.fn.fnamemodify md-file ":t:r")
        d (.. dir "/" base ".test-d.ts")
        r (.. dir "/" base ".test.ts")]
    (if (= (vim.fn.filereadable d) 1) d
        (= (vim.fn.filereadable r) 1) r
        nil)))

(fn sync-otter [md-file]
  "Flush otter's generated <base>.otter.ts to disk so the test file's import
  resolves against current fence content."
  (let [(ok otter-keeper) (pcall require :otter.keeper)]
    (when ok
      (pcall otter-keeper.sync_raft (vim.api.nvim_get_current_buf))))
  (let [dir (vim.fn.fnamemodify md-file ":h")
        base (vim.fn.fnamemodify md-file ":t:r")
        otter-ts (.. dir "/" base ".otter.ts")
        buf (vim.fn.bufnr otter-ts)]
    (when (and (> buf -1) (vim.api.nvim_buf_is_loaded buf))
      (pcall vim.api.nvim_buf_call buf
             (fn [] (vim.cmd "silent! write!"))))))

(fn resolve-test-file [file]
  "md -> sync otter, find sibling test file.
  .otter.ts -> find sibling test file (it's a build artifact, not a source).
  test file -> itself. other .ts -> same-dir .test.<ext>."
  (if (file:match "%.md$")
      (do (sync-otter file) (find-test-sibling file))
      (file:match "%.otter%.ts$")
      (let [dir (vim.fn.fnamemodify file ":h")
            base (-> file (vim.fn.fnamemodify ":t:r") (vim.fn.fnamemodify ":r"))]
        (find-test-sibling (.. dir "/" base ".md")))
      (or (file:match "%.test%.") (file:match "%.test%-d%."))
      file
      (.. (vim.fn.fnamemodify file ":r") ".test."
          (vim.fn.fnamemodify file ":e"))))

(set M.resolve_test_file resolve-test-file)

(fn M.run_vitest [name]
  "Run vitest in a terminal split for the current file's test target."
  (let [file (vim.fn.expand "%:p")
        is-md (file:match "%.md$")
        test-file (resolve-test-file file)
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

(fn M.run_vitest_qf []
  "Run vitest for the current file; populate the quickfix via JSON reporter."
  (let [file (vim.fn.expand "%:p")
        test-file (resolve-test-file file)]
    (if (not test-file)
        (vim.notify "No test sibling for this file" vim.log.levels.WARN)
        ((. (require :workspace.pkg-scripts) :file-to-qf) test-file))))

M
