-- [nfnl] fnl/plugins/conform.fnl
local function prettier_cwd(self, ctx)
  local tsdir = (ctx.filename:find("/gc/[^/]*web[^/]*/") and vim.fs.root(ctx.filename, "tsconfig.json"))
  if tsdir then
    return vim.fs.dirname(tsdir)
  else
    return require("conform.util").root_file({
      ".prettierrc",
      ".prettierrc.json",
      ".prettierrc.cjs",
      "prettier.config.js",
      "package.json",
      ".git",
    })(self, ctx)
  end
end
local function _2_(_, ctx)
  return not vim.startswith(ctx.filename, vim.fn.stdpath("config"))
end
return {
  "stevearc/conform.nvim",
  dependencies = { "mason-org/mason.nvim" },
  opts = {
    default_format_opts = { timeout_ms = 3000, lsp_format = "fallback", async = false, quiet = false },
    formatters_by_ft = {
      lua = { "luafmt" },
      fennel = { "fnlfmt" },
      dts = { "zmk_keymap_formatter" },
      dtsi = { "zmk_keymap_formatter" },
      elixir = { "mix" },
      typescript = { "prettier" },
      javascript = { "prettier" },
      typescriptreact = { "prettier" },
      javascriptreact = { "prettier" },
      html = { "prettier" },
      vue = { "prettier" },
      css = { "prettier" },
      scss = { "prettier" },
    },
    formatters = {
      prettier = { cwd = prettier_cwd, require_cwd = false },
      fnlfmt = { command = vim.fn.expand("~/.luarocks/bin/fnlfmt"), condition = _2_ },
      luafmt = { command = "luafmt", args = { "--indent-count", "2", "--stdin" }, stdin = true },
      zmk_keymap_formatter = {
        command = (vim.fn.stdpath("config") .. "/scripts/format-zmk.py"),
        stdin = true,
        args = {},
      },
    },
  },
}
