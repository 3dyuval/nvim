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
local function ts_fence_open_3f(line)
  return (line:match("^```%s*[Tt][Ss]%s*$") or line:match("^```%s*[Tt]ypescript%s*$"))
end
local function extract_md_ts_blocks(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local blocks = {}
  local in_ts = false
  local current = nil
  local start_line = nil
  for i, line in ipairs(lines) do
    if in_ts and line:match("^```%s*$") then
      table.insert(blocks, { body = table.concat(current, "\n"), start = start_line, ["end-line"] = i })
      in_ts = false
      current = nil
      start_line = nil
    elseif in_ts then
      table.insert(current, line)
    elseif ts_fence_open_3f(line) then
      in_ts = true
      current = {}
      start_line = i
    else
    end
  end
  return blocks
end
local function write_extracted_module(md_file, blocks)
  local dir = vim.fn.fnamemodify(md_file, ":h")
  local base = vim.fn.fnamemodify(md_file, ":t:r")
  local out = (dir .. "/." .. base .. ".extracted.ts")
  local parts = {}
  for _, blk in ipairs(blocks) do
    table.insert(parts, blk.body)
  end
  vim.fn.writefile(vim.split(table.concat(parts, "\n\n"), "\n"), out)
  return out
end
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
local function run_vitest(name)
  local file = vim.fn.expand("%:p")
  local is_md = file:match("%.md$")
  local md_blocks
  if is_md then
    md_blocks = extract_md_ts_blocks(vim.api.nvim_get_current_buf())
  else
    md_blocks = nil
  end
  local test_file
  if is_md then
    if md_blocks and (#md_blocks > 0) then
      write_extracted_module(file, md_blocks)
    else
    end
    test_file = find_test_sibling(file)
  else
    if file:match("%.test%.") then
      test_file = file
    else
      test_file = (vim.fn.fnamemodify(file, ":r") .. ".test." .. vim.fn.fnamemodify(file, ":e"))
    end
  end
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
    local _14_
    if name then
      _14_ = (" -t " .. name)
    else
      _14_ = ""
    end
    label = ("vitest " .. vim.fn.fnamemodify(test_file, ":t") .. _14_)
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
      if (b ~= buf) and (vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t") == label) then
        vim.api.nvim_buf_delete(b, { force = true })
      else
      end
    end
    return pcall(vim.api.nvim_buf_set_name, buf, label)
  end
end
local function _18_(args)
  local buf = args.buf
  local file = vim.api.nvim_buf_get_name(buf)
  local blocks = extract_md_ts_blocks(buf)
  if #blocks > 0 then
    return write_extracted_module(file, blocks)
  else
    return nil
  end
end
vim.api.nvim_create_autocmd("BufWritePost", { pattern = "*.md", callback = _18_ })
local function _20_()
  local file = vim.fn.expand("%:p")
  if file:match("%.md$") then
    return run_vitest(nil)
  else
    local name = export_name()
    if not name then
      vim.notify("No enclosing exported function, running whole file", vim.log.levels.WARN)
    else
    end
    return run_vitest(name)
  end
end
lset("n", "<leader>rb", _20_, { desc = "Vitest (function under cursor / md test sibling)" })
local function _23_()
  return run_vitest(nil)
end
lset("n", "<leader>rB", _23_, { desc = "Vitest (whole file)" })
local function resolve_test_file(file)
  if file:match("%.md$") then
    local blocks = extract_md_ts_blocks(vim.api.nvim_get_current_buf())
    if #blocks > 0 then
      write_extracted_module(file, blocks)
    else
    end
    return find_test_sibling(file)
  else
    if file:match("%.test%.") then
      return file
    else
      return (vim.fn.fnamemodify(file, ":r") .. ".test." .. vim.fn.fnamemodify(file, ":e"))
    end
  end
end
local function _27_()
  local file = vim.fn.expand("%:p")
  local test_file = resolve_test_file(file)
  if not test_file then
    return vim.notify("No test sibling for this file", vim.log.levels.WARN)
  else
    return require("workspace.pkg-scripts")["file-to-qf"](test_file)
  end
end
lset("n", "<leader>rq", _27_, { desc = "Vitest -> quickfix (current file)" })
lset("n", "<leader>st", ":ScratchIssues <CR>", { desc = "Scratch: All Issues" })
local function _29_()
  return require("which-key").show({ global = false })
end
lset("n", "<leader>?", _29_, { desc = "Which-key: this buffer's keymaps" })
lset("n", "<leader>gG", ":DiffviewGraph<CR>", { desc = "Diffview graph" })
local function _30_()
  return vim.cmd(("Neogit kind=vsplit cwd=" .. vim.fn.expand("%:p:h")))
end
lset("n", "<leader>gn", _30_, { desc = "Neogit (side)" })
lset("n", "<leader>gc", ":Neogit commit<CR>", { desc = "Neogit commit" })
local function _31_()
  return vim.cmd("Neogit log a")
end
lset("n", "<leader>gl", _31_, { desc = "Neogit log" })
lset("n", "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "Stage hunk (Gitsigns)" })
local function reset_hunk_head(range_3f)
  local gs = require("gitsigns")
  local rng
  if range_3f then
    rng = { vim.fn.line("."), vim.fn.line("v") }
  else
    rng = nil
  end
  local function _33_()
    local function _34_()
      return gs.change_base(nil, false)
    end
    return gs.reset_hunk(rng, nil, _34_)
  end
  return gs.change_base("HEAD", false, _33_)
end
local function _35_()
  return reset_hunk_head(false)
end
lset("n", "<leader>gx", _35_, { desc = "Reset hunk (incl. staged)" })
local function _36_()
  return reset_hunk_head(true)
end
lset("x", "<leader>gx", _36_, { desc = "Reset hunk (incl. staged)" })
local function _37_()
  return vim.cmd("DiffviewFileHistory .")
end
lset("n", "<leader>gh", _37_, { desc = "Diffview repo log" })
local function _38_()
  return require("hover").open()
end
lset("n", "P", _38_, { desc = "Hover" })
local function _39_()
  return require("workspace.ts-expand").step()
end
lset("n", "<C-S-P>", _39_, { desc = "Expand TS type one level deeper" })
local function _40_()
  return require("conform").format({ lsp_format = "fallback" })
end
return lset({ "n", "x" }, "<leader>cf", _40_, { desc = "Format" })
