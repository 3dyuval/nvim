-- [nfnl] fnl/lsp/vue.fnl
local _local_1_ = require("lsp.typescript")
local root_markers = _local_1_["root-markers"]
local function tsserver_request_handler(_, result, ctx)
  local vtsls = vim.lsp.get_clients({ bufnr = ctx.bufnr, name = "vtsls" })[1]
  if vtsls then
    local vue = vim.lsp.get_client_by_id(ctx.client_id)
    local _let_2_ = result[1]
    local id = _let_2_[1]
    local command = _let_2_[2]
    local payload = _let_2_[3]
    local function _3_(_0, r)
      local response = (r and r.body)
      return vue:notify("tsserver/response", { { id, response } })
    end
    return vtsls:exec_cmd(
      { title = "vue_request_forward", command = "typescript.tsserverRequest", arguments = { command, payload } },
      { bufnr = ctx.bufnr },
      _3_
    )
  else
    return nil
  end
end
local function _5_(client)
  client.handlers["tsserver/request"] = tsserver_request_handler
  for _, cap in ipairs({
    "renameProvider",
    "documentSymbolProvider",
    "referencesProvider",
    "definitionProvider",
    "implementationProvider",
    "typeDefinitionProvider",
    "hoverProvider",
  }) do
    client.server_capabilities[cap] = false
  end
  return nil
end
return vim.lsp.config(
  "vue_ls",
  {
    filetypes = { "vue" },
    root_markers = root_markers,
    init_options = { vue = { hybridMode = true } },
    settings = { vue = { complete = { casing = { tags = "kebab", props = "kebab" } } } },
    on_init = _5_,
  }
)
