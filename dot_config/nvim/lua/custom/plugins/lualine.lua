return {
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-mini/mini.nvim' }, -- icons
    event = 'VeryLazy',
    -- A function, so it runs after the colorscheme is set.
    opts = function()
      return {
        options = {
          theme = vim.g.colors_name == 'neorex' and 'neorex' or 'auto',
          component_separators = { left = '', right = '' },
          section_separators = { left = '', right = '' },
          globalstatus = true,
        },
        sections = {
          lualine_a = { 'mode' },
          lualine_b = { 'branch', 'diff', 'diagnostics' },
          lualine_c = { { 'filename', path = 1 } },
          lualine_x = { 'encoding', 'fileformat', 'filetype' },
          lualine_y = { 'progress' },
          lualine_z = { 'location' },
        },
      }
    end,
  },
}
