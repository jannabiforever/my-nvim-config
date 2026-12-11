-- 포매터 스택. 저장 시 포맷은 LazyVim 기본(vim.g.autoformat)을 따른다.
-- 기본값 위에 프로젝트의 .vscode/.zed 설정(lua/project_format.lua)이 덮어쓴다.
local project = require("project_format")

-- js/ts 계열: 프로젝트가 고른 쪽(biome.json → biome, prettier 설정 → prettier)만 쓴다.
-- 아무 설정도 없으면 LSP(tsc, jsonls)로 포맷해서, 남의 저장소에 엉뚱한 포맷 diff를 만들지 않는다.
local web = {
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "json",
  "jsonc",
  "css",
  "scss",
  "html",
  "vue",
}

local defaults = {
  markdown = { "prettier" },
  yaml = { "prettier" },
  python = { "ruff_format" },
  rust = { "rustfmt" },
  toml = { "taplo" },
  zsh = { "shfmt" },
}
for _, ft in ipairs(web) do
  defaults[ft] = { "biome", "prettier", stop_after_first = true }
end

local function project_picked(buf, name)
  local r = project.resolve(buf)
  return r and r.formatters and vim.tbl_contains(r.formatters, name)
end

local prettier_config = LazyVim.memoize(function(file)
  vim.fn.system({ "prettier", "--find-config-path", file })
  return vim.v.shell_error == 0
end)

return {
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "prettier", "ruff", "taplo" } },
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      for ft, list in pairs(defaults) do
        opts.formatters_by_ft[ft] = list
      end
      -- 프로젝트 설정이 포매터를 정했으면 그걸, 아니면 위 기본값을
      for _, ft in ipairs(project.filetypes) do
        local fallback = opts.formatters_by_ft[ft]
        opts.formatters_by_ft[ft] = function(buf)
          local r = project.resolve(buf)
          if r and r.formatters then
            return r.formatters
          end
          return fallback or {}
        end
      end

      opts.formatters.prettier = {
        condition = function(_, ctx)
          local ft = vim.bo[ctx.buf].filetype
          return ft == "markdown" or ft == "yaml" or project_picked(ctx.buf, "prettier") or prettier_config(ctx.filename)
        end,
      }
      opts.formatters.biome = {
        condition = function(_, ctx)
          return project_picked(ctx.buf, "biome")
            or vim.fs.find({ "biome.json", "biome.jsonc" }, { path = ctx.dirname, upward = true })[1] ~= nil
        end,
      }
      -- shfmt 3.13부터 zsh 지원 (.zshrc처럼 확장자가 없으면 언어를 못 알아채서 직접 알려준다)
      opts.formatters.shfmt = {
        prepend_args = function(_, ctx)
          return vim.bo[ctx.buf].filetype == "zsh" and { "-ln", "zsh" } or {}
        end,
      }
    end,
  },
  {
    -- 프로젝트 설정의 formatOnSave / format_on_save 를 버퍼별 자동 포맷 on/off로
    "stevearc/conform.nvim",
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("project_format", { clear = true }),
        callback = function(ev)
          local r = project.resolve(ev.buf)
          if r and r.on_save ~= nil then
            vim.b[ev.buf].autoformat = r.on_save
          end
        end,
      })
    end,
  },
}
