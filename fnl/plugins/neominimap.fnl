;; Git hunk signs in the minimap: neominimap renders them with the derived
;; NeominimapGit{Add,Change,Delete}Sign highlight groups, but the colorscheme
;; leaves those empty (the signs end up invisible). Link them to the populated
;; GitSigns* groups, and re-link on ColorScheme so a theme switch can't clear
;; them again.
(fn link-git-hl []
  (each [_ t (ipairs ["Add" "Change" "Delete"])]
    (vim.api.nvim_set_hl 0 (.. "NeominimapGit" t "Sign")
                         {:link (.. "GitSigns" t)})))

{1 "Isrothy/neominimap.nvim"
 :version "v3.*.*"
 :lazy false
 :init (fn []
         (set vim.opt.wrap false)
         (set vim.opt.sidescrolloff 36)
         (set vim.g.neominimap {:auto_enable true
                                :layout "float"
                                :float {:minimap_width 10
                                        :max_minimap_height 12
                                        :window_border "rounded"
                                        :margin {:right 1 :top 1}}})
         (link-git-hl)
         (vim.api.nvim_create_autocmd "ColorScheme"
                                      {:desc "Re-link neominimap git signs to GitSigns colors"
                                       :callback link-git-hl}))}
