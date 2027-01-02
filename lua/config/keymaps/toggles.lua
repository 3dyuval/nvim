-- [nfnl] fnl/config/keymaps/toggles.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
local map = vim.keymap.set
register(
  "<leader>ug",
  {
    group = "Git Signs",
    g = { cmd = "<leader>uG", desc = "Toggle Git Signs" },
    l = { cmd = ":Gitsigns toggle_linehl<CR>", desc = "Toggle line highlights" },
    n = { cmd = ":Gitsigns toggle_numhl<CR>", desc = "Toggle number highlights" },
    w = { cmd = ":Gitsigns toggle_word_diff<CR>", desc = "Toggle word diff" },
    b = { cmd = ":Gitsigns toggle_current_line_blame<CR>", desc = "Toggle current line blame" },
  }
)
local function _2_()
  return require("lensline").toggle_view()
end
map("n", "<leader>ul", _2_, { desc = "Toggle lensline" })
local function _3_()
  local current = vim.diagnostic.config().virtual_text
  if current then
    vim.diagnostic.config({ virtual_text = false })
    return vim.notify("Diagnostic virtual text off")
  else
    vim.diagnostic.config({ virtual_text = { spacing = 4, source = "if_many", prefix = "\226\151\143" } })
    return vim.notify("Diagnostic virtual text on")
  end
end
map("n", "<leader>uD", _3_, { desc = "Toggle diagnostic virtual text" })
local function _5_()
  return require("render-markdown").buf_toggle()
end
map("n", "<leader>ur", _5_, { desc = "Toggle render markdown (buffer)" })
map("n", "<leader>uu", "<cmd>DapVirtualTextToggle<CR>", { desc = "Toggle DAP virtual text" })
local function _6_()
  local b = vim.api.nvim_get_current_buf()
  return vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = b }), { bufnr = b })
end
map("n", "<leader>uh", _6_, { desc = "Toggle inlay hints" })
local function _7_()
  return require("snacks").notifier.hide()
end
register(
  "<leader>un",
  {
    group = "Notifications",
    n = { cmd = _7_, desc = "Dismiss All Notifications" },
    a = { cmd = ":NoiceAll<CR>", desc = "Show all notifications" },
    l = { cmd = ":NoiceLast<CR>", desc = "Show last notification" },
  }
)
local function _8_()
  local messages = require("noice.message.manager").get({}, { history = true, sort = true })
  local last = messages[#messages]
  if last then
    vim.fn.setreg("+", last:content())
    return vim.notify("Copied to clipboard")
  else
    return nil
  end
end
return map("n", "<leader>unp", _8_, { desc = "Copy last notification to clipboard" })
