-- 테스트 결과를 눈에 띄게: 테스트 줄 끝에 색 배경 배지(PASS/FAIL/RUNNING), 끝나면 요약 알림.
-- neotest consumer로 붙는다 (lua/plugins/test.lua). 거터 아이콘은 neotest 기본 그대로.
local M = {}

local ns = vim.api.nvim_create_namespace("test_badge")
local badges = {
  passed = { " ✓ PASS ", "TestBadgePass" },
  failed = { " ✗ FAIL ", "TestBadgeFail" },
  running = { " … RUNNING ", "TestBadgeRunning" },
  missing = { " ? NOT RUN ", "TestBadgeRunning" },
}

-- vitest가 결과를 주지 않은 테스트(이름이 템플릿 문자열이라 못 찾음, 설정 오류 등)를 neotest는
-- 오류 내용이 빈 failed로 채운다. 진짜 실패와 구분해서 "안 돌았음"으로 보여준다.
local function status_of(adapter_id, result)
  if
    result.status == "failed"
    and vim.startswith(adapter_id, "neotest-vitest")
    and not result.short
    and vim.tbl_isempty(result.errors or {})
  then
    return "missing"
  end
  return result.status
end

-- 컬러스킴의 neotest 글자색을 배경으로 뒤집어 쓴다.
local function set_highlights()
  local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  for hl, source in pairs({
    TestBadgePass = "NeotestPassed",
    TestBadgeFail = "NeotestFailed",
    TestBadgeRunning = "NeotestRunning",
  }) do
    local color = vim.api.nvim_get_hl(0, { name = source, link = false }).fg
    vim.api.nvim_set_hl(0, hl, { fg = bg or 0xffffff, bg = color, bold = true })
  end
end

local function render(client, adapter_id, path)
  local tree = client:get_position(path, { adapter = adapter_id })
  local results = client:get_results(adapter_id)
  local buf = vim.fn.bufnr(path)
  if not tree or buf == -1 or not vim.api.nvim_buf_is_loaded(buf) then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, node in tree:iter_nodes() do
    local pos = node:data()
    -- describe는 안의 테스트를 합친 결과라 표시하지 않는다
    if pos.range and pos.type == "test" and pos.range[1] < vim.api.nvim_buf_line_count(buf) then
      local result = results[pos.id]
      local status = result and status_of(adapter_id, result)
        or client:is_running(pos.id, { adapter = adapter_id }) and "running"
      if badges[status] then
        vim.api.nvim_buf_set_extmark(buf, ns, pos.range[1], 0, {
          virt_text = { badges[status] },
          virt_text_pos = "eol",
          priority = 100, -- 진단 메시지보다 앞에
        })
      end
    end
  end
end

local function notify(tests)
  local passed, failed = #tests.passed, #tests.failed
  local lines, level = {}, vim.log.levels.INFO
  if passed + failed == 0 then
    level = vim.log.levels.WARN
    lines = { "No test ran", "  <leader>tt whole file, <leader>to output" }
  elseif failed > 0 then
    level = vim.log.levels.ERROR
    lines = { ("✗ %d failed, %d passed"):format(failed, passed) }
    for i = 1, math.min(failed, 5) do
      lines[#lines + 1] = "  " .. tests.failed[i]
    end
  else
    lines = { ("✓ %d passed"):format(passed) }
    if passed == 1 then
      lines[2] = "  " .. tests.passed[1]
    end
  end
  Snacks.notify.notify(lines, { title = "Test", level = level, id = "test_badge" })
end

function M.consumer(client)
  local nio = require("nio")
  set_highlights()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("test_badge", { clear = true }),
    callback = vim.schedule_wrap(set_highlights),
  })

  local function render_positions(adapter_id, ids)
    local paths = {}
    for _, id in ipairs(ids) do
      local node = client:get_position(id, { adapter = adapter_id })
      if node and node:data().type ~= "dir" then
        paths[node:data().path] = true
      end
    end
    nio.scheduler()
    for path in pairs(paths) do
      render(client, adapter_id, path)
    end
  end

  client.listeners.discover_positions = function(adapter_id, tree)
    if tree:data().type == "file" then
      nio.scheduler()
      render(client, adapter_id, tree:data().path)
    end
  end
  client.listeners.run = function(adapter_id, _, ids)
    render_positions(adapter_id, ids)
  end
  client.listeners.results = function(adapter_id, results, partial)
    render_positions(adapter_id, vim.tbl_keys(results))
    if partial then
      return
    end
    local tests = { passed = {}, failed = {} }
    for id, result in pairs(results) do
      local node = client:get_position(id, { adapter = adapter_id })
      local list = tests[status_of(adapter_id, result)]
      if list and node and node:data().type == "test" then
        table.insert(list, node:data().name)
      end
    end
    nio.scheduler()
    notify(tests)
  end
  return {}
end

return M
