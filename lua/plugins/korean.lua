-- 한글 입력 UX (macOS)
-- 노멀 모드로 나올 때마다 입력기를 영문(ABC)으로 돌려놓고, 인서트로 들어가면 직전 입력기(한글)를 복원한다.
-- 필요: brew tap laishulu/homebrew && brew install macism
local ABC = "com.apple.keylayout.ABC"

-- 2벌식 자모 → QWERTY. 입력기가 한글인 채로 노멀 모드에 남았을 때의 보험(ㅇㅇ→dd, ㅕ→u 등).
-- 자모가 한 음절로 조합되는 연타(ㅗ+ㅏ→ㅘ 등)는 못 살리므로 자동 전환이 본체다.
local langmap = table.concat({
  "ㅂq,ㅈw,ㄷe,ㄱr,ㅅt,ㅛy,ㅕu,ㅑi,ㅐo,ㅔp",
  "ㅁa,ㄴs,ㅇd,ㄹf,ㅎg,ㅗh,ㅓj,ㅏk,ㅣl",
  "ㅋz,ㅌx,ㅊc,ㅍv,ㅠb,ㅜn,ㅡm",
  "ㅃQ,ㅉW,ㄸE,ㄲR,ㅆT,ㅒO,ㅖP",
}, ",")

return {
  {
    "keaising/im-select.nvim",
    cond = vim.fn.has("mac") == 1,
    event = "VeryLazy",
    init = function()
      vim.opt.langmap = langmap
    end,
    opts = {
      default_im_select = ABC,
      default_command = "macism",
      -- CmdlineLeave는 뺀다: 이미 영문인 상태를 "직전 입력기"로 저장해 한글 복원이 풀린다. 아래에서 따로 처리한다.
      set_default_events = { "InsertLeave" },
      set_previous_events = { "InsertEnter" },
    },
    config = function(_, opts)
      require("im_select").setup(opts)
      local group = vim.api.nvim_create_augroup("korean_ime_focus", { clear = true })
      local function to_abc()
        if vim.fn.executable("macism") == 1 then
          vim.system({ "macism", ABC })
        end
      end
      -- 명령줄(:, /)에서 나올 때는 직전 입력기를 저장하지 않고 영문으로만 돌린다.
      vim.api.nvim_create_autocmd("CmdlineLeave", { group = group, callback = to_abc })
      -- 다른 앱에서 한글로 치다가 돌아왔을 때도, 노멀 모드라면 영문으로 맞춘다.
      -- (플러그인 기본값에서 FocusGained가 빠진 이유는 인서트 중에도 바꿔버려서라 모드를 확인한다)
      vim.api.nvim_create_autocmd("FocusGained", {
        group = group,
        callback = function()
          if vim.fn.mode() == "n" then
            to_abc()
          end
        end,
      })
    end,
  },
}
