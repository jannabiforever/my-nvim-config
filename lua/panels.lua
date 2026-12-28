-- Open shell terminals (no command) as a right-side split instead of at the bottom.
-- Terminals that run a command (lazygit etc.) keep their own window (float).
-- Done by wrapping Snacks.terminal.open, because setting terminal.win.position
-- in opts would also move those command terminals.
local M = {}

function M.setup()
  -- `nvim <file>` loads config.autocmds before snacks.nvim, so wait until it exists
  if not _G.Snacks then
    vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = M.setup })
    return
  end
  local term = Snacks.terminal
  local open = term.open
  term.open = function(cmd, opts)
    if cmd == nil then
      opts = vim.tbl_deep_extend("force", { win = { position = "right", width = 0.4 } }, opts or {})
    end
    return open(cmd, opts)
  end
end

return M
