-- [nfnl] fnl/plugins/dap.fnl
local js_filetypes = { "javascript", "typescript", "javascriptreact", "typescriptreact" }
local function setup_virtual_text()
  local function _1_(variable, _buf, _stackframe, _node, options)
    if options.virt_text_pos == "inline" then
      return (" = " .. variable.value)
    else
      return (variable.name .. " = " .. variable.value)
    end
  end
  local _3_
  if vim.fn.has("nvim-0.10") == 1 then
    _3_ = "inline"
  else
    _3_ = "eol"
  end
  return require("nvim-dap-virtual-text").setup({
    enabled = true,
    enabled_commands = true,
    highlight_changed_variables = true,
    show_stop_reason = true,
    only_first_definition = true,
    display_callback = _1_,
    virt_text_pos = _3_,
    all_frames = false,
    all_references = false,
    commented = false,
    highlight_new_as_changed = false,
    virt_lines = false,
  })
end
local function js_debug_adapter(path)
  return {
    type = "server",
    host = "localhost",
    port = "${port}",
    executable = { command = "node", args = { path, "${port}" } },
  }
end
local function prompt_url()
  local co = coroutine.running()
  local function _5_()
    local function _6_(url)
      if url and (url ~= "") then
        return coroutine.resume(co, url)
      else
        return nil
      end
    end
    return vim.ui.input({ prompt = "Enter URL: ", default = "http://localhost:3000" }, _6_)
  end
  return coroutine.create(_5_)
end
local function _chrome_configs()
  return {
    {
      type = "pwa-chrome",
      request = "launch",
      name = "Launch & Debug Chrome",
      url = prompt_url,
      webRoot = vim.fn.getcwd(),
      protocol = "inspector",
      sourceMaps = true,
      userDataDir = false,
    },
  }
end
local function node_configs()
  return {
    {
      name = "Debug current file (node)",
      type = "pwa-node",
      request = "launch",
      program = "${file}",
      cwd = "${fileDirname}",
      sourceMaps = true,
      skipFiles = { "<node_internals>/**", "**/node_modules/**" },
    },
  }
end
local function load_launch_json(dap)
  local path = (vim.fn.getcwd() .. "/.vscode/launch.json")
  if vim.fn.filereadable(path) ~= 0 then
    dap.configurations.javascript = {}
    dap.configurations.typescript = {}
    local ok, err
    local function _8_()
      return require("dap.ext.vscode").load_launchjs(
        path,
        { ["pwa-node"] = js_filetypes, ["pwa-chrome"] = js_filetypes, node = { "javascript", "typescript" } }
      )
    end
    ok, err = pcall(_8_)
    if not ok then
      local msg = tostring(err)
      if msg:match("json") or msg:match("parse") then
        return vim.notify(
          ("DAP: JSON parsing error in launch.json. Try using JSON5 syntax or check for syntax errors.\nError: " .. msg),
          vim.log.levels.ERROR
        )
      else
        return vim.notify(("DAP: Failed to load launch.json: " .. msg), vim.log.levels.WARN)
      end
    else
      return nil
    end
  else
    return nil
  end
end
local function override_chrome_executable(dap)
  local chrome_path
  if vim.fn.has("mac") == 1 then
    chrome_path = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  else
    chrome_path = "/usr/bin/chromium"
  end
  local user_data_dir = (os.getenv("LOCALDATADIR") or "/tmp/chrome-debug-profile")
  if vim.fn.executable(chrome_path) == 0 then
    return vim.notify(("DAP: Chrome not found at " .. chrome_path), vim.log.levels.WARN)
  else
    for _, ft in ipairs({ "javascript", "typescript" }) do
      for _0, config in pairs((dap.configurations[ft] or {})) do
        if (config.type == "pwa-chrome") and not config.runtimeExecutable then
          config.runtimeExecutable = chrome_path
          config.runtimeArgs = (config.runtimeArgs or {})
          vim.list_extend(config.runtimeArgs, { ("--user-data-dir=" .. user_data_dir), "--ignore-certificate-errors" })
        else
        end
      end
    end
    return nil
  end
