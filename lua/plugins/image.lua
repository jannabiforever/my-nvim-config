-- Images and PDFs in the buffer via snacks.nvim (Kitty graphics protocol).
-- Needs ImageMagick for anything but PNG, plus Ghostscript for PDF.
-- PDF page keys are in lua/pdf.lua.
return {
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      -- snacks only knows kitty, ghostty and wezterm. Rex draws the same protocol
      -- (libghostty) but sets TERM_PROGRAM=rex, so register it here.
      -- remote: send the image data itself instead of a file path, which doesn't
      -- depend on the Rex server being able to read files from nvim's machine.
      table.insert(require("snacks.image.terminal").envs(), {
        name = "rex",
        env = { TERM_PROGRAM = "^rex$" },
        supported = true,
        placeholders = true,
        remote = true,
      })
      opts.image = vim.tbl_deep_extend("force", opts.image or {}, { enabled = true })
      require("pdf").setup()

      -- snacks clears the image buffer after resetting 'modified', so :q and :e
      -- would complain about unsaved changes in a buffer that can't be edited.
      local image_buf = require("snacks.image.buf")
      local attach = image_buf._attach
      image_buf._attach = function(buf, ...)
        local ret = attach(buf, ...)
        if vim.api.nvim_buf_is_valid(buf) then
          vim.bo[buf].modified = false
        end
        return ret
      end
    end,
  },
}
