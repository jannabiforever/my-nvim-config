-- 테스트 실행 (<leader>t…): 키와 neotest 본체는 LazyVim test.core extra가 제공한다.
-- 커서 위치 <leader>tr, 파일 전체 <leader>tt, 마지막 다시 <leader>tl, 출력 <leader>to.
-- Rust 어댑터는 lang.rust extra(rustaceanvim)가 알아서 붙이므로, 여기선 TS/JS용 vitest만 더한다.
return {
  {
    "nvim-neotest/neotest",
    dependencies = { "marilari88/neotest-vitest" },
    opts = {
      -- 저장소 전체를 먼저 훑지 않고 연 파일만 읽는다. Effect 저장소에서 첫 실행이 10초 → 2초.
      discovery = { enabled = false },
      adapters = { ["neotest-vitest"] = {} },
      -- 줄 끝 작은 체크 대신 색 배지와 요약 알림 (lua/test_badge.lua)
      status = { virtual_text = false },
      consumers = {
        badge = function(client)
          return require("test_badge").consumer(client)
        end,
      },
    },
  },
}
