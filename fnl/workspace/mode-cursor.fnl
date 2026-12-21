(set vim.o.guicursor
     (table.concat ["n-sm:block-CursorNormal"
                    "i-ci-ve:ver25-CursorInsert"
                    "v:block-CursorVisual"
                    "r-cr-o:hor20-CursorReplace"
                    "c:block-CursorCommand"]
                   ","))

(local fallback {:normal "#7aa2f7"
                 :insert "#9ece6a"
                 :visual "#bb9af7"
                 :replace "#f7768e"
                 :command "#e0af68"})

(fn apply []
  (each [mode fb (pairs fallback)]
    (let [hl (vim.api.nvim_get_hl 0 {:name (.. :lualine_a_ mode) :link false})
          name (.. :Cursor (string.upper (mode:sub 1 1)) (mode:sub 2))]
      (vim.api.nvim_set_hl 0 name {:bg (or hl.bg fb)}))))

(local mode-key {:n :Normal :i :Insert :v :Visual :V :Visual "\022" :Visual :R :Replace :c :Command :t :Insert})

(fn push [mode]
  (let [key (. mode-key (mode:sub 1 1))
        hl (and key (vim.api.nvim_get_hl 0 {:name (.. :Cursor key) :link false}))]
    (when (and hl hl.bg)
      (vim.api.nvim_ui_send (string.format "\027]12;#%06x\027\\" hl.bg)))))

(apply)

(let [group (vim.api.nvim_create_augroup :ModeCursor {:clear true})]
  (vim.api.nvim_create_autocmd :ColorScheme
    {: group :callback (fn [] (vim.schedule apply))})
  (vim.api.nvim_create_autocmd :ModeChanged
    {: group :callback (fn [] (push vim.v.event.new_mode))})
  (vim.api.nvim_create_autocmd :VimLeavePre
    {: group :callback (fn [] (vim.api.nvim_ui_send "\027]112\027\\"))})
  (vim.api.nvim_create_autocmd :User
    {: group :pattern :VeryLazy :callback (fn [] (vim.defer_fn apply 50))}))

{}
