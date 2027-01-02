(local {: register} (require :config.keymaps.register))
(local git (require :utils.git))
(local lset vim.keymap.set)

(fn gitsigns [name ...]
  (let [args [...]]
    (fn [] ((. (require :gitsigns) name) (unpack args)))))

(register "<leader>g"
  {:I {:cmd "<Cmd>AiCommit<CR>"            :desc "AI commit popup"}
   :d {:cmd "<Cmd>DiffviewOpen<CR>"        :desc "Diff view open"}
   :f {:cmd "<Cmd>DiffviewFileHistory<CR>" :desc "File history"}
   :F {:cmd ":DiffviewFileHistory % --base=LOCAL"
       :desc "File history (working tree on right)"}
   :z {:cmd git.lazygit_root               :desc "Lazygit (Root Dir)"}
   :Z {:cmd git.lazygit_cwd                :desc "Lazygit (cwd)"}
   :b {:cmd git.git_branches_picker        :desc "Git branches (all)"}
   :B {:cmd git.git_branches_file_picker   :desc "Checkout file from branch"}
   :! {:cmd (gitsigns :diffthis "~")       :desc "Diff This ~"}
   :? {:cmd (gitsigns :blame_line {:full true}) :desc "Blame Line"}})

(lset :n "]H" (gitsigns :nav_hunk :last) {:desc "Last Hunk"})
(lset :n "[H" (gitsigns :nav_hunk :first) {:desc "First Hunk"})
