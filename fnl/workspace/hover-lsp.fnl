(local method "textDocument/hover")

(fn hover-params [bufnr [row col]]
  (fn [client]
    (let [line (or (. (vim.api.nvim_buf_get_lines bufnr (- row 1) row false) 1) "")
          character (vim.str_utfindex line client.offset_encoding
                                      (math.min col (length line)))]
      {:textDocument {:uri (vim.uri_from_bufnr bufnr)}
       :position {:line (- row 1) : character}})))

(fn response-lines [{: err : result}]
  (if err [(.. "Error: " (or err.message (vim.inspect err)))]
      (and result result.contents)
      (vim.lsp.util.convert_input_to_markdown_lines result.contents)
      []))

(fn client-name [id]
  (let [client (vim.lsp.get_client_by_id id)]
    (if client client.name (tostring id))))

(fn join-sections [sections]
  (let [lines []]
    (each [i {: name :lines section} (ipairs sections)]
      (when (> i 1)
        (vim.list_extend lines ["" "---"]))
      (when (> (length sections) 1)
        (table.insert lines (.. "**" name "**")))
      (vim.list_extend lines section))
    lines))

(fn enabled [bufnr]
  (not= nil (next (vim.lsp.get_clients {: bufnr : method}))))

(fn execute [{: bufnr : pos} done]
  (vim.lsp.buf_request_all
    bufnr method (hover-params bufnr pos)
    (fn [responses]
      (let [sections []]
        (each [id response (pairs responses)]
          (let [lines (response-lines response)]
            (when (> (length lines) 0)
              (table.insert sections {:name (client-name id) : lines}))))
        (table.sort sections #(< $1.name $2.name))
        (if (> (length sections) 0)
            (done {:lines (join-sections sections) :filetype :markdown})
            (done))))))

{:name "LSP" :priority 1000 : enabled : execute}
