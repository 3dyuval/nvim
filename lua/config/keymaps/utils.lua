-- [nfnl] fnl/config/keymaps/utils.fnl
local lset = vim.keymap.set
local test = require("workspace.test")
lset("n", "<leader>rk", require("utils.editor").reload_keymaps, { desc = "Reload keymaps" })
lset("n", "<leader>rl", "<Cmd>Leet run<CR>", { desc = "Leet run (test)" })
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
local function show_shortcuts()
  return require("which-key").show({ global = false })
end
local function buffer_has_local_maps_3f()
  local buf = vim.api.nvim_get_current_buf()
  return (
    (#vim.api.nvim_buf_get_keymap(buf, "n") > 0)
    or (#vim.api.nvim_buf_get_keymap(buf, "x") > 0)
    or (#vim.api.nvim_buf_get_keymap(buf, "v") > 0)
    or (#vim.api.nvim_buf_get_keymap(buf, "i") > 0)
  )
end
lset("n", "<leader>?", show_shortcuts, { desc = "Which-key: this buffer's keymaps" })
local function _5_()
  if buffer_has_local_maps_3f() then
    return show_shortcuts()
  else
    return vim.api.nvim_feedkeys("?", "n", false)
  end
end
lset("n", "?", _5_, { desc = "Shortcuts / search backward" })
lset("n", "<leader>gG", ":DiffviewGraph<CR>", { desc = "Diffview graph" })
lset("n", "<leader>gD", ":DiffBandit git<CR>", { desc = "DiffBandit worktree diff" })
local function _7_()
  return vim.cmd(("Neogit kind=vsplit cwd=" .. vim.fn.expand("%:p:h")))
end
lset("n", "<leader>gn", _7_, { desc = "Neogit (side)" })
lset("n", "<leader>gc", ":Neogit commit<CR>", { desc = "Neogit commit" })
local function _8_()
  return vim.cmd("Neogit log a")
end
lset("n", "<leader>gl", _8_, { desc = "Neogit log" })
lset("n", "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "Stage hunk (Gitsigns)" })
local function reset_hunk_head(range_3f)
  local gs = require("gitsigns")
  local rng
  if range_3f then
    rng = { vim.fn.line("."), vim.fn.line("v") }
  else
    rng = nil
  end
  local function _10_()
    local function _11_()
      return gs.change_base(nil, false)
    end
    return gs.reset_hunk(rng, nil, _11_)
  end
  return gs.change_base("HEAD", false, _10_)
end
local function _12_()
  return reset_hunk_head(false)
end
lset("n", "<leader>gx", _12_, { desc = "Reset hunk (incl. staged)" })
local function _13_()
  return reset_hunk_head(true)
end
lset("x", "<leader>gx", _13_, { desc = "Reset hunk (incl. staged)" })
local function _14_()
  return vim.cmd("DiffviewFileHistory .")
end
lset("n", "<leader>gh", _14_, { desc = "Diffview repo log" })
local function _15_()
  return require("hover").open()
end
lset("n", "P", _15_, { desc = "Hover" })
local function _16_()
  return require("workspace.ts-expand").step()
end
lset("n", "<C-S-P>", _16_, { desc = "Expand TS type one level deeper" })
local function _17_()
  return require("conform").format({ lsp_format = "fallback" })
end
return lset({ "n", "x" }, "<leader>cf", _17_, { desc = "Format" })
