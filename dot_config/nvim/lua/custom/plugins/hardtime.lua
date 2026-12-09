return {
  'm4xshen/hardtime.nvim',
  event = 'VeryLazy',
  dependencies = { 'MunifTanjim/nui.nvim' },
  opts = {
    disable_mouse = false,
    restriction_mode = 'hint',
    -- Leave the scroll keys to neoscroll.
    disabled_keys = {
      ['<C-d>'] = {},
      ['<C-u>'] = {},
      ['<C-e>'] = {},
      ['<C-y>'] = {},
    },
    -- The default hint also fires on <leader>li, which hardtime sees as "<Space>li".
    hints = {
      ['[^fFtT]li'] = false,
      ['[^fFtT>]li'] = {
        message = function()
          return 'Use a instead of li'
        end,
        length = 3,
      },
    },
    disabled_filetypes = {
      toggleterm = true,
    },
  },
  keys = {
    -- <leader>th is inlay hints.
    { '<leader>tH', '<cmd>Hardtime toggle<cr>', desc = 'Hardtime' },
    { '<leader>tr', '<cmd>Hardtime report<cr>', desc = 'Hardtime report' },
  },
}
