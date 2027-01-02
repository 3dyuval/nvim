-- [nfnl] fnl/config/keymaps/terminal.fnl
local lset = vim.keymap.set
local function _1_()
  return require("workspace.kitty-send").send()
end
lset({ "n", "x" }, "<leader>rs", _1_, { desc = "Kitty: send line/selection" })
local function _2_()
  return require("workspace.kitty-send").open("hsplit")
end
lset("n", "<leader>rr", _2_, { desc = "Kitty: open runner (bottom)" })
local function _3_()
  return require("workspace.kitty-send").open("vsplit")
end
lset("n", "<leader>rR", _3_, { desc = "Kitty: open runner (right)" })
local function _4_()
  return require("workspace.pkg-scripts").pick()
end
lset("n", "<leader>rp", _4_, { desc = "Run package.json script -> quickfix" })
local function _5_()
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true), "n", false)
  local function _6_()
    return pcall(vim.api.nvim_win_close, win, false)
  end
  return vim.schedule(_6_)
end
lset("t", "<C-w>", _5_, { desc = "Close terminal window" })
lset("t", "\27[101;6u", "<C-\\><C-n><C-u>", { desc = "Scroll up in terminal" })
lset("t", "\27[97;6u", "<C-\\><C-n><C-d>", { desc = "Scroll down in terminal" })
for key, dir in pairs({
  ["<C-h>"] = "move_cursor_left",
  ["<C-a>"] = "move_cursor_down",
  ["<C-e>"] = "move_cursor_up",
  ["<C-i>"] = "move_cursor_right",
}) do
  local function _7_()
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true), "n", false)
    local function _8_()
      return require("smart-splits")[dir]()
    end
    return vim.schedule(_8_)
  end
  lset("t", key, _7_, { desc = ("Window " .. string.gsub(dir, "move_cursor_", "")) })
end
return nil
