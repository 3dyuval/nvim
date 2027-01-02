(local {: register} (require :config.keymaps.register))

(register "<leader>h"
  {:group "History"
   :s {:cmd (fn [] (Snacks.picker.git_log_file)) :desc "Git log (current file)"}
   :l {:cmd (fn [] (Snacks.picker.git_log))      :desc "Git log"}
   :u {:cmd "<Cmd>undolist<CR>"                  :desc "View undo list"}})
