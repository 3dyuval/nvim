(local {: register : del-very-lazy} (require :config.keymaps.register))

(del-very-lazy :n [:<leader>ui :<leader>uI])

(fn aerial-toggle []
  (let [aerial (require :aerial)]
    (aerial.toggle)
    (aerial.tree_open_all)))

(fn breadcrumb-pick []
  ((. (require :dropbar.api) :pick)))

(register "<leader>i"
  {:group "Inspect"
   :o {:cmd (fn [] ((. (require :textobject-hud) :open))) :desc "Textobject HUD"}
   :p {:cmd vim.show_pos                                  :desc "Inspect Pos"}
   :t {:cmd (fn []
              (vim.treesitter.inspect_tree)
              (vim.api.nvim_input "I"))               :desc "Inspect Tree"}
   :i {:cmd (fn [] ((. (require :workspace.mcp-virtual-text) :qf)))
       :desc "MCP virtual text (quickfix)"}
   :a {:cmd aerial-toggle :desc "Aerial (Outline, expanded)"}
   :h {:cmd breadcrumb-pick :desc "Breadcrumb pick (dropbar)"}
   :f {:cmd "<Cmd>AerialFocus<CR>" :desc "Aerial (Focus)"}
   :c {:cmd "<Cmd>AerialClose<CR>" :desc "Aerial (Close)"}})
