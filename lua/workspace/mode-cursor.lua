-- [nfnl] fnl/workspace/mode-cursor.fnl
vim.o.guicursor = table.concat(
  {
    "n-sm:block-CursorNormal",
    "i-ci-ve:ver25-CursorInsert",
    "v:block-CursorVisual",
    "r-cr-o:hor20-CursorReplace",
    "c:block-CursorCommand",
  },
  ","
)
local fallback =
  { normal = "#7aa2f7", insert = "#9ece6a", visual = "#bb9af7", replace = "#f7768e", command = "#e0af68" }
local function apply()
  for mode, fb in pairs(fallback) do
    local hl = vim.api.nvim_get_hl(0, { name = ("lualine_a_" .. mode), link = false })
    local name = ("Cursor" .. string.upper(mode:sub(1, 1)) .. mode:sub(2))
    vim.api.nvim_set_hl(0, name, { bg = (hl.bg or fb) })
  end
  return nil
end
local mode_key = {
  n = "Normal",
  i = "Insert",
  v = "Visual",
  V = "Visual",
  ["\22"] = "Visual",
  R = "Replace",
  c = "Command",
  t = "Insert",
}
local function push(mode)
  local key = mode_key[mode:sub(1, 1)]
  local hl = (key and vim.api.nvim_get_hl(0, { name = ("Cursor" .. key), link = false }))
  if hl and hl.bg then
    return vim.api.nvim_ui_send(string.format("\27]12;#%06x\27\\", hl.bg))
  else
    return nil
  end
end
apply()
do
  local group = vim.api.nvim_create_augroup("ModeCursor", { clear = true })
  local function _2_()
    return vim.schedule(apply)
  end
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = _2_ })
  local function _3_()
    return push(vim.v.event.new_mode)
  end
  vim.api.nvim_create_autocmd("ModeChanged", { group = group, callback = _3_ })
  local function _4_()
    return vim.api.nvim_ui_send("\27]112\27\\")
  end
  vim.api.nvim_create_autocmd("VimLeavePre", { group = group, callback = _4_ })
  local function _5_()
    return vim.defer_fn(apply, 50)
  end
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "VeryLazy", callback = _5_ })
end
return {}
