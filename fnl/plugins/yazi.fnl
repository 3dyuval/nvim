;; yazi.nvim — nvim is home base; pop yazi open on demand, picks open as buffers.

;; terminal.fnl binds these globally to leave the terminal
(local pass-through [:<C-h> :<C-a> :<C-e> :<C-i> "\x1b[101;6u" "\x1b[97;6u"])

;; Modal like a snacks picker: focus may move to another float (prompts, help)
;; but not to a normal window while yazi is open.
(fn keep-focus [buf]
  (vim.api.nvim_create_autocmd :WinLeave
    {:buffer buf
     :callback (fn []
                 (local win (vim.api.nvim_get_current_win))
                 (vim.schedule
                   (fn []
                     (when (and (vim.api.nvim_win_is_valid win)
                                (= (vim.api.nvim_win_get_buf win) buf)
                                (= (. (vim.api.nvim_win_get_config 0) :relative) ""))
                       (vim.api.nvim_set_current_win win)))))}))

{1 "mikavilpas/yazi.nvim"
 :dependencies [{1 "nvim-lua/plenary.nvim" :lazy true}]
 :event :VeryLazy
 ;; <leader><leader> lives in fnl/config/keymaps/pickers.fnl; keep these for lazy-loading.
 :keys [{1 :<leader>- 2 "<cmd>Yazi<cr>" :mode [:n :v] :desc "Yazi at current file"}
        {1 :<leader>cw 2 "<cmd>Yazi cwd<cr>" :desc "Yazi in working dir"}]
 :opts {:open_for_directories false
        ;; dir.lua (builtin, 0.13+) owns :edit <dir>; yazi opens explicitly via
        ;; <leader>- / <leader>cw, not as the passive directory handler.
        ;; Don't move nvim's cwd when yazi closes — browsing into a subdir would
        ;; otherwise drift cwd there and throw pickers off the git root.
        :change_neovim_cwd_on_close false
        :floating_window_scaling_factor 0.9
        :keymaps {:show_help :<f1>}
        :set_keymappings_function (fn [buf _config _ctx]
                                    (vim.keymap.set :t :<Esc> :<Esc>
                                                    {:buffer buf :noremap false :desc "Pass Esc to yazi"})
                                    (vim.keymap.set :t :<C-/> :q
                                                    {:buffer buf :desc "Quit yazi"})
                                    (each [_ key (ipairs pass-through)]
                                      (vim.keymap.set :t key key {:buffer buf}))
                                    (keep-focus buf))
        ;; Use snacks.nvim (already installed) for grep-from-yazi results.
        :integrations {:grep_in_directory :snacks.picker
                       :grep_in_selected_files :snacks.picker}}}