end
local function setup_ui(dap, ui)
  local function _15_()
    return ui.setup({
      mappings = {
        edit = "m",
        expand = { "<CR>", "<2-LeftMouse>" },
        open = "g",
        remove = "d",
        repl = "y",
        toggle = "s",
      },
    })
  end
  vim.schedule(_15_)
  for name, sign in pairs({
    DapBreakpoint = { text = "\240\159\144\158", texthl = "DiagnosticError" },
    DapBreakpointCondition = { text = "\240\159\148\182", texthl = "DiagnosticWarn" },
    DapBreakpointRejected = { text = "\240\159\154\171", texthl = "DiagnosticError" },
    DapLogPoint = { text = "\240\159\147\157", texthl = "DiagnosticInfo" },
    DapStopped = { text = "\226\150\182\239\184\143", texthl = "DiagnosticOk", linehl = "DapStoppedLine" },
  }) do
    vim.fn.sign_define(name, sign)
  end
  vim.api.nvim_set_hl(0, "DapStoppedLine", { bg = "#2d3748" })
  local function _16_()
    return ui.open()
  end
  dap.listeners.before.attach.dapui_config = _16_
  local function _17_()
    return ui.open()
  end
  dap.listeners.before.launch.dapui_config = _17_
  local function _18_()
    return ui.close()
  end
  dap.listeners.before.event_terminated.dapui_config = _18_
  local function _19_()
    return ui.close()
  end
  dap.listeners.before.event_exited.dapui_config = _19_
  return nil
end
local function setup_keymaps(dap, ui)
  local function _21_()
    return dap.toggle_breakpoint()
  end
  local function _22_()
    return dap.continue()
  end
  local function _23_()
    return dap.step_into()
  end
  local function _24_()
    return dap.step_over()
  end
  local function _25_()
    return dap.step_out()
  end
  local function _26_()
    return dap.repl.open()
  end
  local function _27_()
    return dap.run_last()
  end
  local function _28_()
    dap.terminate()
    return ui.close()
  end
  for lhs, _20_ in pairs({
    ["<leader>dd"] = { _21_, "Toggle Breakpoint" },
    ["<leader>dc"] = { _22_, "Continue" },
    ["<leader>di"] = { _23_, "Step Into" },
    ["<leader>do"] = { _24_, "Step Over" },
    ["<leader>du"] = { _25_, "Step Out" },
    ["<leader>dr"] = { _26_, "Open REPL" },
    ["<leader>dl"] = { _27_, "Run Last" },
    ["<leader>dq"] = { _28_, "Terminate" },
  }) do
    local rhs = _20_[1]
    local desc = _20_[2]
    vim.keymap.set("n", lhs, rhs, { desc = desc })
  end
  return nil
end
local function config()
  local dap = require("dap")
  local ui = require("dapui")
  local js_debug_path = (vim.fn.stdpath("data") .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js")
  local json5_ok, json5 = pcall(require, "json5")
  require("mason-nvim-dap").setup({ ensure_installed = { "js-debug-adapter" }, automatic_installation = true })
  dap.set_log_level("TRACE")
  if json5_ok then
    require("dap.ext.vscode")["json_decode"] = json5.parse
  else
  end
  setup_virtual_text()
  if vim.fn.filereadable(js_debug_path) == 0 then
    return vim.notify(("DAP: js-debug-adapter not found at " .. js_debug_path), vim.log.levels.ERROR)
  else
    dap.adapters["pwa-node"] = js_debug_adapter(js_debug_path)
    dap.adapters["pwa-chrome"] = js_debug_adapter(js_debug_path)
    dap.configurations.typescript = node_configs()
    dap.configurations.javascript = dap.configurations.typescript
    load_launch_json(dap)
    local function _30_()
      return override_chrome_executable(dap)
    end
    vim.defer_fn(_30_, 100)
    setup_ui(dap, ui)
    return setup_keymaps(dap, ui)
  end
end
local function _32_()
  if os.execute("./install.sh") ~= 0 then
    return vim.notify("lua-json5 build failed, falling back to regular JSON", vim.log.levels.WARN)
  else
    return nil
  end
end
return {
  { "Joakker/lua-json5", build = _32_, event = "VeryLazy" },
  {
    "mfussenegger/nvim-dap",
    cmd = { "DapContinue", "DapToggleBreakpoint", "DapStepInto", "DapStepOver", "DapStepOut", "DapTerminate" },
    keys = {
      { "<leader>dd", desc = "Toggle Breakpoint" },
      { "<leader>dc", desc = "Continue" },
      { "<leader>di", desc = "Step Into" },
      { "<leader>do", desc = "Step Over" },
      { "<leader>du", desc = "Step Out" },
      { "<leader>dr", desc = "Open REPL" },
      { "<leader>dl", desc = "Run Last" },
      { "<leader>dq", desc = "Terminate" },
    },
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
      "Joakker/lua-json5",
      "jay-babu/mason-nvim-dap.nvim",
    },
    config = config,
  },
}
