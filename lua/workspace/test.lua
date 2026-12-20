-- [nfnl] fnl/workspace/test.fnl
local M = {}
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
M.export_name = export_name
local function find_test_sibling(md_file)
  local dir = vim.fn.fnamemodify(md_file, ":h")
  local base = vim.fn.fnamemodify(md_file, ":t:r")
  local d = (dir .. "/" .. base .. ".test-d.ts")
  local r = (dir .. "/" .. base .. ".test.ts")
  if vim.fn.filereadable(d) == 1 then
    return d
  elseif vim.fn.filereadable(r) == 1 then
    return r
  else
    return nil
  end
end
local function sync_otter(md_file)
  do
    local ok, otter_keeper = pcall(require, "otter.keeper")
    if ok then
      pcall(otter_keeper.sync_raft, vim.api.nvim_get_current_buf())
    else
    end
  end
  local dir = vim.fn.fnamemodify(md_file, ":h")
  local base = vim.fn.fnamemodify(md_file, ":t:r")
  local otter_ts = (dir .. "/" .. base .. ".otter.ts")
  local buf = vim.fn.bufnr(otter_ts)
  if (buf > -1) and vim.api.nvim_buf_is_loaded(buf) then
    local function _9_()
      return vim.cmd("silent! write!")
    end
    return pcall(vim.api.nvim_buf_call, buf, _9_)
  else
    return nil
  end
end
local function resolve_test_file(file)
  if file:match("%.md$") then
    sync_otter(file)
    return find_test_sibling(file)
  elseif file:match("%.otter%.ts$") then
    local dir = vim.fn.fnamemodify(file, ":h")
    local base = vim.fn.fnamemodify(vim.fn.fnamemodify(file, ":t:r"), ":r")
    return find_test_sibling((dir .. "/" .. base .. ".md"))
  elseif file:match("%.test%.") or file:match("%.test%-d%.") then
    return file
  else
    return (vim.fn.fnamemodify(file, ":r") .. ".test." .. vim.fn.fnamemodify(file, ":e"))
  end
end
M.resolve_test_file = resolve_test_file
M.run_vitest = function(name)
  local file = vim.fn.expand("%:p")
  local is_md = file:match("%.md$")
  local test_file = resolve_test_file(file)
  local root = (vim.fs.root(file, { "bunfig.toml", "package.json" }) or vim.fn.getcwd())
  if is_md and not test_file then
    return vim.notify("No .test-d.ts or .test.ts sibling for this md", vim.log.levels.WARN)
  else
    local cmd
    if name then
      cmd = { "bunx", "vitest", "run", test_file, "-t", name }
    else
      cmd = { "bunx", "vitest", "run", test_file }
    end
    vim.cmd("split")
    vim.cmd("enew")
    vim.fn.jobstart(cmd, { term = true, cwd = root })
    local buf = vim.api.nvim_get_current_buf()
    local label
    local _13_
    if name then
      _13_ = (" -t " .. name)
    else
      _13_ = ""
    end
    label = ("vitest " .. vim.fn.fnamemodify(test_file, ":t") .. _13_)
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
      if (b ~= buf) and (vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t") == label) then
        vim.api.nvim_buf_delete(b, { force = true })
      else
      end
    end
    return pcall(vim.api.nvim_buf_set_name, buf, label)
  end
end
M.run_vitest_qf = function()
  local file = vim.fn.expand("%:p")
  local test_file = resolve_test_file(file)
  if not test_file then
    return vim.notify("No test sibling for this file", vim.log.levels.WARN)
  else
    return require("workspace.pkg-scripts")["file-to-qf"](test_file)
  end
end
return M
