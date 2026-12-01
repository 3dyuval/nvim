-- [nfnl] fnl/workspace/mcp-virtual-text.fnl
local M = {}
local function mark_rows()
  local ns = vim.api.nvim_create_namespace("mcp_virtual_text")
  local buf = vim.api.nvim_get_current_buf()
  local marks = vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, {})
  local seen = {}
  local rows = {}
  for _, m in ipairs(marks) do
    local r = m[2]
    if not seen[r] then
      seen[r] = true
      table.insert(rows, r)
    else
    end
  end
  table.sort(rows)
  return rows
end
local function jump(dir)
  local rows = mark_rows()
  if #rows > 0 then
    local cur = (vim.fn.line(".") - 1)
    local target = nil
    if dir == "next" then
      for _, r in ipairs(rows) do
        if (r > cur) and (target == nil) then
          target = r
        else
        end
      end
    else
      for _, r in ipairs(rows) do
        if r < cur then
          target = r
        else
        end
      end
    end
    if target == nil then
      if dir == "next" then
        target = rows[1]
      else
        target = rows[#rows]
      end
    else
    end
    return vim.api.nvim_win_set_cursor(0, { (target + 1), 0 })
  else
    return nil
  end
end
local function chunks__3etext(chunks)
  local parts = {}
  for _, c in ipairs(chunks) do
    table.insert(parts, c[1])
  end
  return table.concat(parts)
end
local function mark_text(details)
  if details.virt_text and details.virt_text[1] then
    return chunks__3etext(details.virt_text)
  elseif details.virt_lines and details.virt_lines[1] then
    return chunks__3etext(details.virt_lines[1])
  else
    return "mcp virtual text"
  end
end
local function all_mark_items()
  local ns = vim.api.nvim_create_namespace("mcp_virtual_text")
  local items = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and (vim.api.nvim_buf_get_name(buf) ~= "") then
      local marks = vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true })
      for _0, m in ipairs(marks) do
        table.insert(items, { bufnr = buf, lnum = (m[2] + 1), col = (m[3] + 1), text = mark_text(m[4]) })
      end
    else
    end
  end
  return items
end
M.next = function()
  return jump("next")
end
M.prev = function()
  return jump("prev")
end
M.qf = function()
  local items = all_mark_items()
  if #items == 0 then
    return vim.notify("No MCP virtual text marks", vim.log.levels.INFO)
  else
    vim.fn.setqflist({}, " ", { title = "MCP virtual text", items = items })
    return vim.cmd("copen")
  end
end
return M
