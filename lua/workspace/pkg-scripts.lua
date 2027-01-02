-- [nfnl] fnl/workspace/pkg-scripts.fnl
local M = {}
local function find_package_json(start)
  local found = vim.fs.find("package.json", { upward = true, type = "file", path = start })
  return found[1]
end
local function detect_pm(dir)
  if 1 == vim.fn.filereadable((dir .. "/bun.lockb")) then
    return { "bun", "run" }
  elseif 1 == vim.fn.filereadable((dir .. "/bun.lock")) then
    return { "bun", "run" }
  elseif 1 == vim.fn.filereadable((dir .. "/pnpm-lock.yaml")) then
    return { "pnpm", "run" }
  elseif 1 == vim.fn.filereadable((dir .. "/yarn.lock")) then
    return { "yarn", "run" }
  else
    return { "npm", "run" }
  end
end
local function read_scripts(pkg_path)
  local ok, data = pcall(vim.fn.readfile, pkg_path)
  if ok then
    local ok2, parsed = pcall(vim.json.decode, table.concat(data, "\n"))
    if ok2 and parsed and parsed.scripts then
      return parsed.scripts, vim.fs.dirname(pkg_path)
    else
      return nil
    end
  else
    return nil
  end
end
local efm = table.concat(
  {
    "%f(%l\\,%c): %t%*[a-z] %m",
    "%f:%l:%c: %t%*[a-z] %m",
    "%.%#at %*[^ ](%f:%l:%c)",
    "%.%#at %f:%l:%c",
    "\226\157\175 %f:%l:%c",
    " \226\157\175 %f:%l:%c",
    "%-G%.%#",
  },
  ","
)
local function anchor_dir(dir, script_cmd)
  local sub = (script_cmd and script_cmd:match("^%s*cd%s+([^%s&|;]+)"))
  if sub then
    return vim.fs.normalize((dir .. "/" .. sub))
  else
    return dir
  end
end
local function vitest_cmd_3f(script_cmd)
  return (script_cmd and (script_cmd:find("vitest") or script_cmd:find("vite test")))
end
local function status__3esigil(status)
  if status == "passed" then
    return { "\226\156\147", "I" }
  elseif status == "failed" then
    return { "\226\156\151", "E" }
  elseif status == "skipped" then
    return { "\226\151\139", "W" }
  elseif status == "pending" then
    return { "\226\151\139", "W" }
  elseif status == "todo" then
    return { "\226\151\139", "W" }
  else
    local _ = status
    return { "\194\183", "W" }
  end
end
local function vitest_json__3eitems(data, _anchor)
  local items = {}
  for _, suite in ipairs((data.testResults or {})) do
    for _0, a in ipairs((suite.assertionResults or {})) do
      local loc = (a.location or { line = 1, column = 1 })
      local _let_6_ = status__3esigil(a.status)
      local glyph = _let_6_[1]
      local qtype = _let_6_[2]
      local name = (a.fullName or "")
      local dur
      if a.duration then
        dur = string.format(" %dms", a.duration)
      else
        dur = ""
      end
      local fail_msg
      if a.status == "failed" then
        local m
        local _9_
        do
          local t_8_ = a.failureMessages
          if nil ~= t_8_ then
            t_8_ = t_8_[1]
          else
          end
          _9_ = t_8_
        end
        m = (_9_ or "")
        fail_msg = (" \226\128\148 " .. (m:match("^[^\n]+") or m))
      else
        fail_msg = nil
      end
      table.insert(
        items,
        {
          filename = suite.name,
          lnum = (loc.line or 1),
          col = (loc.column or 1),
          type = qtype,
          text = (glyph .. " " .. name .. dur .. (fail_msg or "")),
        }
      )
    end
  end
  return items
end
local function count_by_type(items)
  local e = 0
  local w = 0
  local i = 0
  for _, it in ipairs(items) do
    local case_12_ = it.type
    if case_12_ == "E" then
      e = (e + 1)
    elseif case_12_ == "W" then
      w = (w + 1)
    else
      local _0 = case_12_
      i = (i + 1)
    end
  end
  return e, w, i
end
local function finish(title, items, exit_code)
  vim.fn.setqflist({}, " ", { title = title, items = items })
  if #items > 0 then
    local e, w, i = count_by_type(items)
    vim.cmd("copen")
    local function _14_()
      if e > 0 then
        return vim.log.levels.WARN
      else
        return vim.log.levels.INFO
      end
    end
    return vim.notify(string.format("%s: %d passed, %d failed, %d skipped", title, i, e, w), _14_())
  else
    return vim.notify((title .. ": done (exit " .. exit_code .. ", no tests)"), vim.log.levels.WARN)
  end
