-- [nfnl] fnl/workspace/diffbandit-haei.fnl
local function swap_keys(buf, desc_next, desc_prev)
  local opts = { buffer = buf, nowait = true, silent = true, noremap = true }
  local feed
  local function _1_(k)
    local function _2_()
      return vim.api.nvim_feedkeys(k, "n", false)
    end
    return _2_
  end
  feed = _1_
  vim.keymap.set("n", "a", feed("j"), vim.tbl_extend("force", opts, { desc = desc_next }))
  vim.keymap.set("n", "e", feed("k"), vim.tbl_extend("force", opts, { desc = desc_prev }))
  vim.keymap.set("n", "j", "<Nop>", opts)
  return vim.keymap.set("n", "k", "<Nop>", opts)
end
local function _3_(ev)
  local name = vim.api.nvim_buf_get_name(ev.buf)
  if name then
    if name:match("diffbandit%-changes%-") then
      return swap_keys(ev.buf, "Next file", "Previous file")
    elseif name:match("diffbandit%-git%-log$") then
      return swap_keys(ev.buf, "Next commit", "Previous commit")
    elseif name:match("diffbandit%-git%-reflog$") then
      return swap_keys(ev.buf, "Next entry", "Previous entry")
    else
      return nil
    end
  else
    return nil
  end
end
vim.api.nvim_create_autocmd(
  { "BufWinEnter", "BufEnter" },
  { group = vim.api.nvim_create_augroup("DiffBanditHAEI", { clear = true }), callback = _3_ }
)
return {}
