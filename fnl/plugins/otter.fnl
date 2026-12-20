;; Opt-in per file via frontmatter: `extract: ts` in the md's YAML header
;; activates otter and writes an .otter.ts sibling on save. Random mds
;; (READMEs, notes) are left alone.
(fn has-extract-ts? [buf]
  (let [lines (vim.api.nvim_buf_get_lines buf 0 20 false)]
    (when (= (. lines 1) "---")
      (var found false)
      (each [i line (ipairs lines) &until found]
        (when (> i 1)
          (if (= line "---") (set found :end)
              (line:match "^extract:%s*ts%s*$") (set found true))))
      (= found true))))

[{1 "jmbuhr/otter.nvim"
  :dependencies ["nvim-treesitter/nvim-treesitter"]
  :ft "markdown"
  :opts {:buffers {:write_to_disk true}}
  :config (fn [_ opts]
            ((. (require :otter) :setup) opts)
            (vim.api.nvim_create_autocmd :FileType
              {:pattern "markdown"
               :callback (fn [ev]
                           (when (has-extract-ts? ev.buf)
                             (pcall (. (require :otter) :activate)
                                    [:typescript] true true nil)))}))}]
