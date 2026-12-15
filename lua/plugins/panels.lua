-- Side panels live on the right: the explorer (project panel) here,
-- shell terminals in lua/panels.lua.
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = { layout = { layout = { position = "right" } } },
        },
      },
    },
  },
}
