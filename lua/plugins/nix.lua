return {
  -- tools from a project's flake devShell (via direnv) win over Mason's copies
  { "mason-org/mason.nvim", opts = { PATH = "append" } },
  -- nixd (from the nix profile, not Mason) instead of the extra's nil_ls: it evaluates flake inputs
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { nil_ls = { enabled = false }, nixd = { mason = false } } },
  },
  -- the extra lints with statix, which isn't installed; drop this spec if you add statix
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft.nix = nil
    end,
  },
}
