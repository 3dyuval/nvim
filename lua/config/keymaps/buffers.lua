-- [nfnl] fnl/config/keymaps/buffers.fnl
local map = vim.keymap.set
local files = require("utils.files")
local function _1_()
  local win = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_get_config(win).relative ~= "" then
    return vim.api.nvim_win_close(win, false)
  else
    return vim.fn.feedkeys(vim.api.nvim_replace_termcodes("<C-w>", true, false, true), "n")
  end
end
map("n", "<C-w>", _1_, { desc = "Close float / window prefix" })
map("n", "<C-s>", files.save_and_stage_file, { desc = "Save and stage file" })
map("n", "<C-S-PageDown>", "<Cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<C-S-PageUp>", "<Cmd>bprevious<CR>", { desc = "Previous buffer" })
local function listed_buffer_3f(buf)
  return (vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted)
end
local function _3_()
  if 0 == #vim.tbl_filter(listed_buffer_3f, vim.api.nvim_list_bufs()) then
    local function _4_()
      return require("snacks").dashboard()
    end
    return vim.schedule(_4_)
  else
    return nil
  end
end
return vim.api.nvim_create_autocmd(
  "User",
  {
    pattern = "BufferClose",
    group = vim.api.nvim_create_augroup("dashboard_on_last_close", { clear = true }),
    callback = _3_,
  }
)
