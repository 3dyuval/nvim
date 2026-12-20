-- [nfnl] fnl/config/keymaps/utils.fnl
local lset = vim.keymap.set
local test = require("workspace.test")
lset("n", "<leader>rk", require("utils.editor").reload_keymaps, { desc = "Reload keymaps" })
local function _1_()
  local file = vim.fn.expand("%:p")
  if file:match("%.md$") then
    return test.run_vitest(nil)
  else
    local name = test.export_name()
    if not name then
      vim.notify("No enclosing exported function, running whole file", vim.log.levels.WARN)
    else
    end
    return test.run_vitest(name)
  end
end
lset("n", "<leader>rb", _1_, { desc = "Vitest (function under cursor / md test sibling)" })
local function _4_()
  return test.run_vitest(nil)
end
lset("n", "<leader>rB", _4_, { desc = "Vitest (whole file)" })
lset("n", "<leader>rq", test.run_vitest_qf, { desc = "Vitest -> quickfix (current file)" })
local function _5_()
  return require("which-key").show({ global = false })
end
lset("n", "<leader>?", _5_, { desc = "Which-key: this buffer's keymaps" })
lset("n", "<leader>gG", ":DiffviewGraph<CR>", { desc = "Diffview graph" })
local function _6_()
  return vim.cmd(("Neogit kind=vsplit cwd=" .. vim.fn.expand("%:p:h")))
end
lset("n", "<leader>gn", _6_, { desc = "Neogit (side)" })
lset("n", "<leader>gc", ":Neogit commit<CR>", { desc = "Neogit commit" })
local function _7_()
  return vim.cmd("Neogit log a")
end
lset("n", "<leader>gl", _7_, { desc = "Neogit log" })
lset("n", "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "Stage hunk (Gitsigns)" })
local function reset_hunk_head(range_3f)
  local gs = require("gitsigns")
  local rng
  if range_3f then
    rng = { vim.fn.line("."), vim.fn.line("v") }
  else
    rng = nil
  end
  local function _9_()
    local function _10_()
      return gs.change_base(nil, false)
    end
    return gs.reset_hunk(rng, nil, _10_)
  end
  return gs.change_base("HEAD", false, _9_)
end
local function _11_()
  return reset_hunk_head(false)
end
lset("n", "<leader>gx", _11_, { desc = "Reset hunk (incl. staged)" })
local function _12_()
  return reset_hunk_head(true)
end
lset("x", "<leader>gx", _12_, { desc = "Reset hunk (incl. staged)" })
local function _13_()
  return vim.cmd("DiffviewFileHistory .")
end
lset("n", "<leader>gh", _13_, { desc = "Diffview repo log" })
local function _14_()
  return require("hover").open()
end
lset("n", "P", _14_, { desc = "Hover" })
local function _15_()
  return require("workspace.ts-expand").step()
end
lset("n", "<C-S-P>", _15_, { desc = "Expand TS type one level deeper" })
local function _16_()
  return require("conform").format({ lsp_format = "fallback" })
end
return lset({ "n", "x" }, "<leader>cf", _16_, { desc = "Format" })
