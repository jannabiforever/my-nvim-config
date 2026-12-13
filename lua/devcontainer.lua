-- .devcontainer가 있는 프로젝트를 열면 "컨테이너에서 열까요?"를 묻고,
-- 승인하면 devcontainer CLI로 컨테이너를 올린 뒤 그 안에서 nvim을 띄운다 (VS Code의 Reopen in Container).
--
-- 컨테이너 쪽 nvim은 이 설정을 그대로 쓴다:
--   - 설정: 호스트 stdpath("config")를 bind mount
--   - nvim/rg/fd/tree-sitter: 호스트에서 Linux용 바이너리를 받아 ~/.cache/nvim-devcontainer/<arch>/ 에 두고 mount
--   - 플러그인/Mason/상태: 같은 캐시 디렉터리(arch별)에 저장해서 다음 컨테이너에서도 재사용
-- 필요: docker, `npm i -g @devcontainers/cli`. 컨테이너 이미지에는 git(플러그인 설치), C 컴파일러(treesitter 파서)가 있으면 좋다.
--
-- 명령: :DevcontainerOpen (수동), :DevcontainerReset (이 프로젝트의 "항상 로컬" 선택 취소)
-- 끄기: NVIM_DEVCONTAINER=0 nvim
local M = {}

local CACHE = vim.fs.joinpath(vim.env.HOME, ".cache", "nvim-devcontainer")
local MOUNT = "/opt/nvim-dc" -- CACHE가 컨테이너 안에서 보이는 위치
local CONFIG_MOUNT = "/opt/nvim-dc-config"
local CHOICES = vim.fs.joinpath(vim.fn.stdpath("state"), "devcontainer-choices.json")

-- 컨테이너 arch(uname -m) → 바이너리 URL
local TOOLS = {
  x86_64 = {
    nvim = "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz",
    rg = "https://github.com/BurntSushi/ripgrep/releases/download/14.1.1/ripgrep-14.1.1-x86_64-unknown-linux-musl.tar.gz",
    fd = "https://github.com/sharkdp/fd/releases/download/v10.2.0/fd-v10.2.0-x86_64-unknown-linux-musl.tar.gz",
    ts = "https://github.com/tree-sitter/tree-sitter/releases/download/v0.25.10/tree-sitter-linux-x64.gz",
  },
  aarch64 = {
    nvim = "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-arm64.tar.gz",
    rg = "https://github.com/BurntSushi/ripgrep/releases/download/14.1.1/ripgrep-14.1.1-aarch64-unknown-linux-gnu.tar.gz",
    fd = "https://github.com/sharkdp/fd/releases/download/v10.2.0/fd-v10.2.0-aarch64-unknown-linux-musl.tar.gz",
    ts = "https://github.com/tree-sitter/tree-sitter/releases/download/v0.25.10/tree-sitter-linux-arm64.gz",
  },
}
TOOLS.arm64 = TOOLS.aarch64

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "devcontainer" })
end

local function in_container()
  return vim.env.NVIM_IN_DEVCONTAINER == "1" or vim.uv.fs_stat("/.dockerenv") ~= nil
end

function M.root(path)
  local found = vim.fs.find(function(name, dir)
    return name == ".devcontainer.json"
      or (name == ".devcontainer" and vim.uv.fs_stat(dir .. "/.devcontainer/devcontainer.json") ~= nil)
  end, { path = path or vim.uv.cwd(), upward = true, limit = 1 })[1]
  return found and vim.fs.dirname(found)
end

local function read_choices()
  local f = io.open(CHOICES, "r")
  if not f then
    return {}
  end
  local ok, data = pcall(vim.json.decode, f:read("*a"))
  f:close()
  return ok and type(data) == "table" and data or {}
end

local function write_choice(root, value)
  local data = read_choices()
  data[root] = value
  vim.fn.mkdir(vim.fs.dirname(CHOICES), "p")
  local f = assert(io.open(CHOICES, "w"))
  f:write(vim.json.encode(data))
  f:close()
end

-- 셸 스크립트를 비동기로 돌리고 실패하면 출력과 함께 알린다
local function run(cmd, on_ok)
  vim.system(cmd, { text = true }, function(res)
    vim.schedule(function()
      if res.code ~= 0 then
        notify(table.concat(cmd, " ") .. "\n" .. (res.stderr or "") .. (res.stdout or ""), vim.log.levels.ERROR)
      else
        on_ok(res.stdout or "")
      end
    end)
  end)
end

-- 호스트에서 Linux 바이너리를 받아 CACHE/<arch>/bin 에 둔다 (이미 있으면 건너뜀)
local function ensure_tools(arch, cb)
  local urls = TOOLS[arch]
  if not urls then
    return notify("Unsupported container arch: " .. arch, vim.log.levels.ERROR)
  end
  local dir = vim.fs.joinpath(CACHE, arch)
  local script = ([[
set -e
mkdir -p "$D/bin" && cd "$D"
[ -x bin/nvim ] || { rm -rf nvim-dist && mkdir nvim-dist && curl -fsSL "$NVIM" | tar -xz -C nvim-dist --strip-components=1 && ln -sf ../nvim-dist/bin/nvim bin/nvim; }
# macOS(BSD) tar와 GNU tar 둘 다 되도록 통째로 풀고 바이너리만 옮긴다
get() { rm -rf tmp && mkdir tmp && curl -fsSL "$2" | tar -xz -C tmp && mv "$(find tmp -type f -name "$1" | head -1)" bin/ && rm -rf tmp; }
[ -x bin/rg ] || get rg "$RG"
[ -x bin/fd ] || get fd "$FD"
[ -x bin/tree-sitter ] || { curl -fsSL "$TS" | gunzip > bin/tree-sitter && chmod +x bin/tree-sitter; }
]])
  run({ "env", "D=" .. dir, "NVIM=" .. urls.nvim, "RG=" .. urls.rg, "FD=" .. urls.fd, "TS=" .. urls.ts, "sh", "-c", script }, cb)
