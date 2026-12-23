-- [nfnl] fnl/plugins/yazi.fnl
local function _1_(buf, _config, _ctx)
  vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = buf, desc = "Pass Esc to yazi", noremap = false })
  return vim.keymap.set("t", "<C-/>", "q", { buffer = buf, desc = "Quit yazi" })
end
return {
  "mikavilpas/yazi.nvim",
  dependencies = { { "nvim-lua/plenary.nvim", lazy = true } },
  event = "VeryLazy",
  keys = {
    { "<leader>-", "<cmd>Yazi<cr>", mode = { "n", "v" }, desc = "Yazi at current file" },
    { "<leader>cw", "<cmd>Yazi cwd<cr>", desc = "Yazi in working dir" },
  },
  opts = {
    floating_window_scaling_factor = 0.9,
    keymaps = { show_help = "<f1>" },
    set_keymappings_function = _1_,
    integrations = { grep_in_directory = "snacks.picker", grep_in_selected_files = "snacks.picker" },
    change_neovim_cwd_on_close = false,
    open_for_directories = false,
  },
}
