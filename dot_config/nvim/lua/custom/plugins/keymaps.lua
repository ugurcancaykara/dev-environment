-- The general keys. Menu names are in init.lua (which-key). The other keys are with their plugin:
--   <leader>a  AI chat            codecompanion.lua (<leader>a: is in this file)
--   <leader>c  code, per language c.lua, go.lua, rust.lua, typescript.lua; cs/cS treesitter-textobjects.lua
--   <leader>d  debug              dap.lua
--   <leader>e  file tree          nvim-tree.lua
--   <leader>h  git hunks          gitsigns.lua (and tb, tw, tD, ih)
--   <leader>t  toggles            dooing.lua (td), hardtime.lua (tH, tr), split-maximizer.lua (tm), init.lua (th);
--                                 te and tv are in this file
--   <leader>w  session            auto-session.lua
--   <leader>x  lists              trouble.lua
--   gd, gD, grr, gri, grt         init.lua (LspAttach)
--   s, ys, ds, cs                 substitute.lua, init.lua (mini.surround)
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

-- Claude writes a Vim command for you: custom/claude_cmd.lua
map('n', '<leader>a:', function()
  require('custom.claude_cmd').prompt()
end, 'Vim command from a description')
map('x', '<leader>a:', function()
  vim.api.nvim_feedkeys(vim.keycode '<Esc>', 'nx', false) -- leave visual mode, so '< and '> point at the selection
  require('custom.claude_cmd').prompt "'<,'>"
end, 'Vim command for the selection')
vim.api.nvim_create_user_command('ClaudeCmd', function(o)
  require('custom.claude_cmd').ask(o.args, o.range > 0 and (o.line1 .. ',' .. o.line2) or nil)
end, { nargs = '+', range = true, desc = 'Vim command from a description' })

-- [[ <leader> + one key ]]

map('n', '<leader><leader>', '<cmd>Telescope buffers<cr>', 'Open buffers')
map('n', '<leader>/', function()
  require('telescope.builtin').current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
    winblend = 10,
    previewer = false,
  })
end, 'Search in this file')

-- <leader>m: one terminal per repo.
local repo_terms = {}

vim.keymap.set('n', '<leader>m', function()
  local Terminal = require('toggleterm.terminal').Terminal

  local cur = vim.api.nvim_get_current_buf()
  if vim.bo[cur].buftype == 'terminal' then
    for _, term in pairs(repo_terms) do
      if term.bufnr == cur then
        term:toggle()
        return
      end
    end
  end

  local base = vim.fn.expand '%:p:h'
  if base == '' or vim.fn.isdirectory(base) == 0 then
    base = vim.fn.getcwd()
  end
  local root = vim.fs.root(base, '.git') or base

  local term = repo_terms[root]
  local stale = term and term.bufnr and not vim.api.nvim_buf_is_valid(term.bufnr)
  if not term or stale then
    term = Terminal:new {
      dir = root,
      direction = 'horizontal',
      hidden = true,
      on_open = function(_)
        vim.cmd 'startinsert!'
      end,
    }
    repo_terms[root] = term
  end
  term:toggle()
end, { desc = "Terminal (in the file's repo)" })

require('custom.leaf').keep_session()
map('n', '<leader>o', function()
  local leaf = require 'custom.leaf'
  leaf.open(leaf.target())
end, 'Open in leaf')

-- Peek on macOS, explorer.exe on WSL (it needs a Windows path), xdg-open on Linux.
vim.keymap.set('n', '<leader>O', function()
  local leaf = require 'custom.leaf'
  local path = leaf.target()
  if not path then
    vim.notify('No file under cursor', vim.log.levels.WARN)
    return
  end
  if vim.fn.has('mac') == 1 then
    leaf.peek(path)
  elseif vim.fn.executable('explorer.exe') == 1 then
    local win = vim.fn.trim(vim.fn.system({ 'wslpath', '-w', path }))
    vim.fn.jobstart({ 'explorer.exe', win }, { detach = true })
  else
    vim.fn.jobstart({ 'xdg-open', path }, { detach = true })
  end
end, { desc = 'Open in Peek' })

