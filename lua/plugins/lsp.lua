-- [nfnl] fnl/plugins/lsp.fnl
local function _1_()
  require("lsp.setup")
  return nil
end
return { "neovim/nvim-lspconfig", dependencies = { "b0o/schemastore.nvim" }, config = _1_ }
