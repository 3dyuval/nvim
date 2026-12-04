-- [nfnl] fnl/plugins/luasnip.fnl
local function _1_()
  local loader = require("luasnip.loaders.from_vscode")
  loader.lazy_load({ paths = { (vim.fn.stdpath("config") .. "/snippets") } })
  return loader.lazy_load({ paths = { (vim.fn.stdpath("data") .. "/lazy/friendly-snippets") } })
end
return { { "L3MON4D3/LuaSnip", enabled = true, version = "v2.*", build = "make install_jsregexp", config = _1_ } }
