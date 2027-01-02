-- [nfnl] fnl/plugins/leetcode.fnl
local function _1_()
  local cookie = os.getenv("LEETCODE_COOKIE")
  if cookie and (#cookie > 0) then
    local dst_dir = (vim.fn.stdpath("cache") .. "/leetcode")
    local dst = (dst_dir .. "/cookie")
    vim.fn.mkdir(dst_dir, "p")
    return vim.fn.writefile({ cookie }, dst)
  else
    return nil
  end
end
return {
  {
    "kawre/leetcode.nvim",
    cmd = "Leet",
    dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
    init = _1_,
    opts = { lang = "typescript", picker = { provider = "snacks-picker" }, image_support = false },
  },
}
