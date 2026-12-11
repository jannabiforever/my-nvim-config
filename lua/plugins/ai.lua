return {
  -- inline ghost-text completion from Claude; needs ANTHROPIC_API_KEY in the environment
  -- manual only: <A-]> in insert mode requests a suggestion (and cycles once shown)
  {
    "milanglacier/minuet-ai.nvim",
    event = "InsertEnter",
    opts = {
      provider = "claude",
      n_completions = 1, -- virtual text shows one item at a time; fewer output tokens
      virtualtext = {
        auto_trigger_ft = {}, -- never fire on its own
        keymap = {
          accept_line = "<A-l>",
          accept_word = "<A-w>",
          dismiss = "<A-e>",
          -- next/prev are mapped below so they skip picker and prompt inputs
        },
      },
      -- only real file buffers, never pickers / prompts / scratch windows
      enable_predicates = {
        function()
          return vim.bo.buftype == "" and vim.bo.modifiable
        end,
      },
      provider_options = {
        claude = { optional = { thinking = { type = "disabled" } } }, -- no first-token latency
      },
    },
    config = function(_, opts)
      -- newer Claude models sometimes explain themselves ("Under ## Map, ... so the next
      -- thing is ...") and wrap the answer in a ``` fence; forbid that in the prompt
      local system = vim.deepcopy(require("minuet.config").default_system)
      system.guidelines = system.guidelines
        .. "\n- Output ONLY the raw text to insert at <cursorPosition>. Never explain, reason, "
        .. "describe the file, or talk to the user. Never wrap the output in ``` fences."
      opts.provider_options.claude.system = system
      require("minuet").setup(opts)

      -- safety net: if a fence still slips through, keep only what is inside it
      local common = require("minuet.backends.common")
      local parse = common.parse_completion_items
      common.parse_completion_items = function(raw, provider)
        return vim.tbl_map(function(item)
          return item:match("```[^\n]*\n(.-)\n?```") or item
        end, parse(raw, provider))
      end
      local function invoke(dir)
        return function()
          if vim.bo.buftype ~= "" then
            return
          end
          require("minuet.virtualtext").action[dir]()
        end
      end
      vim.keymap.set("i", "<A-]>", invoke("next"), { desc = "Minuet: suggest / next" })
      vim.keymap.set("i", "<A-[>", invoke("prev"), { desc = "Minuet: suggest / prev" })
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
