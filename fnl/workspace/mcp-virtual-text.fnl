;; Jump between nvim-mcp virtual-text annotations. The MCP server
;; (uvx nvim-mcp, add_virtual_text tool) writes every annotation as an
;; extmark in a single dedicated namespace, 'mcp_virtual_text' (see the
;; plugin's lua.py VIRTUAL_TEXT block). We read that namespace and move the
;; cursor between marks. This is NOT LSP diagnostics (those are ]d / [d).

(local M {})

(fn mark-rows []
  "Sorted, de-duplicated 0-indexed rows of every mcp_virtual_text extmark in
  the current buffer. create_namespace is idempotent — returns the existing id."
  (let [ns (vim.api.nvim_create_namespace :mcp_virtual_text)
        buf (vim.api.nvim_get_current_buf)
        marks (vim.api.nvim_buf_get_extmarks buf ns 0 -1 {})
        seen {}
        rows []]
    (each [_ m (ipairs marks)]
      (let [r (. m 2)]
        (when (not (. seen r))
          (tset seen r true)
          (table.insert rows r))))
    (table.sort rows)
    rows))

(fn jump [dir]
  "In-buffer hop to the next/prev mark row, wrapping at the ends."
  (let [rows (mark-rows)]
    (when (> (length rows) 0)
      (let [cur (- (vim.fn.line ".") 1)]
        (var target nil)
        (if (= dir :next)
            (each [_ r (ipairs rows)]
              (when (and (> r cur) (= target nil))
                (set target r)))
            (each [_ r (ipairs rows)]
              (when (< r cur)
                (set target r))))
        ;; wrap: next past the last mark -> first; prev before the first -> last
        (when (= target nil)
          (set target (if (= dir :next) (. rows 1) (. rows (length rows)))))
        (vim.api.nvim_win_set_cursor 0 [(+ target 1) 0])))))

(fn chunks->text [chunks]
  "Join the text parts of an extmark virt_text / virt_line chunk list."
  (let [parts []]
    (each [_ c (ipairs chunks)]
      (table.insert parts (. c 1)))
    (table.concat parts)))

(fn mark-text [details]
  "Annotation text for a mark, whether stored as inline virt_text or as a
  virt_lines block below the line."
  (if (and details.virt_text (. details.virt_text 1))
      (chunks->text details.virt_text)
      (and details.virt_lines (. details.virt_lines 1))
      (chunks->text (. details.virt_lines 1))
      "mcp virtual text"))

(fn all-mark-items []
  "Quickfix items for every mcp_virtual_text extmark across all loaded, named
  buffers — column-accurate, with the annotation text as the entry message."
  (let [ns (vim.api.nvim_create_namespace :mcp_virtual_text)
        items []]
    (each [_ buf (ipairs (vim.api.nvim_list_bufs))]
      (when (and (vim.api.nvim_buf_is_loaded buf)
                 (not= (vim.api.nvim_buf_get_name buf) ""))
        (let [marks (vim.api.nvim_buf_get_extmarks buf ns 0 -1 {:details true})]
          (each [_ m (ipairs marks)]
            (table.insert items
              {:bufnr buf
               :lnum (+ (. m 2) 1)
               :col (+ (. m 3) 1)
               :text (mark-text (. m 4))})))))
    items))

(fn M.next [] (jump :next))
(fn M.prev [] (jump :prev))

(fn M.qf []
  "Populate the quickfix list with all mcp virtual-text marks (cross-buffer)
  and open it. Then ]q / [q / :cnext navigate them natively."
  (let [items (all-mark-items)]
    (if (= (length items) 0)
        (vim.notify "No MCP virtual text marks" vim.log.levels.INFO)
        (do
          (vim.fn.setqflist [] " " {:title "MCP virtual text" :items items})
          (vim.cmd "copen")))))

M
