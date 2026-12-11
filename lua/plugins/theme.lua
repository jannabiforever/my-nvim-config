return {
  -- light style, no background of its own: the terminal's translucent background shows through
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "day",
      transparent = true,
      styles = { sidebars = "transparent", floats = "transparent" },
      on_highlights = function(hl, c)
        -- inlay hints: faded theme blue, no grey block behind them
        hl.LspInlayHint = { fg = require("tokyonight.util").blend_bg(c.blue, 0.5), italic = true }
      end,
    },
  },
  -- <leader>: toggles inlay hints instead of opening command history (still on <leader>sc)
  { "folke/snacks.nvim", keys = { { "<leader>:", false } } },
}
