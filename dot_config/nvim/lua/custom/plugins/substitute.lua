-- Replaces text with what you last copied. For Vim's own s, use cl.
return {
  'gbprod/substitute.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local substitute = require 'substitute'

    substitute.setup()

    -- Does nothing in read-only buffers like NvimTree and help.
    local function safe(fn)
      return function()
        if vim.bo.modifiable then
          fn()
        end
      end
    end

    vim.keymap.set('n', 's', safe(substitute.operator), { desc = 'Substitute with motion' })
    vim.keymap.set('n', 'ss', safe(substitute.line), { desc = 'Substitute line' })
    vim.keymap.set('n', 'S', safe(substitute.eol), { desc = 'Substitute to end of line' })
    vim.keymap.set('x', 's', safe(substitute.visual), { desc = 'Substitute in visual mode' })
  end,
}
