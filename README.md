# Neovim Setup

```zsh
git clone git@github.com:jannabiforever/my-nvim-config.git ~/.config/nvim && rm -rf ~/.config/nvim/.git
```

## 필요한 설치 (macOS)

```zsh
# 한글 입력기 자동 전환 (노멀 모드 → ABC, 인서트 모드 → 직전 입력기)
brew tap laishulu/homebrew && brew install macism

# 폰트: 터미널(Rex 등) 설정에서 "D2CodingLigature Nerd Font" 선택
brew install --cask font-d2coding-nerd-font

# TypeScript LSP (TS 7의 네이티브 `tsc --lsp`, 구 tsgo)
npm i -g typescript
```
