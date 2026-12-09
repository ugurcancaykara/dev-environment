-- One todo list for all projects: ~/.local/share/nvim/dooing_todos.json
return {
  'atiladefreitas/dooing',
  cmd = 'Dooing',
  keys = {
    {
      '<leader>td',
      -- Not :Dooing, which can't close the list and prints a message every time.
      function()
        local ui = require 'dooing.ui'
        if not ui.is_window_open() then
          require('dooing.state').load_todos() -- another nvim may have changed the list
        end
        ui.toggle_todo_window()
      end,
      desc = 'Todo list',
    },
  },
  init = function()
    -- Skips the plugin's own setup(), whose defaults take <leader>tD from gitsigns.
    vim.g.loaded_dooing = 1
  end,
  opts = {
    keymaps = {
      toggle_window = false, -- set above, so the key loads the plugin
      open_project_todo = false,
      show_due_notification = false,
    },
    due_notifications = { enabled = false },
  },
}
