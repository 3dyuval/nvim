-- [nfnl] fnl/plugins/otter.fnl
local function has_extract_ts_3f(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, 20, false)
  if lines[1] == "---" then
    local found = false
    for i, line in ipairs(lines) do
      if found then
        break
      end
      if i > 1 then
        if line == "---" then
          found = "end"
        elseif line:match("^extract:%s*ts%s*$") then
          found = true
        else
        end
      else
      end
    end
    return (found == true)
  else
    return nil
  end
end
local function _4_(_, opts)
  require("otter").setup(opts)
  local function _5_(ev)
    if has_extract_ts_3f(ev.buf) then
      return pcall(require("otter").activate, { "typescript" }, true, true, nil)
    else
      return nil
    end
  end
  return vim.api.nvim_create_autocmd("FileType", { pattern = "markdown", callback = _5_ })
end
return {
  {
    "jmbuhr/otter.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    ft = "markdown",
    opts = { buffers = { write_to_disk = true } },
    config = _4_,
  },
}
