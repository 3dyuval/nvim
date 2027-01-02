-- [nfnl] fnl/config/keymaps/cmdline.fnl
local function paste_trimmed()
  return ("<C-r>=trim(getreg('" .. vim.fn.getcharstr() .. "'))<CR>")
end
local function _1_()
  return vim.keymap.set("c", "<C-S-V>", paste_trimmed, { expr = true, desc = "Paste trimmed from register" })
end
return vim.defer_fn(_1_, 1000)
