-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- .devcontainer가 있는 프로젝트면 컨테이너 안에서 다시 열지 묻는다 (lua/devcontainer.lua)
require("devcontainer").setup()

-- 터미널 기본 배경을 컬러스킴 배경에 맞춘다: Rex 창 여백/타이틀바가 어두워졌다 밝아지는 흔들림 방지 (lua/term_bg.lua)
require("term_bg").setup()

-- 셸 터미널을 오른쪽 패널로 연다 (lua/panels.lua). explorer 위치는 lua/plugins/panels.lua
require("panels").setup()

-- 공백 표시: Zed처럼 선택 영역 안에서만 "·" (lua/whitespace.lua)
require("whitespace").setup()
