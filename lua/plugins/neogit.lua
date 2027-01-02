-- [nfnl] fnl/plugins/neogit.fnl
local function conflict_popup()
  return require("utils.neogit-commands").create_conflict_popup()
end
local function on_status_buffer(_1_)
  local buf = _1_.buf
  vim.keymap.set("n", "D", conflict_popup, { buffer = buf, desc = "File resolution popup", nowait = true })
  pcall(vim.keymap.del, "n", "m", { buffer = buf })
  return nil
end
local function on_rebase_buffer(_2_)
  local buf = _2_.buf
  return vim.keymap.set("n", "z", "u", { buffer = buf, desc = "Undo" })
end
local function log_popup(popup)
  for _, arg in ipairs(popup.state.args) do
    if (arg.type == "switch") and ((arg.cli == "graph") or (arg.cli == "color") or (arg.cli == "decorate")) then
      arg.enabled = true
    else
    end
  end
  return nil
end
local function rebase_popup(popup)
  popup:switch("g", "Xtheirs", "Accept theirs on conflicts", { cli_prefix = "-" })
  popup:switch("p", "Xours", "Accept ours on conflicts", { cli_prefix = "-" })
  return nil
end
local function _4_(_, opts)
  require("utils.neogit-commands").setup()
  vim.api.nvim_create_autocmd("FileType", { pattern = "NeogitStatus", callback = on_status_buffer })
  vim.api.nvim_create_autocmd("FileType", { pattern = "NeogitRebaseTodo", callback = on_rebase_buffer })
  return require("neogit").setup(opts)
end
local function _5_()
  return vim.api.nvim_feedkeys(":Git", "t", false)
end
return {
  "NeogitOrg/neogit",
  cmd = { "Neogit", "NeogitResetState", "NeogitConflictResolve" },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "dlyongemallo/diffview-plus.nvim",
    "folke/snacks.nvim",
    "3dyuval/git-resolve-conflict.nvim",
  },
  config = _4_,
  opts = {
    graph_style = "kitty",
    console_timeout = 100,
    auto_show_console = true,
    auto_show_console_on = "error",
    filewatcher = { enabled = true, debounce_ms = 500 },
    integrations = { diffview = true, snacks = true, telescope = false },
    merge_editor = { kind = "auto" },
    commit_view = { kind = "vsplit" },
    log_view = { kind = "tab", use_diffview = true },
    autoinstall = true,
    builders = { NeogitLogPopup = log_popup, NeogitRebasePopup = rebase_popup },
    mappings = {
      popup = { M = "MergePopup", R = "RemotePopup", m = false },
      status = {
        s = "Stage",
        ["<leader>q"] = "Close",
        ["!"] = "Command",
        G = _5_,
        C = "InitRepo",
        D = conflict_popup,
        Q = false,
        m = false,
      },
      rebase_editor = {
        ["<M-e>"] = "MoveUp",
        ["<M-a>"] = "MoveDown",
        ["<M-p>"] = "Pick",
        ["<M-r>"] = "Reword",
        ["<M-s>"] = "Squash",
        ["<M-f>"] = "Fixup",
        ["<M-x>"] = "Execute",
        ["<M-d>"] = "Drop",
        ["<M-b>"] = "Break",
        b = false,
        d = false,
        e = false,
        f = false,
        gj = false,
        gk = false,
        p = false,
        r = false,
        s = false,
        x = false,
      },
    },
    auto_close_console = false,
  },
}
