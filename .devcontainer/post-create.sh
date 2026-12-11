#!/usr/bin/env bash
# 워크스페이스(이 레포)를 ~/.config/nvim 으로 쓰고, 플러그인을 lazy-lock.json 버전으로 설치한다.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$HOME/.config"
if [ ! -e "$HOME/.config/nvim" ]; then
  ln -s "$repo" "$HOME/.config/nvim"
fi

nvim --headless "+Lazy! restore" +qa
# Mason 도구(lua-language-server 등)는 처음 nvim을 열 때 자동으로 설치된다.
