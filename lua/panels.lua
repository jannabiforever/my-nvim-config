-- Open shell terminals (no command) as a right-side split instead of at the bottom.
-- Terminals that run a command (lazygit etc.) keep their own window (float).
-- Done by wrapping Snacks.terminal.open, because setting terminal.win.position
-- in opts would also move those command terminals.
local M = {}

function M.setup()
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
