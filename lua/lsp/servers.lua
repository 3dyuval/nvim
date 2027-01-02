-- [nfnl] fnl/lsp/servers.fnl
vim.lsp.config(
  "lua_ls",
  {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = { globals = { "vim" } },
        workspace = { checkThirdParty = false },
        hint = { arrayIndex = "Disable" },
        telemetry = { enable = false },
      },
    },
  }
)
vim.lsp.config(
  "cssls",
  {
    filetypes = { "css", "scss", "less" },
    settings = { css = { validate = true }, scss = { validate = true }, less = { validate = true } },
  }
)
return vim.lsp.config(
  "jsonls",
  { settings = { json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } } } }
)
