return {
  'akinsho/bufferline.nvim',
  dependencies = { 'nvim-mini/mini.nvim' }, -- icons
  version = '*',
  opts = {
    options = {
      -- true: closes the buffer even with unsaved changes, which are lost.
      close_command = function(buf)
        require('custom.buffers').close(buf, true)
      end,
      right_mouse_command = function(buf)
        require('custom.buffers').close(buf, true)
      end,
      buffer_close_icon = '',
      max_name_length = 30,
      max_prefix_length = 30,
      tab_size = 21,
      offsets = { { filetype = 'NvimTree', text = '', padding = 1 } },
      enforce_regular_tabs = true,
    },
    -- Underlines the folder in front of two files with the same name. neorex's colors are terminal
    -- palette numbers, which bufferline can't read, so the rest of the bar keeps its defaults.
    highlights = {
      duplicate = { underline = true },
      duplicate_selected = { underline = true },
      duplicate_visible = { underline = true },
    },
  },
}
