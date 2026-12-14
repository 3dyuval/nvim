-- [nfnl] fnl/config/keymaps/utils.fnl
local lset = vim.keymap.set
lset("n", "<leader>rk", require("utils.editor").reload_keymaps, { desc = "Reload keymaps" })
local function export_name()
  local ok, node = pcall(vim.treesitter.get_node)
  if ok and node then
    local n = node
    while n:parent() and (n:parent():type() ~= "program") do
      n = n:parent()
    end
    local decl
    if n:type() == "export_statement" then
      decl = n:field("declaration")[1]
    else
      decl = n
    end
    local target
    if decl then
      if decl:type() == "lexical_declaration" then
        target = decl:named_child(0)
      else
        target = decl
      end
    else
      target = nil
    end
    local name_node
    if target then
      name_node = target:field("name")[1]
    else
      name_node = nil
    end
    if name_node then
      return vim.treesitter.get_node_text(name_node, 0)
    else
      return nil
    end
  else
    return nil
  end
end
local function run_bun_test(name)
  local file = vim.fn.expand("%:p")
  local test_file
  if file:match("%.test%.") then
    test_file = file
  else
    test_file = (vim.fn.fnamemodify(file, ":r") .. ".test." .. vim.fn.fnamemodify(file, ":e"))
  end
  local root = (vim.fs.root(file, { "bunfig.toml", "package.json" }) or vim.fn.getcwd())
  local cmd
  if name then
    cmd = { "bun", "test", test_file, "-t", name }
  else
    cmd = { "bun", "test", test_file }
  end
  vim.cmd("split")
  vim.cmd("enew")
  vim.fn.jobstart(cmd, { term = true, cwd = root })
  local buf = vim.api.nvim_get_current_buf()
  local label
  local _9_
  if name then
    _9_ = (" -t " .. name)
  else
    _9_ = ""
  end
  label = ("bun test " .. vim.fn.fnamemodify(test_file, ":t") .. _9_)
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if (b ~= buf) and (vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t") == label) then
      vim.api.nvim_buf_delete(b, { force = true })
    else
    end
  end
  return pcall(vim.api.nvim_buf_set_name, buf, label)
end
local function _12_()
  local name = export_name()
  if not name then
    vim.notify("No enclosing exported function, running whole file", vim.log.levels.WARN)
  else
  end
  return run_bun_test(name)
end
lset("n", "<leader>rb", _12_, { desc = "Bun test (function under cursor)" })
local function _14_()
  return run_bun_test(nil)
end
lset("n", "<leader>rB", _14_, { desc = "Bun test (whole file)" })
lset("n", "<leader>st", ":ScratchIssues <CR>", { desc = "Scratch: All Issues" })
local function _15_()
  return require("which-key").show({ global = false })
end
lset("n", "<leader>?", _15_, { desc = "Which-key: this buffer's keymaps" })
lset("n", "<leader>gG", ":DiffviewGraph<CR>", { desc = "Diffview graph" })
local function _16_()
  return vim.cmd(("Neogit kind=vsplit cwd=" .. vim.fn.expand("%:p:h")))
end
lset("n", "<leader>gn", _16_, { desc = "Neogit (side)" })
lset("n", "<leader>gc", ":Neogit commit<CR>", { desc = "Neogit commit" })
local function _17_()
  return vim.cmd("Neogit log a")
end
lset("n", "<leader>gl", _17_, { desc = "Neogit log" })
lset("n", "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "Stage hunk (Gitsigns)" })
local function reset_hunk_head(range_3f)
  local gs = require("gitsigns")
  local rng
  if range_3f then
    rng = { vim.fn.line("."), vim.fn.line("v") }
  else
    rng = nil
  end
  local function _19_()
    local function _20_()
      return gs.change_base(nil, false)
    end
    return gs.reset_hunk(rng, nil, _20_)
  end
  return gs.change_base("HEAD", false, _19_)
end
local function _21_()
  return reset_hunk_head(false)
end
lset("n", "<leader>gx", _21_, { desc = "Reset hunk (incl. staged)" })
local function _22_()
  return reset_hunk_head(true)
end
lset("x", "<leader>gx", _22_, { desc = "Reset hunk (incl. staged)" })
local function _23_()
  return vim.cmd("DiffviewFileHistory .")
end
lset("n", "<leader>gh", _23_, { desc = "Diffview repo log" })
local function _24_()
  return require("hover").open()
end
lset("n", "P", _24_, { desc = "Hover" })
local function _25_()
  return require("workspace.ts-expand").step()
end
lset("n", "<C-S-P>", _25_, { desc = "Expand TS type one level deeper" })
local function _26_()
  return require("conform").format({ lsp_format = "fallback" })
end
return lset({ "n", "x" }, "<leader>cf", _26_, { desc = "Format" })