-- [[ w: save ]]
-- Only normal mode: dw, cw and w in visual mode still move by word. Help, the lists and plugin
-- windows aren't files, so there w stays a motion.
vim.keymap.set('n', 'w', function()
  if vim.bo.buftype ~= '' then
    return 'w'
  end
  -- A new buffer has no name yet: type one.
  if vim.api.nvim_buf_get_name(0) == '' then
    return ':write '
  end
  return '<cmd>write<cr>'
end, { expr = true, desc = 'Save the file' })

-- [[ q and Q: close files ]]
-- They replace Vim's q (macro recording) and Q (replay the last macro). nvim-tree, help, quickfix and
-- other plugin windows keep their own q.

-- Whether no open file is left: every listed buffer is an empty [No Name].
local function no_file_left()
  for _, b in ipairs(vim.fn.getbufinfo { buflisted = 1 }) do
    if b.name ~= '' or b.linecount > 1 or (vim.api.nvim_buf_get_lines(b.bufnr, 0, 1, false)[1] or '') ~= '' then
      return false
    end
  end
  return true
end

-- q: closes the file and its split, unsaved changes and all. With no file left, quits Neovim.
vim.keymap.set('n', 'q', function()
  local buf = vim.api.nvim_get_current_buf()
  local bt = vim.bo[buf].buftype
  -- A plugin's window without its own q: close the window.
  if bt ~= '' and bt ~= 'terminal' and pcall(vim.api.nvim_win_close, 0, false) then
    return
  end
  if no_file_left() then
    vim.cmd 'qa!'
  else
    require('custom.buffers').close(buf, true)
  end
end, { desc = 'Close the file (quit when none is left)' })

-- Q: closes every file, unsaved changes and all. One window stays, with an empty buffer.
vim.keymap.set('n', 'Q', function()
  local win
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(w).relative == '' and vim.bo[vim.api.nvim_win_get_buf(w)].buftype == '' then
      win = w
      if w == vim.api.nvim_get_current_win() then
        break
      end
    end
  end
  local keep
  if win then
    vim.api.nvim_win_call(win, function()
      vim.cmd.enew()
      keep = vim.api.nvim_get_current_buf()
    end)
  end
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if b ~= keep and vim.bo[b].buflisted then
      pcall(vim.api.nvim_buf_delete, b, { force = true })
    end
  end
end, { desc = 'Close all files' })

-- [[ <leader>g: git ]]

map('n', '<leader>gb', '<cmd>Telescope git_branches<cr>', 'Branches')
map('n', '<leader>gC', '<cmd>Telescope git_commits<cr>', 'Commits')
map('n', '<leader>go', '<cmd>Telescope git_status<cr>', 'Changed files')

-- [[ <leader>l: LSP ]]

