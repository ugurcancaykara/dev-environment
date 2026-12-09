return {
  'folke/trouble.nvim',
  dependencies = { 'nvim-mini/mini.nvim', 'folke/todo-comments.nvim' }, -- mini.nvim: icons
  opts = {
    focus = true,
    multiline = true,
  },
  cmd = 'Trouble',
  keys = {
    -- Diagnostics: <leader>ld and <leader>lw, in keymaps.lua.
    { '<leader>xq', '<cmd>Trouble quickfix toggle<CR>', desc = 'Quickfix' },
    { '<leader>xl', '<cmd>Trouble loclist toggle<CR>', desc = 'Location list' },
    { '<leader>xt', '<cmd>Trouble todo toggle<CR>', desc = 'TODO comments' },
  },
}
