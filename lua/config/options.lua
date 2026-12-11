-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- 폰트: 터미널 nvim은 터미널 설정의 폰트를 쓴다. 이 값은 Neovide 같은 GUI에만 적용된다.
-- brew install --cask font-d2coding-nerd-font (Nerd Font판이어야 LazyVim 아이콘이 깨지지 않음)
vim.o.guifont = "D2CodingLigature Nerd Font,D2Coding:h14"

-- TypeScript LSP: tsgo(네이티브 TS 7). TS 7부터 tsgo가 `tsc --lsp`로 합쳐져 LazyVim에선 이름이 "tsc"다.
-- 필요: PATH나 프로젝트 node_modules에 TypeScript 7 이상 (npm i -g typescript)
vim.g.lazyvim_ts_lsp = "tsc"
