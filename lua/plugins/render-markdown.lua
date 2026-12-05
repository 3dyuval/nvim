-- [nfnl] fnl/plugins/render-markdown.fnl
local function _1_(_, opts)
  return require("render-markdown").setup(opts)
end
return { { "MeanderingProgrammer/render-markdown.nvim", config = _1_ } }
