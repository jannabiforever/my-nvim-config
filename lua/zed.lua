-- Zed(macOS 기본 키맵 + vim 모드)에서 쓰던 단축키를 그대로 쓰기 위한 키맵.
-- Cmd 키는 <D-…>로 받는다. 터미널(Rex)이 Cmd 키를 nvim에 넘겨줘야 동작한다:
-- Rex 기본 단축키와 겹치는 키는 my-dotfiles의 rex/init.lua가 nvim일 때만 넘겨준다.
-- 확인: :lua print(vim.fn.getcharstr()) 후 Cmd+S → <D-s> 가 찍히면 정상.

local map = vim.keymap.set
local function root()
  return { cwd = LazyVim.root() }
end

-- ── Cmd 키 (Zed default-macos) ───────────────────────────────────────────────
-- stylua: ignore start
map({ "n", "i", "x", "s" }, "<D-s>", "<cmd>w<cr><esc>", { desc = "Save (Zed cmd-s)" })
map("n", "<D-p>", function() Snacks.picker.files(root()) end, { desc = "Find Files (Zed cmd-p)" })
map({ "n", "i", "x" }, "<D-S-p>", function() Snacks.picker.commands() end, { desc = "Command Palette (Zed cmd-shift-p)" })
map("n", "<D-S-f>", function() Snacks.picker.grep(root()) end, { desc = "Search Project (Zed cmd-shift-f)" })
map("x", "<D-S-f>", function() Snacks.picker.grep_word(root()) end, { desc = "Search Selection (Zed cmd-shift-f)" })
map("n", "<D-S-h>", function() require("grug-far").open({ transient = true }) end, { desc = "Replace in Project (Zed cmd-shift-h)" })
map("n", "<D-f>", "/", { desc = "Find in Buffer (Zed cmd-f)" })
map("n", "<D-/>", "gcc", { remap = true, desc = "Toggle Comment (Zed cmd-/)" })
map("x", "<D-/>", "gc", { remap = true, desc = "Toggle Comment (Zed cmd-/)" })
map("i", "<D-/>", "<esc>gcca", { remap = true, desc = "Toggle Comment (Zed cmd-/)" })
map("n", "<D-b>", function() Snacks.explorer(root()) end, { desc = "Toggle Explorer (Zed cmd-b)" })
map("n", "<D-S-e>", function() Snacks.explorer.reveal() end, { desc = "Reveal in Explorer (Zed cmd-shift-e)" })
map({ "n", "t" }, "<D-j>", function() Snacks.terminal(nil, root()) end, { desc = "Toggle Terminal (Zed cmd-j)" })
map({ "n", "t" }, "<C-`>", function() Snacks.terminal(nil, root()) end, { desc = "Toggle Terminal (Zed ctrl-`)" })
map("n", "<D-w>", function() Snacks.bufdelete() end, { desc = "Close Buffer (Zed cmd-w)" })
map("n", "<D-S-o>", function() Snacks.picker.lsp_symbols() end, { desc = "Outline (Zed cmd-shift-o)" })
map("n", "<D-S-m>", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Zed cmd-shift-m)" })
map({ "n", "x" }, "<D-.>", vim.lsp.buf.code_action, { desc = "Code Actions (Zed cmd-.)" })
map({ "n", "i" }, "<D-i>", vim.lsp.buf.signature_help, { desc = "Signature Help (Zed cmd-i)" })
map({ "n", "x" }, "<D-S-i>", function() LazyVim.format({ force = true }) end, { desc = "Format (Zed cmd-shift-i)" })
map({ "n", "x" }, "<D-z>", "u", { desc = "Undo (Zed cmd-z)" })
map("i", "<D-z>", "<C-o>u", { desc = "Undo (Zed cmd-z)" })
map({ "n", "x" }, "<D-S-z>", "<C-r>", { desc = "Redo (Zed cmd-shift-z)" })
map("i", "<D-S-z>", "<C-o><C-r>", { desc = "Redo (Zed cmd-shift-z)" })
map("n", "<D-S-k>", "dd", { desc = "Delete Line (Zed cmd-shift-k)" })
map("i", "<D-S-k>", "<C-o>dd", { desc = "Delete Line (Zed cmd-shift-k)" })
map("n", "<D-l>", "V", { desc = "Select Line (Zed cmd-l)" })
map("x", "<D-l>", "j", { desc = "Select Line (Zed cmd-l)" })

-- Option(Alt) 줄 이동/복제 (Zed alt-up/down, alt-shift-up/down)
map("n", "<A-Up>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Line Up" })
map("n", "<A-Down>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Line Down" })
map("i", "<A-Up>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Line Up" })
map("i", "<A-Down>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Line Down" })
map("x", "<A-Up>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Lines Up" })
map("x", "<A-Down>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Lines Down" })
map("n", "<A-S-Up>", "<cmd>t.<cr>k", { desc = "Duplicate Line Up" })
map("n", "<A-S-Down>", "<cmd>t.<cr>", { desc = "Duplicate Line Down" })
map("x", "<A-S-Up>", ":t'><cr>gv", { desc = "Duplicate Lines Up" })
map("x", "<A-S-Down>", ":t'><cr>`[V`]", { desc = "Duplicate Lines Down" })

