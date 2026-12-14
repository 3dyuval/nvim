-- [nfnl] fnl/workspace/ts-expand.fnl
local M = {}
local ns = vim.api.nvim_create_namespace("workspace.ts-expand")
local state = { bufnr = nil, mark = nil, level = 0, text = nil, win = nil, max = false }
local max_levels = 10
M.client = function(bufnr)
  return vim.lsp.get_clients({ bufnr = bufnr, name = "vtsls" })[1]
end
M.quickinfo = function(client, bufnr, row, offset, level, cb)
  local function _1_(err, res)
    return cb((not err and res and res.body))
  end
  return client:request("workspace/executeCommand", {
    command = "typescript.tsserverRequest",
    arguments = {
      "quickinfo",
      { file = vim.api.nvim_buf_get_name(bufnr), line = row, offset = offset, verbosityLevel = level },
    },
  }, _1_, bufnr)
end
M.offset = function(line, col)
  return (vim.str_utfindex(line, "utf-16", math.min(col, #line)) + 1)
end
local function clear_mark()
  if state.bufnr and state.mark and vim.api.nvim_buf_is_valid(state.bufnr) then
    pcall(vim.api.nvim_buf_del_extmark, state.bufnr, ns, state.mark)
  else
  end
  state.bufnr = nil
  state.mark = nil
  state.text = nil
  state.max = false
  state.level = 0
  return nil
end
local function mark_at_3f(bufnr, row, col)
  if state.bufnr and state.mark and (bufnr == state.bufnr) and vim.api.nvim_buf_is_valid(bufnr) then
    local got = vim.api.nvim_buf_get_extmark_by_id(bufnr, ns, state.mark, { details = true })
    local start_row = got[1]
    local start_col = got[2]
    local details = got[3]
    local end_row = (details and details.end_row)
    local end_col = (details and details.end_col)
    return (
      start_row
      and end_row
      and (row == start_row)
      and (row == end_row)
      and (col >= start_col)
      and (col < end_col)
    )
  else
    return nil
  end
end
local function set_mark(bufnr, row, col_start, col_end)
  if state.bufnr and state.mark and (state.bufnr ~= bufnr) then
    clear_mark()
  else
  end
  local opts = { end_row = row, end_col = col_end, hl_group = "Visual" }
  local id
  if state.mark then
    opts["id"] = state.mark
    id = vim.api.nvim_buf_set_extmark(bufnr, ns, row, col_start, opts)
  else
    id = vim.api.nvim_buf_set_extmark(bufnr, ns, row, col_start, opts)
  end
  state.bufnr = bufnr
  state.mark = id
  return nil
end
local function word_range(bufnr, row, col)
  local line = (vim.api.nvim_buf_get_lines(bufnr, row, (row + 1), false)[1] or "")
  local len = #line
  local is_word
  local function _6_(c)
    return (c and c:match("[%w_$]"))
  end
  is_word = _6_
  if not is_word(line:sub((col + 1), (col + 1))) then
    return nil
  else
    local s
    do
      local i = col
      while (i > 0) and is_word(line:sub(i, i)) do
        i = (i - 1)
      end
      if is_word(line:sub((i + 1), (i + 1))) then
        s = i
      else
        s = (i + 1)
      end
    end
    local e
    do
      local j = (col + 1)
      while (j <= len) and is_word(line:sub(j, j)) do
        j = (j + 1)
      end
      e = (j - 1)
    end
    return { s, e, line }
  end
end
local function close_floats()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    pcall(vim.api.nvim_win_close, state.win, true)
  else
  end
  state.win = nil
  local function _10_()
    return require("hover.actions").close(0)
  end
  return pcall(_10_)
end
local function show(lines, level)
  close_floats()
  local _, win = vim.lsp.util.open_floating_preview(
    lines,
    "markdown",
    { border = "rounded", title = (" TS type, level " .. level .. " "), focus = false }
  )
  state.win = win
  return nil
end
local function fetch(client, bufnr, row, offset, level)
  local function _11_(body)
    if not (body and body.displayString) then
      return vim.notify("Nothing to expand", vim.log.levels.INFO)
    else
      if (body.displayString == state.text) and body.canIncreaseVerbosityLevel and (level < max_levels) then
        return fetch(client, bufnr, row, offset, (level + 1))
      else
        state.level = level
        state.text = body.displayString
        state.max = not body.canIncreaseVerbosityLevel
        return show(vim.split(("```typescript\n" .. body.displayString .. "\n```"), "\n"), level)
      end
    end
  end
  return M.quickinfo(client, bufnr, row, offset, level, _11_)
end
M.step = function()
  local bufnr = vim.api.nvim_get_current_buf()
  local client = M.client(bufnr)
  if not client then
    return vim.notify("No tsserver client on this buffer", vim.log.levels.WARN)
  else
    local _let_14_ = vim.api.nvim_win_get_cursor(0)
    local row1 = _let_14_[1]
    local col = _let_14_[2]
    local row = (row1 - 1)
    local range = word_range(bufnr, row, col)
    if not range then
      clear_mark()
      return vim.notify("No symbol under cursor", vim.log.levels.INFO)
    else
      local col_start = range[1]
      local col_end = range[2]
      local _line = range[3]
      local offset = (col_start + 1)
      local on_mark = mark_at_3f(bufnr, row, col)
      local float_alive = (state.win and vim.api.nvim_win_is_valid(state.win))
      local advancing = (on_mark and float_alive and not state.max)
      local level
      if not on_mark then
        level = 1
      elseif not float_alive and (state.level ~= 0) then
        level = state.level
      elseif state.max then
        level = 1
      else
        level = (state.level + 1)
      end
      if not on_mark then
        clear_mark()
      else
      end
      if not advancing then
        state.text = nil
      else
      end
      set_mark(bufnr, row, col_start, col_end)
      return fetch(client, bufnr, row1, offset, level)
    end
  end
end
return M
