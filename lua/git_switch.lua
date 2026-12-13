-- <leader>gw: 브랜치 고르고 `git switch`.
-- 로컬 + 원격 브랜치를 함께 보여준다. 원격 브랜치(remotes/origin/foo)를 고르면
-- `git switch foo`가 같은 이름의 추적 브랜치를 만들어 준다(이미 있으면 그쪽으로 이동).
-- 피커 안에서 <C-a> 새 브랜치, <C-x> 브랜치 삭제 (snacks 기본).

local function switch(picker, item)
  picker:close()
  if not item then
    return
  end
  local cmd
  if item.branch then
    local name = item.branch:match("^remotes/[^/]+/(.+)$") or item.branch
    cmd = { "git", "switch", name }
  elseif item.commit then
    cmd = { "git", "switch", "--detach", item.commit }
  else
    Snacks.notify.warn("No branch found", { title = "git switch" })
    return
  end
  Snacks.picker.util.cmd(cmd, function()
    Snacks.notify("Switched to " .. cmd[#cmd], { title = "git switch" })
    vim.cmd.checktime()
  end, { cwd = item.cwd })
end

vim.keymap.set("n", "<leader>gw", function()
  Snacks.picker.git_branches({ all = true, cwd = LazyVim.root.git(), confirm = switch })
end, { desc = "Git Switch Branch" })
