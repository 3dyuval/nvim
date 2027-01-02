[{1 "3dyuval/colortweak.nvim"
  :lazy false
  :opts {}}
 {:url "https://gitlab.com/yuvddd/colortuner.nvim"
  :name :colortuner.nvim
  :cmd [:Colortuner
        :ColortunerPalette
        :ColortunerTune
        :ColortunerHue
        :ColortunerSaturation
        :ColortunerLightness]
  :keys [{1 :<leader>cW 2 "<cmd>Colortuner<cr>" :desc "Color tuner (auto)"}
         {1 :<leader>cp 2 "<cmd>ColortunerPalette<cr>" :desc "Color palette"}
         {1 :<leader>ch 2 "<cmd>ColortunerHue<cr>" :desc "Color hue"}
         {1 :<leader>cs 2 "<cmd>ColortunerSaturation<cr>" :desc "Color saturation"}
         {1 :<leader>cl 2 "<cmd>ColortunerLightness<cr>" :desc "Color lightness"}]
  :opts {:ui {:inline {:position :right :steps 9}
              :keys {:x_inc :i :x_dec :h :y_inc :e :y_dec :a}}}}
 {1 "NvChad/nvim-colorizer.lua"
  :event :BufReadPost
  :keys [{1 :<leader>ct 2 "<cmd>ColorizerToggle<cr>" :desc "Color highlight toggle"}]
  :opts {:user_default_options {:names false :css true :tailwind true}}}]
