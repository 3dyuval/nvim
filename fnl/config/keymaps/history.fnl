(local {: register} (require :config.keymaps.register))

(register "<leader>h"
  {:group "History"
   :s {:cmd (fn [] (Snacks.picker.git_log_file)) :desc "Git log (current file)"}
   :l {:cmd (fn [] (Snacks.picker.git_log))      :desc "Git log"}
   :f {:cmd "<Cmd>DiffviewFileHistory .<CR>"     :desc "Diffview file history (all files)"}
   :u {:cmd "<Cmd>undolist<CR>"                  :desc "View undo list"}})
