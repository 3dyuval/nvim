-- [nfnl] fnl/plugins/noice.fnl
local rounded = { style = "rounded", padding = { 0, 1 } }
return {
  "folke/noice.nvim",
  event = "VeryLazy",
  keys = {
    { "<leader>sn", false },
    { "<leader>snl", false },
    { "<leader>snh", false },
    { "<leader>sna", false },
    { "<leader>snd", false },
    { "<leader>snt", false },
    { "<c-f>", false, mode = "n" },
  },
  opts = {
    cmdline = { view = "cmdline_popup" },
    views = {
      cmdline_popup = {
        relative = "editor",
        position = { row = -2, col = "50%" },
        size = { min_width = 60, width = "auto", height = "auto" },
        border = rounded,
      },
      cmdline_popupmenu = {
        relative = "editor",
        position = { row = -5, col = "50%" },
        size = { width = "auto", height = "auto", max_height = 10 },
        border = rounded,
      },
      mini = { relative = "editor", position = { row = -1, col = "100%" }, align = "message-right" },
      popup = { relative = "editor", position = { row = -10, col = "50%" } },
      confirm = { relative = "editor", position = { row = -8, col = "50%" } },
      hover = { relative = "cursor", position = { row = 1, col = 0 } },
      input = {
        relative = "editor",
        position = { row = -2, col = "50%" },
        size = { min_width = 60, width = "auto", height = "auto" },
        border = rounded,
      },
    },
    presets = { bottom_search = true, long_message_to_split = true, command_palette = false, inc_rename = false },
    popupmenu = { enabled = false },
    routes = { { filter = { event = "msg_show", kind = "emsg", find = "E21" }, opts = { skip = true } } },
    lsp = {
      override = {
        ["cmp.entry.get_documentation"] = false,
        ["vim.lsp.util.convert_input_to_markdown_lines"] = false,
        ["vim.lsp.util.stylize_markdown"] = false,
      },
    },
    commands = {
      all = {
        view = "split",
        opts = { enter = true, format = "details" },
        filter = {},
        filter_opts = { reverse = true },
      },
    },
  },
}
