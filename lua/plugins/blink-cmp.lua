-- [nfnl] fnl/plugins/blink-cmp.fnl
local js_ft = { "typescriptreact", "javascriptreact", "typescript", "javascript" }
local function in_string_or_comment_3f()
  local ok, hit
  local function _1_()
    local node = vim.treesitter.get_node()
    local found = false
    while node and not found do
      do
        local t = node:type()
        if t:match("string") or t:match("comment") then
          found = true
        else
        end
      end
      node = node:parent()
    end
    return found
  end
  ok, hit = pcall(_1_)
  return (ok and hit)
end
local function drop_region_snippets(_ctx, items)
  local function _3_(i)
    return not ((i.label == "#region") or (i.label == "#endregion"))
  end
  return vim.tbl_filter(_3_, items)
end
local function _4_()
  if vim.bo.filetype == "markdown" then
    return 3
  else
    return 1
  end
end
local function _6_()
  return not in_string_or_comment_3f()
end
local function _7_()
  if vim.fn.getcmdtype() == ":" then
    return { "cmdline" }
  else
    return {}
  end
end
local function _9_()
  return (vim.fn.getcmdtype() == ":")
end
return {
  { "rafamadriz/friendly-snippets", lazy = true },
  {
    "saghen/blink.cmp",
    enabled = true,
    dependencies = {
      "ribru17/blink-cmp-spell",
      "becknik/blink-cmp-luasnip-choice",
      "archie-judd/blink-cmp-words",
      { "saghen/blink.compat", version = "*", opts = {} },
      "L3MON4D3/LuaSnip",
    },
    opts = {
      snippets = { preset = "luasnip" },
      sources = {
        min_keyword_length = _4_,
        per_filetype = {
          sql = { "dadbod", "buffer" },
          markdown = { "lsp", "snippets", "buffer", "spell", "thesaurus" },
          elixir = { "lsp", "buffer", "snippets" },
          mysql = { "dadbod", "buffer" },
          plsql = { "dadbod", "buffer" },
          javascript = { "lsp", "path", "buffer" },
          javascriptreact = { "lsp", "path", "buffer" },
          typescript = { "lsp", "path", "snippets", "buffer" },
          typescriptreact = { "lsp", "path", "snippets", "buffer" },
          vue = { "lsp", "path", "snippets", "buffer" },
          html = { "lsp", "snippets", "path", "buffer" },
          css = { "lsp", "path", "buffer" },
          scss = { "lsp", "path", "buffer" },
          json = { "lsp", "path", "buffer" },
          sh = { "curl", "jq", "yq", "lsp", "path", "snippets", "buffer" },
          bash = { "curl", "jq", "yq", "lsp", "path", "snippets", "buffer" },
          zsh = { "curl", "jq", "yq", "lsp", "path", "snippets", "buffer" },
          amber = { "curl", "jq", "yq", "lsp", "path", "buffer" },
          gitcommit = { "commitlint", "snippets", "buffer", "path" },
          AvanteInput = { "avante_commands", "avante_mentions", "avante_files", "avante_shortcuts" },
        },
        providers = {
          snippets = { score_offset = 10, enabled = _6_, transform_items = drop_region_snippets },
          choice = { name = "LuaSnip Choice Nodes", module = "blink-cmp-luasnip-choice", opts = {} },
          lsp = {
            name = "lsp",
            enabled = true,
            module = "blink.cmp.sources.lsp",
            fallbacks = { "buffer" },
            score_offset = 20,
          },
          dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" },
          curl = { name = "curl", module = "blink.sources.curl" },
          jq = { name = "jq", module = "blink.sources.jq" },
          yq = { name = "yq", module = "blink.sources.jq" },
          commitlint = { name = "commitlint", module = "blink.sources.commitlint" },
          thesaurus = {
            name = "blink-cmp-words",
            module = "blink-cmp-words.thesaurus",
            opts = {
              score_offset = 0,
              definition_pointers = { "!", "&", "^" },
              similarity_pointers = { "&", "^" },
              similarity_depth = 2,
            },
          },
          dictionary = {
            name = "blink-cmp-words",
            module = "blink-cmp-words.dictionary",
            opts = { dictionary_search_threshold = 3, score_offset = 0, definition_pointers = { "!", "&", "^" } },
          },
          spell = { name = "Spell", module = "blink-cmp-spell", opts = {} },
          avante_commands = { name = "avante_commands", module = "blink.compat.source", score_offset = 90, opts = {} },
          avante_files = { name = "avante_files", module = "blink.compat.source", score_offset = 100, opts = {} },
          avante_mentions = { name = "avante_mentions", module = "blink.compat.source", score_offset = 1000, opts = {} },
          avante_shortcuts = {
            name = "avante_shortcuts",
            module = "blink.compat.source",
            score_offset = 1000,
            opts = {},
          },
        },
      },
      keymap = {
        preset = "default",
        ["<Tab>"] = {},
        ["<Up>"] = { "select_prev", "fallback" },
        ["<Down>"] = { "select_next", "fallback" },
        ["<CR>"] = { "accept", "snippet_forward", "fallback" },
        ["<C-CR>"] = { "fallback" },
      },
      cmdline = {
        enabled = true,
        sources = _7_,
        keymap = {
          preset = "none",
          ["<Up>"] = { "select_prev", "fallback" },
          ["<Down>"] = { "select_next", "fallback" },
          ["<Tab>"] = { "accept", "fallback" },
          ["<C-e>"] = { "cancel", "fallback" },
          ["<C-p>"] = { "select_prev", "fallback" },
          ["<C-n>"] = { "select_next", "fallback" },
        },
        completion = { list = { selection = { preselect = true } }, menu = { auto_show = _9_ } },
      },
      completion = {
        list = { selection = { auto_insert = false, preselect = false } },
        trigger = { show_on_insert = true, prefetch_on_insert = true, show_in_snippet = false },
        keyword = { range = "full" },
        accept = {
          auto_brackets = {
            enabled = true,
            default_brackets = { "(", ")" },
            kind_resolution = { enabled = true, blocked_filetypes = js_ft },
            semantic_token_resolution = { enabled = true, blocked_filetypes = js_ft, timeout_ms = 400 },
          },
        },
      },
    },
  },
}
