-- [nfnl] fnl/plugins/neominimap.fnl
local function link_git_hl()
  for _, t in ipairs({ "Add", "Change", "Delete" }) do
    vim.api.nvim_set_hl(0, ("NeominimapGit" .. t .. "Sign"), { link = ("GitSigns" .. t) })
  end
  return nil
end
local function _1_()
  vim.opt.wrap = false
  vim.opt.sidescrolloff = 36
  vim.g.neominimap = {
    auto_enable = true,
    layout = "float",
    float = { minimap_width = 10, max_minimap_height = 12, window_border = "rounded", margin = { right = 1, top = 1 } },
  }
  link_git_hl()
  return vim.api.nvim_create_autocmd(
    "ColorScheme",
    { desc = "Re-link neominimap git signs to GitSigns colors", callback = link_git_hl }
  )
end
return { "Isrothy/neominimap.nvim", version = "v3.*.*", init = _1_, lazy = false }
