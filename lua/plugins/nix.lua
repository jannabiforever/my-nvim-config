return {
  -- tools from a project's flake devShell (via direnv) win over Mason's copies
  { "mason-org/mason.nvim", opts = { PATH = "append" } },
  -- nixd (from the nix profile, not Mason) instead of the extra's nil_ls: it evaluates flake inputs
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nil_ls = { enabled = false },
        nixd = { mason = false },
        -- tsc 7은 Homebrew/npm으로 설치한 것을 쓴다. 없으면 LazyVim이 Mason판 설치를 기다리느라 LSP를 켜지 않는다.
        tsc = { mason = false },
      },
    },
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
