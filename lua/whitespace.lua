-- Zed의 show_whitespaces = "selection" 흉내:
-- 평소엔 공백을 아무것도 표시하지 않고, 비주얼 모드로 선택한 영역 안에서만
-- 공백은 "·", 탭은 "→"로 은은하게(Whitespace 하이라이트) 보여준다.
local M = {}

local ns = vim.api.nvim_create_namespace("zed_selection_whitespace")
local CHARS = { [" "] = "·", ["\t"] = "→" }

-- 현재 창의 비주얼 선택 범위 (0-based 행, 1-based 바이트 열). 비주얼 모드가 아니면 nil.
local function selection()
  local mode = vim.api.nvim_get_mode().mode
  local kind = mode:sub(1, 1)
  if kind ~= "v" and kind ~= "V" and kind ~= "\22" then
    return nil
  end
  local a, b = vim.fn.getpos("v"), vim.fn.getpos(".")
  local s, e = a, b
  if a[2] > b[2] or (a[2] == b[2] and a[3] > b[3]) then
    s, e = b, a
  end
  return {
    kind = kind,
    srow = s[2] - 1,
    erow = e[2] - 1,
    scol = s[3],
    ecol = e[3],
    lcol = math.min(a[3], b[3]),
    rcol = math.max(a[3], b[3]),
  }
end

local sel

function M.setup()
  -- 기본 listchars(trail:- 등) 대신: 탭은 그냥 빈칸, 줄바꿈 없는 공백만 표시
  vim.opt.listchars = { tab = "  ", nbsp = "␣" }

  vim.api.nvim_set_decoration_provider(ns, {
    on_win = function(_, win)
      if win ~= vim.api.nvim_get_current_win() then
        return false
      end
      sel = selection()
      return sel ~= nil
    end,
    on_line = function(_, _, buf, row)
      if not sel or row < sel.srow or row > sel.erow then
        return
      end
      local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
      local from, to = 1, #line
      if sel.kind == "v" then
        if row == sel.srow then
          from = sel.scol
        end
        if row == sel.erow then
          to = math.min(sel.ecol, #line)
        end
      elseif sel.kind == "\22" then
        from, to = sel.lcol, math.min(sel.rcol, #line)
      end
      for col = from, to do
        local ch = CHARS[line:sub(col, col)]
        if ch then
          vim.api.nvim_buf_set_extmark(buf, ns, row, col - 1, {
            virt_text = { { ch, "Whitespace" } },
            virt_text_pos = "overlay",
            hl_mode = "combine",
            ephemeral = true,
          })
        end
      end
    end,
  })
end

return M