-- 펑션 키 (Zed f2/f8/f12)
map("n", "<F2>", vim.lsp.buf.rename, { desc = "Rename (Zed f2)" })
map("n", "<F12>", vim.lsp.buf.definition, { desc = "Go to Definition (Zed f12)" })
map("n", "<S-F12>", vim.lsp.buf.implementation, { desc = "Go to Implementation (Zed shift-f12)" })
map("n", "<D-F12>", vim.lsp.buf.type_definition, { desc = "Go to Type Definition (Zed cmd-f12)" })
map("n", "<F8>", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next Diagnostic (Zed f8)" })
map("n", "<S-F8>", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Prev Diagnostic (Zed shift-f8)" })
map("n", "<C-->", "<C-o>", { desc = "Go Back (Zed ctrl--)" })

-- ── vim 모드 (Zed assets/keymaps/vim.json) ───────────────────────────────────
-- 여긴 Zed가 vim/LazyVim과 다르게 동작하던 키만 맞춘다. gd gD gy gI K ]d [d gc [b ]b 는 원래 같다.
-- Zed의 cx(exchange), ctrl-w d(정의를 split으로)는 옮기지 않았다.
map("n", "gh", function() return vim.lsp.buf.hover() end, { desc = "Hover (Zed gh)" })
map("n", "gA", function() Snacks.picker.lsp_references() end, { desc = "All References (Zed gA)" })
map({ "n", "x" }, "g.", vim.lsp.buf.code_action, { desc = "Code Actions (Zed g.)" })
map("n", "gs", function() Snacks.picker.lsp_symbols() end, { desc = "Outline (Zed gs)" })
map("n", "gS", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "Project Symbols (Zed gS)" })
map("n", "g/", function() Snacks.picker.grep(root()) end, { desc = "Search Project (Zed g/)" })
map("n", "gB", function() require("gitsigns").blame_line({ full = true }) end, { desc = "Blame Hover (Zed gB)" })
map("n", "cd", vim.lsp.buf.rename, { desc = "Rename (Zed cd)" })
map("i", "<C-s>", vim.lsp.buf.signature_help, { desc = "Signature Help (Zed ctrl-s)" })

-- 버퍼(=Zed 탭) 이동: gt/gT. H/L은 vim 기본으로 되돌린다(LazyVim은 버퍼 이동).
map("n", "gt", "<cmd>BufferLineCycleNext<cr>", { desc = "Next Tab (Zed gt)" })
map("n", "gT", "<cmd>BufferLineCyclePrev<cr>", { desc = "Prev Tab (Zed gT)" })
pcall(vim.keymap.del, "n", "<S-h>")
pcall(vim.keymap.del, "n", "<S-l>")

-- ]c/[c: git hunk (diff 모드에선 vim 기본 동작). ]e/[e: 줄 이동. ]r/[r: 같은 심볼 참조로 이동.
local function hunk(dir)
  return function()
    if vim.wo.diff then
      vim.cmd.normal({ dir == "next" and "]c" or "[c", bang = true })
    else
      require("gitsigns").nav_hunk(dir)
    end
  end
end
map("n", "]c", hunk("next"), { desc = "Next Hunk (Zed ]c)" })
map("n", "[c", hunk("prev"), { desc = "Prev Hunk (Zed [c)" })
map("n", "]e", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Line Down (Zed ]e)" })
map("n", "[e", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Line Up (Zed [e)" })
map("n", "]r", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next Reference (Zed ]r)" })
map("n", "[r", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Prev Reference (Zed [r)" })

-- g]/g[: 진단 이동 (Zed g] / g[, ]d/[d와 같음).
map("n", "g]", function() vim.diagnostic.jump({ count = vim.v.count1, float = true }) end, { desc = "Next Diagnostic (Zed g])" })
map("n", "g[", function() vim.diagnostic.jump({ count = -vim.v.count1, float = true }) end, { desc = "Prev Diagnostic (Zed g[)" })

-- d 연산자 git 동작 (Zed vim_operator == d): do / dO / dp / du / dU.
-- diff 모드(:diffsplit, vimdiff)에선 vim 기본 do(diffget)/dp(diffput)를 그대로 쓴다.
local function gs() return require("gitsigns") end
local function then_next()
  vim.schedule(function() gs().nav_hunk("next") end)
end
map("n", "do", function()
  if vim.wo.diff then return vim.cmd.normal({ vim.v.count1 .. "do", bang = true }) end
  gs().preview_hunk_inline()
end, { desc = "Toggle Hunk Diff (Zed do)" })
map("n", "dp", function()
  if vim.wo.diff then return vim.cmd.normal({ vim.v.count1 .. "dp", bang = true }) end
  gs().reset_hunk()
end, { desc = "Restore Hunk (Zed dp)" })
map("n", "dO", function() gs().stage_hunk() end, { desc = "Toggle Staged (Zed dO)" })
map("n", "du", function() gs().stage_hunk(nil, nil, then_next) end, { desc = "Stage Hunk and Next (Zed du)" })
map("n", "dU", function() gs().stage_hunk(nil, nil, then_next) end, { desc = "Unstage Hunk and Next (Zed dU)" })

-- ── Zed keymap.json에 직접 넣어 두었던 space 단축키 ─────────────────────────
map("n", "<leader>kr", function()
  -- nvim 0.12+: 내장 :lsp restart (nvim-lspconfig의 :LspRestart는 제거됨)
  if vim.fn.exists(":LspRestart") == 2 then return vim.cmd("LspRestart") end
  vim.cmd("lsp restart")
end, { desc = "Restart Language Server" })
map("n", "<leader>gv", function() Snacks.lazygit(root()) end, { desc = "Git Panel (lazygit)" })
map("n", "<leader>dv", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics" })
map("n", "<leader>pv", function() Snacks.explorer.reveal() end, { desc = "Project Panel (Explorer)" })
-- stylua: ignore end
