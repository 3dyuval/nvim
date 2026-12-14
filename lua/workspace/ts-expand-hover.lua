-- [nfnl] fnl/workspace/ts-expand-hover.fnl
local ts = require("workspace.ts-expand")
local function execute(params, done)
  local bufnr = params.bufnr
  local client = ts.client(bufnr)
  if not client then
    return done()
  else
    local row = params.pos[1]
    local col = params.pos[2]
    local line = (vim.api.nvim_buf_get_lines(bufnr, (row - 1), row, false)[1] or "")
    local offset = ts.offset(line, col)
    local function _1_(base)
      if base and base.canIncreaseVerbosityLevel then
        local function _2_(full)
          if full and full.displayString and (full.displayString ~= base.displayString) then
            return done({
              lines = vim.split(("```typescript\n" .. full.displayString .. "\n```"), "\n"),
              filetype = "markdown",
            })
          else
            return done()
          end
        end
        return ts.quickinfo(client, bufnr, row, offset, 1, _2_)
      else
        return done()
      end
    end
    return ts.quickinfo(client, bufnr, row, offset, 0, _1_)
  end
end
local function _6_(bufnr)
  return (nil ~= ts.client(bufnr))
end
return { name = "TS expanded", priority = 1100, enabled = _6_, execute = execute }
