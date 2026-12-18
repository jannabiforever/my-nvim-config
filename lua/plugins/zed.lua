-- Zed(vim 모드) 기본 키맵에 맞추기 위한 플러그인 쪽 조정. 키맵 본체는 lua/zed.lua.
return {
  -- Zed vim은 H/L이 vim 기본(화면 맨 위/아래)이다. 버퍼 이동은 gt/gT, [b/]b로.
  {
    "akinsho/bufferline.nvim",
    keys = {
      { "<S-h>", false },
      { "<S-l>", false },
    },
  },

  -- LSP: Zed vim처럼 nvim 기본 gr 계열(grn/grr/gra/gri/grt)을 살리려고 LazyVim의 `gr`(nowait)을 끈다.
  -- 참조 찾기는 Zed와 같은 gA, 또는 grr.
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      opts.servers["*"] = opts.servers["*"] or {}
      local keys = opts.servers["*"].keys or {}
      keys[#keys + 1] = { "gr", false }
      opts.servers["*"].keys = keys
    end,
  },

  -- ]c/[c는 Zed처럼 git hunk 이동으로 쓴다 (LazyVim은 treesitter class 이동). class는 ]C/[C 그대로.
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    opts = function(_, opts)
      local keys = vim.tbl_get(opts, "move", "keys") or {}
      if keys.goto_next_start then
        keys.goto_next_start["]c"] = nil
      end
      if keys.goto_previous_start then
        keys.goto_previous_start["[c"] = nil
      end
    end,
  },

  -- Zed vim의 surround: ys{motion}{char}, cs{old}{new}, ds{char}, 비주얼 S{char}.
  {
    "kylechui/nvim-surround",
    version = "^4.0.0",
    event = "VeryLazy",
  },
  -- 비주얼 모드 S는 surround에 넘긴다 (flash treesitter는 노멀/오퍼레이터 모드 S로 계속 사용).
  {
    "folke/flash.nvim",
    keys = {
      { "S", mode = "x", false },
    },
  },

  -- Zed vim 비주얼 g a(editor::SelectAllMatches): 선택한 텍스트의 모든 일치 항목에 멀티 커서.
  -- 커서가 여럿일 때 노멀 모드 <esc>로 해제 (비주얼에서는 <esc> 두 번).
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    keys = {
      { "ga", function() require("multicursor-nvim").matchAllAddCursors() end, mode = "x", desc = "Select All Matches (Zed g a)" },
    },
    config = function()
      local mc = require("multicursor-nvim")
      mc.setup()
      mc.addKeymapLayer(function(layerSet)
        layerSet("n", "<esc>", function()
          if not mc.cursorsEnabled() then
            mc.enableCursors()
          else
            mc.clearCursors()
          end
        end)
      end)
    end,
  },
}
