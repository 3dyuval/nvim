(local base "Checkmate ")

(fn register-checkmate [bufnr prefix node]
  (each [key tail (pairs node)]
    (let [lhs (.. prefix key)]
      (if (= (type tail) :string)
          (vim.keymap.set :n lhs (.. "<Cmd>" base tail "<CR>")
                          {:buffer bufnr :silent true :desc (.. base tail)})
          ;; {:fn :desc} leaf: run a lua fn instead of an Ex command
          (and (= (type tail) :table) tail.fn)
          (vim.keymap.set :n lhs tail.fn {:buffer bufnr :desc tail.desc})
          (register-checkmate bufnr lhs tail)))))

;; <leader>t<CR>: check the todo under the cursor; on a plain line, create one.
(fn smart-check-or-create []
  (let [cm (require :checkmate)]
    (if (cm.get_todo) (cm.check) (cm.create))))

;; <C-S-CR>: toggle the todo under the cursor; on a plain line, create a checked one.
(fn toggle-or-create-checked []
  (let [cm (require :checkmate)]
    (if (cm.get_todo) (cm.toggle) (cm.create {:target_state :checked}))))

(local tree
  {:<C-S-CR> {:fn toggle-or-create-checked
              :desc "Toggle todo (create checked if none)"}
   :<leader>t {:<CR> {:fn smart-check-or-create
                      :desc "Check todo (create if none)"}
               :y "check"
               :x "uncheck"
               :c "archive"
               :l "lint"
               "=" "cycle_next"
               "-" "cycle_previous"
               :X "remove_all_metadata"
               "]" "metadata jump_next"
               "[" "metadata jump_previous"
               :v "metadata select_value"}})

(fn register-links [bufnr]
  (vim.keymap.set :n :<leader>tl :gliw
                  {:buffer bufnr :desc "Add link to word"})
  (vim.keymap.set :v :<leader>tl :gl
                  {:buffer bufnr :desc "Add link (visual)"}))

(local group (vim.api.nvim_create_augroup :checkmate_keymaps {:clear true}))

(vim.api.nvim_create_autocmd :FileType
  {:pattern :markdown
   :group group
   :callback (fn [ev] (register-checkmate ev.buf "" tree))})

;; Links span the wider text filetypes markdown.nvim loads on, not just markdown.
(vim.api.nvim_create_autocmd :FileType
  {:pattern [:markdown :text :feature :gitcommit]
   :group group
   :callback (fn [ev] (register-links ev.buf))})
