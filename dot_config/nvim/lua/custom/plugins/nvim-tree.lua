-- nvim-tree makes room before it closes only when it is the last window, and it counts ui2's message
-- and command line windows, so with ui2 on it never is: in `nvim .` the tree couldn't close. If no
-- other window shows a file, show the file used last beside it, or an empty buffer.
local function make_room(tree)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if win ~= tree and vim.api.nvim_win_get_config(win).relative == '' and vim.bo[buf].buftype == '' then
      return
    end
  end
  local last
  for _, b in ipairs(vim.fn.getbufinfo { buflisted = 1 }) do
    if vim.bo[b.bufnr].buftype == '' and b.name ~= '' and vim.fn.isdirectory(b.name) == 0 and (not last or b.lastused > last.lastused) then
      last = b
    end
  end
  if last then
    vim.cmd.sbuffer { last.bufnr, mods = { vertical = true } }
  else
    vim.cmd.vnew()
  end
end

local function close_tree()
  local tree = require('nvim-tree.api').tree.winid()
  if tree then
    make_room(tree)
    require('nvim-tree.api').tree.close()
  end
end

local function my_on_attach(bufnr)
  local api = require 'nvim-tree.api'

  local function opts(desc)
    return { desc = 'nvim-tree: ' .. desc, buffer = bufnr, silent = true, nowait = true }
  end

  api.map.on_attach.default(bufnr)

  vim.keymap.set('n', 'q', close_tree, opts 'Close')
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

    -- nvim-tree opens the tree with :vsplit, which puts it on the right (splitright), then moves it to
    -- the left. neorex places a window's pane when the window opens, before the move, so from the second
    -- time on the tree opened on the right. Split to the left while the tree opens.
    local api = require 'nvim-tree.api'
    local splitright
    local function restore()
      if splitright ~= nil then
        vim.o.splitright = splitright
        splitright = nil
      end
    end
    api.events.subscribe(api.events.Event.TreePreOpen, function()
      splitright = vim.o.splitright
      vim.o.splitright = false
      vim.schedule(restore) -- in case the tree fails to open
    end)
    api.events.subscribe(api.events.Event.TreeOpen, restore)

    vim.keymap.set('n', '<leader>e', function()
      if api.tree.winid() then
        close_tree()
      else
        api.tree.open()
      end
    end, { silent = true, desc = 'File tree' })
  end,
}
