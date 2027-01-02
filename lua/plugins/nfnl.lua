-- [nfnl] fnl/plugins/nfnl.fnl
local function _1_()
  local function _2_(ev)
    local src = ev.file
    local dst = src:gsub("/fnl/", "/lua/"):gsub("%.fnl$", ".lua")
    if vim.fn.filereadable(dst) == 1 then
      return vim.fn.jobstart({ "stylua", dst }, { cwd = vim.fn.getcwd() })
    else
      return nil
    end
  end
  return vim.api.nvim_create_autocmd("BufWritePost", { pattern = "*.fnl", callback = _2_ })
end
return { "Olical/nfnl", ft = "fennel", config = _1_ }