end
local function run_vitest(pm, dir, script, title, env)
  local json_path = vim.fn.tempname()
  local cmd = { pm[1], pm[2], script, "--", "--reporter=json", ("--outputFile=" .. json_path), "--no-color" }
  local function _16_(out)
    local ok, raw = pcall(vim.fn.readfile, json_path)
    local ok2, data
    if ok then
      ok2, data = pcall(vim.json.decode, table.concat(raw, "\n"))
    else
      ok2, data = false, nil
    end
    vim.fn.delete(json_path)
    if not ok2 then
      return vim.notify((title .. ": could not parse JSON report (exit " .. out.code .. ")"), vim.log.levels.WARN)
    else
      return finish(title, vitest_json__3eitems(data, dir), out.code)
    end
  end
  return vim.system(cmd, { cwd = dir, text = true, env = env }, vim.schedule_wrap(_16_))
end
local function run_generic(pm, dir, script, script_cmd, title, env)
  local cmd = { pm[1], pm[2], script }
  local anchor = anchor_dir(dir, script_cmd)
  local function _19_(out)
    local lines = vim.split(((out.stdout or "") .. "\n" .. (out.stderr or "")), "\n")
    local save_efm = vim.o.errorformat
    vim.o.errorformat = efm
    vim.cmd(("lcd " .. vim.fn.fnameescape(anchor)))
    vim.fn.setqflist({}, " ", { title = title, lines = lines })
    vim.o.errorformat = save_efm
    local n = vim.fn.getqflist({ size = 1 }).size
    if n > 0 then
      vim.cmd("copen")
      return vim.notify((title .. ": " .. n .. " qf entries"))
    else
      local function _20_()
        if out.code == 0 then
          return vim.log.levels.INFO
        else
          return vim.log.levels.WARN
        end
      end
      return vim.notify((title .. ": done (exit " .. out.code .. ", no matches)"), _20_())
    end
  end
  return vim.system(cmd, { cwd = dir, text = true, env = env }, vim.schedule_wrap(_19_))
end
local function run_script(pm, dir, script, script_cmd)
  local title = (pm[1] .. " " .. pm[2] .. " " .. script)
  local env = vim.fn.environ()
  env.NO_COLOR = "1"
  env.FORCE_COLOR = "0"
  vim.notify(("Running: " .. title), vim.log.levels.INFO)
  if vitest_cmd_3f(script_cmd) then
    return run_vitest(pm, dir, script, title, env)
  else
    return run_generic(pm, dir, script, script_cmd, title, env)
  end
end
local function runner_cmd(pm)
  local case_23_ = pm[1]
  if case_23_ == "bun" then
    return { "bunx" }
  elseif case_23_ == "pnpm" then
    return { "pnpm", "dlx" }
  elseif case_23_ == "yarn" then
    return { "yarn", "dlx" }
  else
    local _ = case_23_
    return { "npx" }
  end
end
M["file-to-qf"] = function(test_file)
  local dir = (
    vim.fs.root(test_file, { "vitest.config.ts", "vitest.config.js", "vite.config.ts", "package.json" })
    or vim.fn.getcwd()
  )
  local pm = detect_pm(dir)
  local title = ("vitest " .. vim.fn.fnamemodify(test_file, ":."))
  local env = vim.fn.environ()
  local json_path = vim.fn.tempname()
  local runner = runner_cmd(pm)
  local cmd = vim.list_extend(
    vim.deepcopy(runner),
    { "vitest", "run", test_file, "--reporter=json", ("--outputFile=" .. json_path), "--no-color" }
  )
  env.NO_COLOR = "1"
  env.FORCE_COLOR = "0"
  vim.notify(("Running: " .. title), vim.log.levels.INFO)
  local function _25_(out)
    local ok, raw = pcall(vim.fn.readfile, json_path)
    local ok2, data
    if ok then
      ok2, data = pcall(vim.json.decode, table.concat(raw, "\n"))
    else
      ok2, data = false, nil
    end
    vim.fn.delete(json_path)
    if not ok2 then
      return vim.notify((title .. ": could not parse JSON report (exit " .. out.code .. ")"), vim.log.levels.WARN)
    else
      return finish(title, vitest_json__3eitems(data, dir), out.code)
    end
  end
  return vim.system(cmd, { cwd = dir, text = true, env = env }, vim.schedule_wrap(_25_))
end
M.pick = function()
  local buf_dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  local start
  if buf_dir and (buf_dir ~= "") then
    start = buf_dir
  else
    start = vim.fn.getcwd()
  end
  local pkg = find_package_json(start)
  if not pkg then
    return vim.notify("No package.json found", vim.log.levels.WARN)
  else
    local scripts, dir = read_scripts(pkg)
    if not scripts then
      return vim.notify("package.json has no scripts", vim.log.levels.WARN)
    else
      local pm = detect_pm(dir)
      local items = {}
      for name, cmd in pairs(scripts) do
        table.insert(items, { text = name, cmd = cmd })
      end
      local function _29_(a, b)
        return (a.text < b.text)
      end
      table.sort(items, _29_)
      local function _30_(item, _)
        return { { item.text, "SnacksPickerLabel" }, { ("  " .. (item.cmd or "")), "SnacksPickerComment" } }
      end
      local function _31_(picker, item)
        picker:close()
        if item and item.text then
          return run_script(pm, dir, item.text, item.cmd)
        else
          return nil
        end
      end
      return Snacks.picker.pick({ source = "pkg_scripts", items = items, format = _30_, confirm = _31_ })
    end
  end
end
return M
