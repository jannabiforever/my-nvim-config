return {
  -- inline ghost-text completion from Claude; needs ANTHROPIC_API_KEY in the environment
  {
    "milanglacier/minuet-ai.nvim",
    event = "InsertEnter",
    opts = {
      provider = "claude",
      n_completions = 1, -- virtual text shows one item at a time; fewer output tokens
      virtualtext = {
        auto_trigger_ft = { "*" },
        keymap = {
          accept_line = "<A-l>",
          accept_word = "<A-w>",
          next = "<A-]>",
          prev = "<A-[>",
          dismiss = "<A-e>",
        },
      },
      provider_options = {
        claude = { optional = { thinking = { type = "disabled" } } }, -- no first-token latency
      },
    },
    config = function(_, opts)
      require("minuet").setup(opts)
      -- <Tab> accepts the suggestion through LazyVim's shared AI hook
      LazyVim.cmp.actions.ai_accept = function()
        local vt = require("minuet.virtualtext").action
        if vt.is_visible() then
          LazyVim.create_undo()
          vt.accept()
          return true
        end
      end
    end,
  },

  -- AI chat with codebase-memory-mcp tools attached
  {
    "olimorris/codecompanion.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions" },
    keys = {
      { "<leader>a", "", desc = "+ai", mode = { "n", "v" } },
      { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI Chat", mode = { "n", "v" } },
      { "<leader>ai", ":CodeCompanion ", desc = "AI Inline Edit", mode = { "n", "v" } },
      { "<leader>ap", "<cmd>CodeCompanionActions<cr>", desc = "AI Actions", mode = { "n", "v" } },
    },
    opts = {
      interactions = {
        chat = { adapter = "anthropic" },
        inline = { adapter = "anthropic" },
      },
      mcp = {
        servers = {
          ["codebase-memory"] = { cmd = { "codebase-memory-mcp" } },
        },
        opts = { default_servers = { "codebase-memory" } },
      },
    },
  },
}
