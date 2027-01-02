-- [nfnl] fnl/lsp/setup.fnl
local capabilities
do
  local ok, blink = pcall(require, "blink.cmp")
  if ok then
    capabilities = blink.get_lsp_capabilities({ positionEncoding = "utf-8" }, true)
  else
    capabilities =
      vim.tbl_deep_extend("force", vim.lsp.protocol.make_client_capabilities(), { positionEncoding = "utf-8" })
  end
end
vim.lsp.config("*", { capabilities = capabilities, root_markers = { ".git" } })
vim.lsp.enable({
  "lua_ls",
  "vtsls",
  "vue_ls",
  "expert",
  "cssls",
  "html",
  "emmet_language_server",
  "jsonls",
  "fennel_ls",
})
require("lsp.typescript")
require("lsp.vue")
require("lsp.servers")
vim.diagnostic.config({
  underline = true,
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = " ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
  update_in_insert = false,
  virtual_text = false,
})
local function _2_(ev)
  local client = vim.lsp.get_client_by_id(ev.data.client_id)
  local buf = ev.buf
  if client and client:supports_method("textDocument/inlayHint") and (vim.bo[buf].buftype == "") then
    return vim.lsp.inlay_hint.enable(true, { bufnr = buf })
  else
    return nil
  end
end
return vim.api.nvim_create_autocmd("LspAttach", { callback = _2_ })
