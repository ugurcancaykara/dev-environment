local function my_on_attach(bufnr)
  local api = require 'nvim-tree.api'

  local function opts(desc)
    return { desc = 'nvim-tree: ' .. desc, buffer = bufnr, silent = true, nowait = true }
  end

  api.map.on_attach.default(bufnr)

  vim.keymap.set('n', '<C-t>', api.tree.change_root_to_parent, opts 'Up')
  vim.keymap.set('n', '?', api.tree.toggle_help, opts 'Help')

  vim.keymap.set('n', '<leader>cd', function()
    local node = api.tree.get_node_under_cursor()
    if not node then
      return
    end
    local path = node.absolute_path
    if node.type ~= 'directory' then
      path = vim.fn.fnamemodify(path, ':h')
    end
    vim.cmd.cd(vim.fn.fnameescape(path))
    api.tree.change_root(path)
    vim.notify('cwd -> ' .. path)
  end, opts 'CD to node (set cwd + tree root)')
end

return {
  'nvim-tree/nvim-tree.lua',
  version = '*',
  lazy = false,
  dependencies = {
    'nvim-mini/mini.nvim', -- icons
  },
  config = function()
    require('nvim-tree').setup {
      on_attach = my_on_attach,
      sync_root_with_cwd = true,
      respect_buf_cwd = true,
      update_focused_file = {
        enable = true,
      },
      view = {
        width = 38,
      },
      renderer = {
        group_empty = true,
      },
      filters = {
        dotfiles = true,
      },
    }
  end,
}
