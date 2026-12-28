return {
  -- no item is selected when the menu opens, so <CR> is a plain newline unless one was
  -- picked with <Down>/<Up>/<C-n>/<C-p>; <C-y> still accepts the first item directly
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        list = { selection = { preselect = false } },
      },
    },
  },
}
