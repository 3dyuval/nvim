-- [nfnl] fnl/lsp/typescript.fnl
local vue_plugin_location = (
  vim.fn.stdpath("data") .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
)
local ignored_diag_codes = { [7047] = true, [7044] = true }
local root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" }
local function _1_(err, result, ctx)
  if result and result.diagnostics then
    local function _2_(d)
      return not ignored_diag_codes[d.code]
    end
    result.diagnostics = vim.tbl_filter(_2_, result.diagnostics)
  else
  end
  return vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
end
local function _4_(err, result, ctx, config)
  local result0
  if result and (vim.bo[ctx.bufnr].filetype == "vue") then
    local function _5_(sym)
      local n = sym.name
      return not (
        (n == "import")
        or (n == "from")
        or (n == "export")
        or vim.startswith(n, "import ")
        or vim.startswith(n, "script")
      )
    end
    result0 = vim.tbl_filter(_5_, result)
  else
    result0 = result
  end
  return vim.lsp.handlers["textDocument/documentSymbol"](err, result0, ctx, config)
end
vim.lsp.config(
  "vtsls",
  {
    root_markers = root_markers,
    filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact", "vue" },
    settings = {
      vtsls = {
        tsserver = {
          globalPlugins = {
            {
              name = "@vue/typescript-plugin",
              location = vue_plugin_location,
              languages = { "vue" },
              configNamespace = "typescript",
            },
          },
        },
        autoUseWorkspaceTsdk = false,
      },
      typescript = {
        preferences = { importModuleSpecifier = "relative" },
        inlayHints = {
          parameterNames = { enabled = "literals" },
          parameterTypes = { enabled = true },
          variableTypes = { enabled = false },
          propertyDeclarationTypes = { enabled = false },
          enumMemberValues = { enabled = true },
        },
      },
      javascript = {
        implicitProjectConfig = { checkJs = true, strictFunctionTypes = false, strictNullChecks = false },
        lib = { "ES2020", "DOM" },
      },
    },
    handlers = { ["textDocument/publishDiagnostics"] = _1_, ["textDocument/documentSymbol"] = _4_ },
  }
)
return { ["root-markers"] = root_markers }
