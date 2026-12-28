-- Side panels live on the right: the explorer (project panel) here,
-- shell terminals in lua/panels.lua.
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            layout = { layout = { position = "right" } },
            -- Zed project panel: % creates a file (same as the default `a`)
            win = { list = { keys = { ["%"] = "explorer_add" } } },
          },
        },
      },
    },
  },
}
