# Neovim Setup

[LazyVim](https://www.lazyvim.org) 기반 개인 설정. 한글 입력기 자동 전환(macOS), D2Coding 폰트, TypeScript 7 네이티브 LSP(`tsc --lsp`, 구 tsgo), Claude 기반 AI 자동완성·채팅이 들어 있다.

## Dependencies

| 항목 | 용도 | 필수 |
| --- | --- | --- |
| Neovim ≥ 0.11.2 (LuaJIT 빌드) | LazyVim 요구 버전 | ✅ |
| git ≥ 2.19 | 플러그인 설치 (partial clone) | ✅ |
| C 컴파일러, curl, tree-sitter CLI | treesitter 파서 빌드 (CLI는 없으면 Mason이 설치) | ✅ |
| ripgrep, fd | 파일·문자열 검색 | ✅ |
| fzf, lazygit | 피커, `<leader>gg` git UI | 권장 |
| D2Coding Nerd Font | 터미널 폰트 (아이콘 포함) | 권장 |
| Node.js + TypeScript ≥ 7 | TS/JS LSP (`tsc --lsp`). 프로젝트의 TS가 7 미만이면 PATH의 tsc를 씀 | TS 작업 시 |
| ImageMagick, Ghostscript | 버퍼에 그림(PNG 외)·PDF 표시. Kitty 그래픽을 지원하는 터미널(Rex, Ghostty, Kitty) 필요 | 그림·PDF 볼 때 |
| macism | 노멀 모드에서 입력기를 ABC로 자동 전환 | macOS + 한글 입력 시 |
| `ANTHROPIC_API_KEY` 환경 변수 | minuet-ai 자동완성, CodeCompanion 채팅 | AI 기능 사용 시 |
| codebase-memory-mcp | CodeCompanion에 붙는 MCP 서버 | AI 채팅 사용 시 |
| nixd | Nix LSP (Mason 대신 PATH에서 찾음) | Nix 작업 시 |

## PDF 보기

PDF를 열면 첫 페이지가 그림으로 뜬다. `n`/`p` 다음·이전 페이지(`3n`처럼 숫자 가능), `gg`/`G` 처음·마지막, `12G` 12페이지로, `o` 미리보기 앱으로 열기.

## Install

설치 후 `nvim`을 처음 실행하면 lazy.nvim이 플러그인을 받는다. 끝나면 `:checkhealth lazyvim`으로 빠진 의존성을 확인한다.

### macOS

```zsh
brew install neovim git ripgrep fd fzf lazygit curl tree-sitter node imagemagick ghostscript
brew install --cask font-d2coding-nerd-font
brew tap laishulu/homebrew && brew install macism
npm i -g typescript

git clone git@github.com:jannabiforever/my-nvim-config.git ~/.config/nvim && rm -rf ~/.config/nvim/.git
```

터미널 설정에서 폰트를 `D2CodingLigature Nerd Font`로 바꾼다. Rex는 `⌘,` → Terminal › Typography에서 바꾸고, Terminal › Keyboard › Option key를 Alt로 둬야 `⌥L`/`⌥W` 같은 AI 자동완성 키가 nvim에 전달된다.

### Linux (Ubuntu/Debian)

배포판 저장소의 neovim은 오래된 경우가 많아 공식 릴리스를 받는다.

```bash
sudo apt install -y git ripgrep fd-find fzf curl build-essential unzip nodejs npm
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz && sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
sudo npm i -g typescript

git clone git@github.com:jannabiforever/my-nvim-config.git ~/.config/nvim && rm -rf ~/.config/nvim/.git
```

Arch는 `sudo pacman -S neovim git ripgrep fd fzf lazygit curl base-devel tree-sitter-cli nodejs npm`. 폰트는 [Nerd Fonts](https://www.nerdfonts.com/font-downloads)에서 D2Coding을 받아 `~/.local/share/fonts`에 넣고 `fc-cache -f`. 한글 자동 전환(macism)은 macOS 전용이라 Linux에서는 꺼진다.

### Windows (PowerShell)

```powershell
winget install Neovim.Neovim Git.Git BurntSushi.ripgrep.MSVC sharkdp.fd junegunn.fzf JesseDuffield.lazygit OpenJS.NodeJS
winget install --id=BrechtSanders.WinLibs.POSIX.UCRT -e   # C 컴파일러
npm i -g typescript

git clone git@github.com:jannabiforever/my-nvim-config.git $env:LOCALAPPDATA\nvim
Remove-Item -Recurse -Force $env:LOCALAPPDATA\nvim\.git
```

폰트는 [Nerd Fonts](https://www.nerdfonts.com/font-downloads)에서 D2Coding을 받아 설치하고 Windows Terminal 프로필에서 고른다.
