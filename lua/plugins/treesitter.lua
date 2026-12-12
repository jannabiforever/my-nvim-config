-- LazyVim 기본 파서 목록에 없는 언어 추가.
-- rust 파서가 없으면 mini.ai의 af/if 같은 treesitter 텍스트오브젝트가
-- "Can not get parser ... rust" 에러를 낸다.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "rust", "ron" } },
  },
}
