-- [nfnl] fnl/workspace/meta/init.fnl
local M = {}
local dispatch = require("workspace.meta.dispatch")
local m = require("mochi")
local source = require("workspace.meta.source")
local config = { root = source.default_root }
local function item_prefix(p)
  if p.present then
    return " "
  else
    return " "
  end
end
local function Row(p, on_select)
  local hovered = m.signal(false)
  local function _2_()
    if hovered() then
      return "\226\150\142"
    else
      return " "
    end
  end
  local function _4_()
    if hovered() then
      return "MochiSelectedBar"
    else
      return nil
    end
  end
  local function _6_()
    if hovered() then
      return "\226\128\186 open "
    else
      return ""
    end
  end
  local function _8_()
    return on_select(p)
  end
  local function _9_()
    if hovered() then
      return "MochiSelected"
    else
      return nil
    end
  end
  return m.button({
    m.flex({
      m.inline({ _2_, style = _4_ }),
      m.block({ (item_prefix(p) .. p.name), grow = 1, basis = 0 }),
      m.inline(_6_, "MochiMuted"),
      padding_left = 1,
      padding_right = 1,
    }),
    width = "full",
    on_press = _8_,
    on_hover = hovered,
    style = _9_,
  })
end
local function open()
  local root = (source.find_root() or config.root)
  local projects = source.load(root)
  if 0 == #projects then
    return vim.notify(("metaview: no projects in " .. root .. "/.meta"), vim.log.levels.WARN)
  else
    local win = _G.Mochi.window({
      position = "float",
      width = 0,
      height = 0,
      border = "none",
      minimal = true,
      enter = true,
      backdrop = false,
    })
    local view = _G.Mochi.view(win, { hide_cursor = true, snap = true })
    local on_select
    local function _11_(p)
      view:destroy()
      win:close()
      return dispatch.run(p.name)
    end
    on_select = _11_
    local column = { m.block({ "Repos", style = "MochiTitle", padding_bottom = 1 }) }
    for _, p in ipairs(projects) do
      table.insert(column, Row(p, on_select))
    end
    local function _12_()
      return view:destroy()
    end
    win:on("WinClosed", _12_, { win = true })
    local function _13_()
      view:destroy()
      return win:close()
    end
    win:map("n", "q", _13_, { desc = "close" })
    local function _14_()
      view:destroy()
      win:close()
      return open()
    end
    win:map("n", "r", _14_, { desc = "reload" })
    local function _15_()
      return math.min(72, (view:columns() - 4))
    end
    local function _16_()
      return view:rows()
    end
    return view:render(
      m.flex({
        m.block({ column, width = _15_ }),
        direction = "column",
        justify = "center",
        align = "center",
        height = _16_,
      })
    )
  end
end
local function setup(opts)
  if opts then
    for k, v in pairs(opts) do
      config[k] = v
    end
    return nil
  else
    return nil
  end
end
local function reload()
  return open()
end
M.setup = setup
M.open = open
M.reload = reload
return M
