-- Page navigation for PDFs shown by snacks.image, which only opens page 1.
--   n / p    next / previous page (takes a count)
--   gg / G   first / last page (12G goes to page 12)
--   o        open in macOS Preview (system viewer elsewhere)
local M = {}

local function echo(state)
  vim.api.nvim_echo({ { ("Page %d/%s"):format(state.page, state.total or "?") } }, false, {})
end

---@param buf number
local function get_state(buf)
  local state = vim.b[buf].pdf
  if not state then
    state = { page = 1 }
    vim.b[buf].pdf = state
  end
  return state
end

--- Page count via Ghostscript, which is already needed to render PDFs.
---@param file string
---@return number?
local function count_pages(file)
  if vim.fn.executable("gs") == 0 then
    return
  end
  local ps = file:gsub("[\\()]", "\\%0")
  local ret = vim
    .system({
      "gs",
      "-q",
      "-dNODISPLAY",
      "-dBATCH",
      "--permit-file-read=" .. file,
      "-c",
      ("(%s) (r) file runpdfbegin pdfpagecount = quit"):format(ps),
    }, { text = true })
    :wait(5000)
  return ret.code == 0 and tonumber(vim.trim(ret.stdout or "")) or nil
end

---@param buf number
---@param page number
function M.show(buf, page)
  if not Snacks.image.supports_terminal() then
    return
  end
  local file = vim.api.nvim_buf_get_name(buf)
  local state = get_state(buf)
  state.total = state.total or count_pages(file)
  page = math.max(1, math.min(page, state.total or page))
  if page ~= state.page then
    state.page = page
    Snacks.image.placement.clean(buf)
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {})
    vim.bo[buf].modifiable = false
    -- not Snacks.image.buf.attach: it rejects the "#page=" suffix as an unknown extension
    Snacks.image.placement.new(buf, file .. "#page=" .. page, { conceal = true, auto_resize = true })
    vim.bo[buf].modified = false
  end
  vim.b[buf].pdf = state
  echo(state)
end

---@param buf number
function M.open_external(buf)
  local file = vim.api.nvim_buf_get_name(buf)
  if vim.fn.has("mac") == 1 then
    vim.system({ "open", "-a", "Preview", file })
  else
    vim.ui.open(file)
  end
end

---@param buf number
local function attach(buf)
  local function map(lhs, desc, fn)
    vim.keymap.set("n", lhs, fn, { buffer = buf, nowait = true, desc = desc })
  end
  map("n", "Next Page", function()
    M.show(buf, get_state(buf).page + vim.v.count1)
  end)
  map("p", "Previous Page", function()
    M.show(buf, get_state(buf).page - vim.v.count1)
  end)
  map("gg", "First Page", function()
    M.show(buf, vim.v.count1)
  end)
  map("G", "Last Page", function()
    M.show(buf, vim.v.count > 0 and vim.v.count or math.huge)
  end)
  map("o", "Open in Preview", function()
    M.open_external(buf)
  end)
end

function M.setup()
  vim.api.nvim_create_autocmd("BufReadCmd", {
    group = vim.api.nvim_create_augroup("pdf_pages", { clear = true }),
    pattern = "*.pdf",
    callback = function(ev)
      vim.b[ev.buf].pdf = nil -- :e goes back to page 1
      attach(ev.buf)
    end,
  })
end

return M
