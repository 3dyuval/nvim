-- [nfnl] fnl/plugins/color-picker.fnl
return {
  { "3dyuval/colortweak.nvim", opts = {}, lazy = false },
  {
    url = "https://gitlab.com/yuvddd/colortuner.nvim",
    name = "colortuner.nvim",
    cmd = {
      "Colortuner",
      "ColortunerPalette",
      "ColortunerTune",
      "ColortunerHue",
      "ColortunerSaturation",
      "ColortunerLightness",
    },
    keys = {
      { "<leader>cW", "<cmd>Colortuner<cr>", desc = "Color tuner (auto)" },
      { "<leader>cp", "<cmd>ColortunerPalette<cr>", desc = "Color palette" },
      { "<leader>ch", "<cmd>ColortunerHue<cr>", desc = "Color hue" },
      { "<leader>cs", "<cmd>ColortunerSaturation<cr>", desc = "Color saturation" },
      { "<leader>cl", "<cmd>ColortunerLightness<cr>", desc = "Color lightness" },
    },
    opts = {
      ui = { inline = { position = "right", steps = 9 }, keys = { x_inc = "i", x_dec = "h", y_inc = "e", y_dec = "a" } },
    },
  },
  {
    "NvChad/nvim-colorizer.lua",
    event = "BufReadPost",
    keys = { { "<leader>ct", "<cmd>ColorizerToggle<cr>", desc = "Color highlight toggle" } },
    opts = { user_default_options = { css = true, tailwind = true, names = false } },
  },
}
