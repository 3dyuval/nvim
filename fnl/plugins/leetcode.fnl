[
 {1 "kawre/leetcode.nvim"
  :cmd "Leet"
  :dependencies ["nvim-lua/plenary.nvim" "MunifTanjim/nui.nvim"]
  :init (fn []
          (let [cookie (os.getenv "LEETCODE_COOKIE")]
            (when (and cookie (> (length cookie) 0))
              (let [dst-dir (.. (vim.fn.stdpath "cache") "/leetcode")
                    dst (.. dst-dir "/cookie")]
                (vim.fn.mkdir dst-dir "p")
                (vim.fn.writefile [cookie] dst)))))
  :opts {:lang "typescript"
  :image_support false ;;doesn't support kitty protocol
         :picker {:provider "snacks-picker"}}
         }]
