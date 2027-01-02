(local icons {:prettier ""
              :biome ""
              :stylua "󰢱"
              :eslint "󰱺"})

(local config-files
       {:prettier [:.prettierrc :.prettierrc.json :.prettierrc.yml :.prettierrc.yaml
                   :.prettierrc.json5 :.prettierrc.js :.prettierrc.cjs :.prettierrc.mjs
                   :.prettierrc.toml :prettier.config.js :prettier.config.cjs
                   :prettier.config.mjs]
        :biome [:biome.json :biome.jsonc]
        :stylua [:.stylua.toml :stylua.toml]
        :eslint [:.eslintrc :.eslintrc.json :.eslintrc.js :eslint.config.js]})

(fn buffer-formatters []
  ((. (require :conform) :list_formatters) 0))

(fn find-config [name]
  (. (vim.fs.find (. config-files name)
                  {:path (vim.fn.expand "%:p:h") :upward true :limit 1})
     1))

(fn formatter-label [{: name}]
  (.. (or (. icons name) "󰉿")
      (if (or (not (. config-files name)) (find-config name))
          " "
          " 󱁽")))

(fn formatter-status []
  (table.concat (vim.tbl_map formatter-label (buffer-formatters)) " "))

(fn open-formatter-config []
  (let [formatter (. (buffer-formatters) 1)
        name (?. formatter :name)
        path (and name (. config-files name) (find-config name))]
    (if (not name) (vim.notify "No formatters available" vim.log.levels.INFO)
        path (vim.cmd.edit (vim.fn.fnameescape path))
        (vim.notify (.. "No config file found for " name) vim.log.levels.WARN))))

{1 "nvim-lualine/lualine.nvim"
 :opts (fn [_ opts]
         ;; dropbar.nvim owns the winbar
         (set opts.winbar {})
         (set opts.inactive_winbar {})
         (table.insert opts.sections.lualine_b
                       {1 formatter-status :on_click open-formatter-config})
         opts)}
