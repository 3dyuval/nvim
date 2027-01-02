-- [nfnl] fnl/config/keymaps/git.fnl
local _local_1_ = require("config.keymaps.register")
local register = _local_1_.register
local git = require("utils.git")
local map = vim.keymap.set
local function gitsigns(name, ...)
  local args = { ... }
  local function _2_()
    return require("gitsigns")[name](unpack(args))
  end
  return _2_
end
register(
  "<leader>g",
  {
    d = { cmd = "<Cmd>DiffBandit git<CR>", desc = "DiffBandit worktree diff" },
    D = { cmd = "<Cmd>DiffBandit commit<CR>", desc = "DiffBandit commit panel" },
    f = { cmd = "<Cmd>DiffBandit log -- %<CR>", desc = "File history (current)" },
    F = { cmd = "<Cmd>DiffBandit current<CR>", desc = "Current file vs index" },
    G = { cmd = "<Cmd>DiffBandit branches<CR>", desc = "Branches / divergence" },
    z = { cmd = git.lazygit_root, desc = "Lazygit (Root Dir)" },
    Z = { cmd = git.lazygit_cwd, desc = "Lazygit (cwd)" },
    b = { cmd = git.git_branches_picker, desc = "Git branches (all)" },
    B = { cmd = git.git_branches_file_picker, desc = "Checkout file from branch" },
    ["!"] = { cmd = gitsigns("diffthis", "~"), desc = "Diff This ~" },
    ["?"] = { cmd = gitsigns("blame_line", { full = true }), desc = "Blame Line" },
  }
)
map("n", "]H", gitsigns("nav_hunk", "last"), { desc = "Last Hunk" })
return map("n", "[H", gitsigns("nav_hunk", "first"), { desc = "First Hunk" })
