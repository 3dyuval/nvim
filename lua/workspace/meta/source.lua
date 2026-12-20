-- [nfnl] fnl/workspace/meta/source.fnl
local M = {}
local default_root = vim.fn.expand("~/learn")
local function read_file(path)
  local fd = vim.uv.fs_open(path, "r", 420)
  if fd then
    local stat = vim.uv.fs_fstat(fd)
    local data = vim.uv.fs_read(fd, stat.size, 0)
    vim.uv.fs_close(fd)
    return data
  else
    return nil
  end
end
local function normalize_entry(name, value, root)
  local repo
  if type(value) == "string" then
    repo = value
  elseif type(value) == "table" then
    repo = value.repo
  else
    repo = nil
  end
  local path = (root .. "/" .. name)
  local present = (nil ~= vim.uv.fs_stat(path))
  return { name = name, path = path, repo = repo, present = present }
end
local function find_root(_3fstart)
  return vim.fs.root((_3fstart or vim.fn.getcwd()), { ".meta" })
end
local function load(_3froot)
  local root = (_3froot or find_root() or default_root)
  local meta_path = (root .. "/.meta")
  local raw = read_file(meta_path)
  if not raw then
    return {}
  else
    local ok, parsed = pcall(vim.json.decode, raw)
    if not ok or not parsed or not parsed.projects then
      return {}
    else
      local out = {}
      for name, value in pairs(parsed.projects) do
        table.insert(out, normalize_entry(name, value, root))
      end
      local function _3_(a, b)
        return (a.name < b.name)
      end
      table.sort(out, _3_)
      return out
    end
  end
end
M.load = load
M.find_root = find_root
M.default_root = default_root
return M
