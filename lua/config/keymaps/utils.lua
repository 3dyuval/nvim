-- [nfnl] fnl/config/keymaps/utils.fnl
local map = vim.keymap.set
local test = require("workspace.test")
map("n", "<leader>rk", require("utils.editor").reload_keymaps, { desc = "Reload keymaps" })
map("n", "<leader>rl", "<Cmd>Leet run<CR>", { desc = "Leet run (test)" })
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
map("n", "<leader>rb", _1_, { desc = "Vitest (function under cursor / md test sibling)" })
local function _4_()
  return test.run_vitest(nil)
end
map("n", "<leader>rB", _4_, { desc = "Vitest (whole file)" })
map("n", "<leader>rq", test.run_vitest_qf, { desc = "Vitest -> quickfix (current file)" })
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
map("n", "<leader>?", show_shortcuts, { desc = "Which-key: this buffer's keymaps" })
local function _5_()
  if buffer_has_local_maps_3f() then
    return show_shortcuts()
  else
    return vim.api.nvim_feedkeys("?", "n", false)
  end
end
map("n", "?", _5_, { desc = "Shortcuts / search backward" })
local function _7_()
  return vim.cmd(("Neogit kind=vsplit cwd=" .. vim.fn.expand("%:p:h")))
end
map("n", "<leader>gn", _7_, { desc = "Neogit (side)" })
map("n", "<leader>gc", ":Neogit commit<CR>", { desc = "Neogit commit" })
map("n", "<leader>gl", "<Cmd>DiffBandit log<CR>", { desc = "DiffBandit log" })
map("n", "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "Stage hunk (Gitsigns)" })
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
map("n", "<leader>gx", _11_, { desc = "Reset hunk (incl. staged)" })
local function _12_()
  return reset_hunk_head(true)
end
map("x", "<leader>gx", _12_, { desc = "Reset hunk (incl. staged)" })
local function _13_()
  return require("hover").open()
end
map("n", "P", _13_, { desc = "Hover" })
local function _14_()
  return require("workspace.ts-expand").step()
end
map("n", "<C-S-P>", _14_, { desc = "Expand TS type one level deeper" })
local function _15_()
  return require("conform").format({ lsp_format = "fallback" })
end
return map({ "n", "x" }, "<leader>cf", _15_, { desc = "Format" })