map('n', '<leader>la', vim.lsp.buf.code_action, 'Code action')
map('n', '<leader>ld', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', 'Diagnostics: this file')
map({ 'n', 'x' }, '<leader>lf', function()
  require('custom.format').run()
end, 'Format')
map('n', '<leader>li', '<cmd>checkhealth vim.lsp<cr>', 'LSP info')
map('n', '<leader>lI', '<cmd>Mason<cr>', 'Mason')
-- Same as ]d and [d.
map('n', '<leader>lj', function()
  vim.diagnostic.jump { count = 1 }
end, 'Next diagnostic')
map('n', '<leader>lk', function()
  vim.diagnostic.jump { count = -1 }
end, 'Previous diagnostic')
map('n', '<leader>ll', vim.lsp.codelens.run, 'Run code lens')
map('n', '<leader>lr', vim.lsp.buf.rename, 'Rename')
map('n', '<leader>ls', '<cmd>Telescope lsp_document_symbols<cr>', 'Symbols: this file')
map('n', '<leader>lS', '<cmd>Telescope lsp_dynamic_workspace_symbols<cr>', 'Symbols: project (type a name)')
map('n', '<leader>lw', '<cmd>Trouble diagnostics toggle<cr>', 'Diagnostics: project')

-- [[ <leader>s: search ]]

map('n', '<leader>s.', '<cmd>Telescope oldfiles<cr>', 'Recent files')
map('n', '<leader>s/', function()
  require('telescope.builtin').live_grep { grep_open_files = true, prompt_title = 'Live Grep in Open Files' }
end, 'Text in open files')
map('n', '<leader>sc', '<cmd>Telescope colorscheme<cr>', 'Colorschemes')
map('n', '<leader>sC', '<cmd>Telescope commands<cr>', 'Commands')
map('n', '<leader>sf', '<cmd>Telescope find_files<cr>', 'Files')
map('n', '<leader>sg', '<cmd>Telescope live_grep<cr>', 'Text in project (grep)')
map('n', '<leader>sh', '<cmd>Telescope help_tags<cr>', 'Help')
map('n', '<leader>sk', '<cmd>Telescope keymaps<cr>', 'Keymaps')
-- All sections (C functions are in 2 and 3), and every name a page has, not just the first.
map('n', '<leader>sM', function()
  local sections = { 'ALL' }
  local entry = require('telescope.make_entry').gen_from_apropos { sections = sections }
  require('telescope.builtin').man_pages {
    sections = sections,
    entry_maker = function(line)
      local e = entry(line)
      if e then
        e.ordinal = e.keyword
      end
      return e
    end,
  }
end, 'Man pages')
map('n', '<leader>sN', function()
  require('telescope.builtin').find_files { cwd = vim.fn.stdpath 'config' }
end, 'Neovim config files')
map('n', '<leader>sr', '<cmd>Telescope resume<cr>', 'Resume last search')
map('n', '<leader>sR', '<cmd>Telescope registers<cr>', 'Registers')
map('n', '<leader>ss', '<cmd>Telescope builtin<cr>', 'All Telescope pickers')
map({ 'n', 'v' }, '<leader>sw', function()
  require('telescope.builtin').grep_string()
end, 'Word under cursor, or the selection')

-- [[ <leader>t: toggles ]]

map('n', '<leader>te', function()
  local on = not vim.diagnostic.is_enabled { bufnr = 0 }
  vim.diagnostic.enable(on, { bufnr = 0 })
  vim.notify('Diagnostics in this file: ' .. (on and 'on' or 'off'))
end, 'Diagnostics in this file')
map('n', '<leader>tv', function()
  local on = not vim.diagnostic.config().virtual_text
  vim.diagnostic.config { virtual_text = on }
  vim.notify('Diagnostic messages at line end: ' .. (on and 'on' or 'off'))
end, 'Diagnostic messages at line end')

-- [[ Without <leader> ]]

map('n', '<S-l>', '<cmd>BufferLineCycleNext<cr>', 'Next buffer')
map('n', '<S-h>', '<cmd>BufferLineCyclePrev<cr>', 'Previous buffer')
map('n', 'gl', vim.diagnostic.open_float, 'Diagnostic on this line')

-- <, > and p are visual mode only ('x'). In select mode, as in snippet placeholders,
-- they are characters to type.
map('x', '<', '<gv^', 'Indent left')
map('x', '>', '>gv^', 'Indent right')
map('v', '<A-j>', ":m '>+1<CR>gv=gv", 'Move lines down')
map('v', '<A-k>', ":m '<-2<CR>gv=gv", 'Move lines up')
-- P replaces the selection and keeps the register, so the same text can be pasted again.
map('x', 'p', 'P', 'Paste, keep register')

-- Option-Delete deletes the word before the cursor, as in macOS text fields. Rex sends the left Option
-- key as Alt (Settings > Terminal > Keyboard), so it arrives as <M-BS>. Also on the : line.
vim.keymap.set({ 'i', 'c' }, '<M-BS>', '<C-w>', { desc = 'Delete the word before the cursor' })

vim.diagnostic.config({
  virtual_text = true, -- the message at the end of the line
  severity_sort = true,
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  float = {
    source = true,
    header = '',
    prefix = '',
  },
  -- Show the message after a jump (:help diagnostic-on-jump-example).
  jump = {
    on_jump = function(diagnostic, bufnr)
      if diagnostic then
        vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
      end
    end,
  },
})

return {}
