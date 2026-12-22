-- nvim-lspconfig의 tsc 설정은 deno.json이 lock 파일과 같은 폴더에 있으면 Deno 프로젝트로 보고 붙지 않는다.
-- Effect 저장소처럼 pnpm 프로젝트가 deno.json도 함께 두는 경우엔 package.json이 있으면 Node 프로젝트로 본다.
local lockfiles = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }

local function is_ts7(bin)
  if vim.fn.executable(bin) ~= 1 then
    return false
  end
  local out = vim.system({ bin, "--version" }, { text = true }):wait()
  local version = vim.version.parse(out.stdout or "")
  return out.code == 0 and version ~= nil and version.major >= 7
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        tsc = {
          root_dir = function(bufnr, on_dir)
            local root = vim.fs.root(bufnr, { lockfiles, ".git" })
            local deno_lock = vim.fs.root(bufnr, "deno.lock")
            local deno = vim.fs.root(bufnr, { { "deno.json", "deno.jsonc" } })
            if deno_lock and (not root or #deno_lock > #root) then
              return
            end
            if deno and (not root or #deno > #root) then
              return
            end
            if deno and deno == root and not vim.uv.fs_stat(root .. "/package.json") then
              return
            end
            on_dir(root or vim.fn.getcwd())
          end,
          -- 프로젝트에 설치된 TypeScript 7을 먼저 쓰고, 없으면 PATH의 tsc를 쓴다.
          cmd = function(dispatchers, config)
            local bin = config.root_dir and config.root_dir .. "/node_modules/.bin/tsc"
            if not (bin and is_ts7(bin)) then
              bin = "tsc"
            end
            return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers)
          end,
        },
      },
    },
  },
}
