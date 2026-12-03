-- [nfnl] fnl/config/keymaps/utils.fnl
local lset = vim.keymap.set
lset("n", "<leader>rk", require("utils.editor").reload_keymaps, { desc = "Reload keymaps" })
lset("n", "<leader>st", ":ScratchIssues <CR>", { desc = "Scratch: All Issues" })
local function _1_()
  return require("which-key").show({ global = false })
end
lset("n", "<leader>?", _1_, { desc = "Which-key: this buffer's keymaps" })
lset("n", "<leader>gG", ":DiffviewGraph<CR>", { desc = "Diffview graph" })
local function _2_()
  return vim.cmd(("Neogit kind=vsplit cwd=" .. vim.fn.expand("%:p:h")))
end
lset("n", "<leader>gn", _2_, { desc = "Neogit (side)" })
lset("n", "<leader>gc", ":Neogit commit<CR>", { desc = "Neogit commit" })
local function _3_()
  return vim.cmd("Neogit log a")
end
lset("n", "<leader>gl", _3_, { desc = "Neogit log" })
lset("n", "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "Stage hunk (Gitsigns)" })
local function reset_hunk_head(range_3f)
  local gs = require("gitsigns")
  local rng
  if range_3f then
    rng = { vim.fn.line("."), vim.fn.line("v") }
  else
    rng = nil
  end
  local function _5_()
    local function _6_()
      return gs.change_base(nil, false)
    end
    return gs.reset_hunk(rng, nil, _6_)
  end
  return gs.change_base("HEAD", false, _5_)
end
local function _7_()
  return reset_hunk_head(false)
end
lset("n", "<leader>gx", _7_, { desc = "Reset hunk (incl. staged)" })
local function _8_()
  return reset_hunk_head(true)
end
lset("x", "<leader>gx", _8_, { desc = "Reset hunk (incl. staged)" })
local function _9_()
  return vim.cmd("DiffviewFileHistory .")
end
lset("n", "<leader>gh", _9_, { desc = "Diffview repo log" })
local function _10_()
  return require("hover").open()
end
lset("n", "P", _10_, { desc = "Hover" })
local function _11_()
  return require("conform").format({ lsp_format = "fallback" })
end
return lset({ "n", "x" }, "<leader>cf", _11_, { desc = "Format" })
