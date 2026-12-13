-- 프로젝트의 .vscode/settings.json, .zed/settings.json에 적힌 포맷 설정을 nvim에서도 따른다.
-- 읽는 것: 포매터 선택(editor.defaultFormatter / formatter)과 저장 시 포맷 여부(editor.formatOnSave / format_on_save).
-- 언어별 블록("[typescript]": {...}, languages.TypeScript)이 전역 값보다 우선한다.
local M = {}

-- VS Code 확장 id / Zed 포매터 이름 → conform 포매터. {} 는 "LSP로 포맷".
local FORMATTERS = {
  ["esbenp.prettier-vscode"] = { "prettier" },
  ["prettier"] = { "prettier" },
  ["biomejs.biome"] = { "biome" },
  ["biome"] = { "biome" },
  ["charliermarsh.ruff"] = { "ruff_format" },
  ["ruff"] = { "ruff_format" },
  ["ms-python.black-formatter"] = { "black" },
  ["black"] = { "black" },
  ["ms-python.autopep8"] = { "autopep8" },
  ["rust-lang.rust-analyzer"] = { "rustfmt" },
  ["rustfmt"] = { "rustfmt" },
  ["tamasfe.even-better-toml"] = { "taplo" },
  ["taplo"] = { "taplo" },
  ["denoland.vscode-deno"] = { "deno_fmt" },
  ["dprint.dprint"] = { "dprint" },
  ["johnnymorganz.stylua"] = { "stylua" },
  ["foxundermoon.shell-format"] = { "shfmt" },
  ["language_server"] = {},
}

-- vim filetype → VS Code language id, Zed language name
local LANGS = {
  javascript = { "javascript", "JavaScript" },
  javascriptreact = { "javascriptreact", "JavaScript" },
  typescript = { "typescript", "TypeScript" },
  typescriptreact = { "typescriptreact", "TSX" },
  json = { "json", "JSON" },
  jsonc = { "jsonc", "JSONC" },
  css = { "css", "CSS" },
  scss = { "scss", "SCSS" },
  html = { "html", "HTML" },
  vue = { "vue", "Vue.js" },
  markdown = { "markdown", "Markdown" },
  yaml = { "yaml", "YAML" },
  toml = { "toml", "TOML" },
  python = { "python", "Python" },
  rust = { "rust", "Rust" },
  lua = { "lua", "Lua" },
  sh = { "shellscript", "Shell Script" },
  zsh = { "shellscript", "Shell Script" },
}
M.filetypes = vim.tbl_keys(LANGS)

-- JSONC → JSON: 문자열 밖의 // /* */ 주석과 끝 쉼표를 지운다.
local function strip_jsonc(s)
  local out, i, n = {}, 1, #s
  local last = 0 -- 아직 뒤에 값이 안 온 쉼표의 out 위치
  while i <= n do
    local c = s:sub(i, i)
    if c == '"' then
      local j = i + 1
      while j <= n and s:sub(j, j) ~= '"' do
        j = j + (s:sub(j, j) == "\\" and 2 or 1)
      end
      out[#out + 1] = s:sub(i, j)
      last, i = 0, j + 1
    elseif s:sub(i, i + 1) == "//" then
      i = s:find("\n", i, true) or n + 1
    elseif s:sub(i, i + 1) == "/*" then
      local e = s:find("*/", i + 2, true)
      i = e and e + 2 or n + 1
    else
      if (c == "}" or c == "]") and last > 0 then
        out[last] = "" -- 끝 쉼표
      end
      out[#out + 1] = c
      if c == "," then
        last = #out
      elseif not c:match("%s") then
        last = 0
      end
      i = i + 1
    end
  end
  return table.concat(out)
end
M._strip_jsonc = strip_jsonc

local cache = {} ---@type table<string, {mtime: number, data: table|false}>

local function read_json(path)
  local stat = vim.uv.fs_stat(path)
  if not stat then
    return nil
  end
  local hit = cache[path]
  if hit and hit.mtime == stat.mtime.sec then
    return hit.data or nil
  end
  local f = io.open(path, "r")
  local text = f and f:read("*a") or ""
  if f then
    f:close()
  end
  local ok, data = pcall(vim.json.decode, strip_jsonc(text), { luanil = { object = true, array = true } })
  if not ok or type(data) ~= "table" then
    vim.notify("project_format: " .. path .. " could not be read", vim.log.levels.WARN)
    data = false
  end
  cache[path] = { mtime = stat.mtime.sec, data = data }
  return data or nil
end

-- VS Code: "[typescript]" 또는 "[typescript][javascript]" 같은 언어 블록
local function vscode_lang_block(settings, id)
  for key, block in pairs(settings) do
    if type(block) == "table" and key:sub(1, 1) == "[" then
      for lang in key:gmatch("%[([^%]]+)%]") do
        if lang == id then
          return block
        end
      end
    end
  end
end

-- Zed formatter 값: "prettier" | "language_server" | "auto" | {language_server={name=...}} | {external=...} | 배열
local function zed_formatter(v)
  if type(v) == "string" then
    return FORMATTERS[v:lower()]
  elseif type(v) == "table" then
    if v[1] ~= nil then
      for _, item in ipairs(v) do
        local r = zed_formatter(item)
        if r then
          return r
        end
      end
    elseif v.language_server then
      local name = type(v.language_server) == "table" and v.language_server.name
      return name and FORMATTERS[name:lower()] or {}
    elseif v.prettier then
      return { "prettier" }
    end
  end
end

--- 버퍼에 대해 프로젝트 설정이 정한 값. 정한 게 없으면 nil.
---@return {formatters: string[]?, on_save: boolean?}?
function M.resolve(bufnr)
  local ft = vim.bo[bufnr].filetype
  local lang = LANGS[ft]
  local root = vim.fs.root(bufnr, { ".vscode", ".zed" })
  if not lang or not root then
    return nil
  end
  local r = {}

  local zed = read_json(root .. "/.zed/settings.json")
  if zed then
    local block = zed.languages and zed.languages[lang[2]] or {}
    local fmt = block.formatter or zed.formatter
    if fmt ~= nil then
      r.formatters = zed_formatter(fmt)
    end
    local fos = block.format_on_save or zed.format_on_save
    if fos ~= nil then
      r.on_save = fos ~= "off" and fos ~= false
    end
  end

  -- 둘 다 있으면 VS Code 쪽이 이긴다 (오픈소스에서 더 흔하고, 보통 더 자세함)
  local vsc = read_json(root .. "/.vscode/settings.json")
  if vsc then
    local block = vscode_lang_block(vsc, lang[1]) or {}
    local id = block["editor.defaultFormatter"] or vsc["editor.defaultFormatter"]
    if type(id) == "string" then
      r.formatters = FORMATTERS[id:lower()] or r.formatters
    end
    local fos = block["editor.formatOnSave"]
    if fos == nil then
      fos = vsc["editor.formatOnSave"]
    end
    if fos ~= nil then
      r.on_save = fos == true
    end
  end

  if r.formatters == nil and r.on_save == nil then
    return nil
  end
  return r
end

return M
