-- [nfnl] fnl/workspace/meta/dispatch.fnl
local M = {}
local source = require("workspace.meta.source")
local function find(name, projects)
  local hit = nil
  for _, p in ipairs(projects) do
    if hit then
      break
    end
    if p.name == name then
      hit = p
    else
    end
  end
  return hit
end
local function run(name)
  local projects = source.load()
  local p = find(name, projects)
  if not p then
    return vim.notify(("metaview: no project " .. name), vim.log.levels.WARN)
  elseif not p.present then
    return vim.notify(("metaview: " .. name .. " not cloned at " .. p.path), vim.log.levels.WARN)
  else
    vim.cmd(("tcd " .. vim.fn.fnameescape(p.path)))
    return vim.cmd("edit .")
  end
end
M.run = run
return M
