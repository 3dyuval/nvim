-- [nfnl] fnl/workspace/hover-lsp.fnl
local method = "textDocument/hover"
local function hover_params(bufnr, _1_)
  local row = _1_[1]
  local col = _1_[2]
  local function _2_(client)
    local line = (vim.api.nvim_buf_get_lines(bufnr, (row - 1), row, false)[1] or "")
    local character = vim.str_utfindex(line, client.offset_encoding, math.min(col, #line))
    return { textDocument = { uri = vim.uri_from_bufnr(bufnr) }, position = { line = (row - 1), character = character } }
  end
  return _2_
end
local function response_lines(_3_)
  local err = _3_.err
  local result = _3_.result
  if err then
    return { ("Error: " .. (err.message or vim.inspect(err))) }
  elseif result and result.contents then
    return vim.lsp.util.convert_input_to_markdown_lines(result.contents)
  else
    return {}
  end
end
local function client_name(id)
  local client = vim.lsp.get_client_by_id(id)
  if client then
    return client.name
  else
    return tostring(id)
  end
end
local function join_sections(sections)
  local lines = {}
  for i, _6_ in ipairs(sections) do
    local name = _6_.name
    local section = _6_.lines
    if i > 1 then
      vim.list_extend(lines, { "", "---" })
    else
    end
    if #sections > 1 then
      table.insert(lines, ("**" .. name .. "**"))
    else
    end
    vim.list_extend(lines, section)
  end
  return lines
end
local function enabled(bufnr)
  return (nil ~= next(vim.lsp.get_clients({ bufnr = bufnr, method = method })))
end
local function execute(_9_, done)
  local bufnr = _9_.bufnr
  local pos = _9_.pos
  local function _10_(responses)
    local sections = {}
    for id, response in pairs(responses) do
      local lines = response_lines(response)
      if #lines > 0 then
        table.insert(sections, { name = client_name(id), lines = lines })
      else
      end
    end
    local function _12_(_241, _242)
      return (_241.name < _242.name)
    end
    table.sort(sections, _12_)
    if #sections > 0 then
      return done({ lines = join_sections(sections), filetype = "markdown" })
    else
      return done()
    end
  end
  return vim.lsp.buf_request_all(bufnr, method, hover_params(bufnr, pos), _10_)
end
return { name = "LSP", priority = 1000, enabled = enabled, execute = execute }
