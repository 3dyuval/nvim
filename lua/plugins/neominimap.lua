-- [nfnl] fnl/plugins/neominimap.fnl
local function _1_()
  vim.opt.wrap = false
  vim.opt.sidescrolloff = 36
  local function _2_(opt, _winid)
    opt.signcolumn = "no"
    return nil
  end
  vim.g.neominimap = {
    layout = "float",
    git = { enabled = false },
    winopt = _2_,
    float = { minimap_width = 10, max_minimap_height = 12, window_border = "rounded", margin = { right = 1, top = 1 } },
    auto_enable = false,
  }
  return nil
end
return { "Isrothy/neominimap.nvim", version = "v3.*.*", init = _1_, lazy = false }