end

-- 현재 창을 컨테이너 안 nvim이 도는 터미널로 바꾸고, 그 nvim이 끝나면 호스트 nvim도 끝낸다
local function attach(root, arch, files)
  local base = MOUNT .. "/" .. arch
  local inner = table.concat({
    "export PATH=" .. base .. "/bin:$PATH",
    "XDG_CONFIG_HOME=" .. CONFIG_MOUNT,
    "XDG_DATA_HOME=" .. base .. "/share",
    "XDG_STATE_HOME=" .. base .. "/state",
    "XDG_CACHE_HOME=" .. base .. "/cache",
    "NVIM_IN_DEVCONTAINER=1",
    "COLORTERM=truecolor",
    "ANTHROPIC_API_KEY=\"$ANTHROPIC_API_KEY\";",
    'exec nvim "$@"',
  }, " ")
  local cmd = { "devcontainer", "exec", "--workspace-folder", root }
  if vim.env.ANTHROPIC_API_KEY then
    vim.list_extend(cmd, { "--remote-env", "ANTHROPIC_API_KEY=" .. vim.env.ANTHROPIC_API_KEY })
  end
  vim.list_extend(cmd, { "sh", "-c", inner, "nvim" })
  vim.list_extend(cmd, files)

  -- 호스트 쪽 버퍼/LSP는 정리하고 터미널 하나만 남긴다
  vim.cmd("silent! %bwipeout!")
  local buf = vim.api.nvim_get_current_buf()
  vim.o.laststatus, vim.o.showtabline, vim.o.cmdheight = 0, 0, 0
  vim.wo.number, vim.wo.relativenumber, vim.wo.signcolumn = false, false, "no"

  vim.fn.jobstart(cmd, {
    term = true,
    on_exit = function()
      vim.schedule(function()
        vim.cmd("qa!")
      end)
    end,
  })
  vim.b[buf].snacks_main = false
  -- 호스트의 전역 터미널 키맵(<C-/> 등)이 안쪽 nvim으로 그대로 가도록 이 버퍼에선 통과시킨다
  for _, map in ipairs(vim.api.nvim_get_keymap("t")) do
    pcall(vim.keymap.set, "t", map.lhs, map.lhs, { buffer = buf, nowait = true })
  end
  vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter", "FocusGained" }, { buffer = buf, command = "startinsert" })
  vim.cmd("startinsert")
end

function M.open(root)
  root = root or M.root()
  if not root then
    return notify("No devcontainer.json found", vim.log.levels.WARN)
  end
  if vim.fn.executable("devcontainer") == 0 then
    return notify("devcontainer CLI not found: npm i -g @devcontainers/cli", vim.log.levels.ERROR)
  end
  -- 열 때 넘긴 파일들은 컨테이너 안 경로(workspace 기준 상대 경로)로 넘긴다
  local files = {}
  for _, f in ipairs(vim.fn.argv()) do
    local abs = vim.fn.fnamemodify(f, ":p")
    if abs:sub(1, #root + 1) == root .. "/" then
      table.insert(files, abs:sub(#root + 2))
    end
  end

  vim.fn.mkdir(CACHE, "p")
  notify("Starting container... (the first run builds the image and can take a while)")
  run({
    "devcontainer", "up", "--workspace-folder", root,
    "--mount", "type=bind,source=" .. CACHE .. ",target=" .. MOUNT,
    "--mount", "type=bind,source=" .. vim.fn.stdpath("config") .. ",target=" .. CONFIG_MOUNT .. "/nvim",
  }, function()
    run({ "devcontainer", "exec", "--workspace-folder", root, "uname", "-m" }, function(out)
      local arch = vim.trim(out)
      ensure_tools(arch, function()
        attach(root, arch, files)
      end)
    end)
  end)
end

local function prompt()
  if vim.env.NVIM_DEVCONTAINER == "0" or in_container() then
    return
  end
  local root = M.root()
  if not root or vim.fn.executable("devcontainer") == 0 or read_choices()[root] == "local" then
    return
  end
  vim.ui.select({ "Reopen in container", "Stay local this time", "Always stay local for this project" }, {
    prompt = "Devcontainer found: " .. vim.fn.fnamemodify(root, ":~"),
  }, function(_, idx)
    if idx == 1 then
      M.open(root)
    elseif idx == 3 then
      write_choice(root, "local")
      notify("Undo with :DevcontainerReset")
    end
  end)
end

function M.setup()
  vim.api.nvim_create_user_command("DevcontainerOpen", function()
    M.open()
  end, { desc = "Reopen the current project in nvim inside its devcontainer" })
  vim.api.nvim_create_user_command("DevcontainerReset", function()
    local root = M.root()
    if root then
      write_choice(root, nil)
      notify("Cleared the 'always local' choice for this project")
    end
  end, {})
  -- VeryLazy 시점(VimEnter 이후)에 불리므로 바로 묻는다
  vim.schedule(prompt)
end

return M
