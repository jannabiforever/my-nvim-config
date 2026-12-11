# 이 레포의 LazyVim 설정을 바로 쓸 수 있는 Neovim 환경
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ARG NODE_MAJOR=22
ARG LAZYGIT_VERSION=0.57.0

# LazyVim이 쓰는 CLI: git, ripgrep, fd, lazygit, 빌드 도구(treesitter 파서 컴파일), unzip/curl(Mason)
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get install -y --no-install-recommends \
       git curl ca-certificates unzip tar gzip xz-utils build-essential \
       ripgrep fd-find locales \
    && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && locale-gen ko_KR.UTF-8 en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

# Neovim 최신 stable (LazyVim은 0.11+ 필요)
RUN arch="$(uname -m)"; case "$arch" in aarch64) arch=arm64 ;; esac \
    && curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${arch}.tar.gz" \
       | tar -xz -C /opt \
    && ln -sf "/opt/nvim-linux-${arch}/bin/nvim" /usr/local/bin/nvim

# lazygit (Ubuntu 24.04 apt에는 없음)
RUN arch="$(uname -m)"; case "$arch" in aarch64) arch=arm64 ;; esac \
    && curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_Linux_${arch}.tar.gz" \
       | tar -xz -C /usr/local/bin lazygit

# Node.js + TypeScript 7(`tsc --lsp`) + tree-sitter CLI(nvim-treesitter main 브랜치가 파서 빌드에 씀)
RUN arch="$(uname -m)"; case "$arch" in x86_64) arch=x64 ;; aarch64) arch=arm64 ;; esac \
    && ver="$(curl -fsSL https://nodejs.org/dist/index.json | grep -o "\"v${NODE_MAJOR}\.[0-9.]*\"" | head -1 | tr -d '"')" \
    && curl -fsSL "https://nodejs.org/dist/${ver}/node-${ver}-linux-${arch}.tar.xz" \
       | tar -xJ -C /usr/local --strip-components=1 \
    && npm i -g typescript@7 tree-sitter-cli \
    && npm cache clean --force

ENV LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
