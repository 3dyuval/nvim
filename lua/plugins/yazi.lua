-- [nfnl] fnl/plugins/yazi.fnl
local pass_through = { "<C-h>", "<C-a>", "<C-e>", "<C-i>", "\27[101;6u", "\27[97;6u" }
local function keep_focus(buf)
  local function _1_()
    local win = vim.api.nvim_get_current_win()
    local function _2_()
      if
        vim.api.nvim_win_is_valid(win)
        and (vim.api.nvim_win_get_buf(win) == buf)
        and (vim.api.nvim_win_get_config(0).relative == "")
      then
        return vim.api.nvim_set_current_win(win)
      else
        return nil
      end
    end
    return vim.schedule(_2_)
  end
  return vim.api.nvim_create_autocmd("WinLeave", { buffer = buf, callback = _1_ })
end
local function _4_(buf, _config, _ctx)
  vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = buf, desc = "Pass Esc to yazi", noremap = false })
  vim.keymap.set("t", "<C-/>", "q", { buffer = buf, desc = "Quit yazi" })
  for _, key in ipairs(pass_through) do
    vim.keymap.set("t", key, key, { buffer = buf })
  end
  return keep_focus(buf)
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
    set_keymappings_function = _4_,
    integrations = { grep_in_directory = "snacks.picker", grep_in_selected_files = "snacks.picker" },
    change_neovim_cwd_on_close = false,
    open_for_directories = false,
  },
}
