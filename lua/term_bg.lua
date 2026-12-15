-- Sync the terminal's default background with nvim's Normal background.
--
-- Rex (libghostty) paints the window padding and title bar by extending the
-- background of the nearest row. Ghostty stops extending for some rows (e.g.
-- a statusline with powerline glyphs), and the padding then falls back to the
-- terminal's own (dark) background. With a light colorscheme that shows up as
-- dark bands appearing/disappearing at the top and bottom, so the UI looks like
-- it shrinks whenever the statusline or explorer opens. Setting the terminal
-- background (OSC 11) to the colorscheme's makes both cases look the same.
local M = {}

local function send(seq)
  if vim.api.nvim_ui_send then
    pcall(vim.api.nvim_ui_send, seq)
  else
    pcall(vim.fn.chansend, vim.v.stderr, seq)
  end
end

function M.sync()
  local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  if bg then
    send(("\027]11;#%06x\007"):format(bg))
  else
    M.reset()
  end
end

function M.reset()
  send("\027]111\007")
end

function M.setup()
  if #vim.api.nvim_list_uis() == 0 then
    return
  end
  local group = vim.api.nvim_create_augroup("term_bg", { clear = true })
  vim.api.nvim_create_autocmd({ "ColorScheme", "VimResume", "UIEnter" }, { group = group, callback = M.sync })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, { group = group, callback = M.reset })
  M.sync()
end

return M
