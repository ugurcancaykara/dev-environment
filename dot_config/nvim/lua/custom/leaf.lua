-- Opens files in leaf (<leader>o, <C-o> in Telescope) or Peek (<leader>O).
local M = {}

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.WARN, { title = 'leaf' })
end

local function program(name, fallbacks)
  local found = vim.fn.exepath(name)
  if found ~= '' then
    return found
  end
  for _, path in ipairs(fallbacks or {}) do
    path = vim.fn.expand(path)
    if vim.fn.executable(path) == 1 then
      return path
    end
  end
end

-- The file under the cursor in nvim-tree, otherwise the current buffer's file.
function M.target()
  if vim.bo.filetype == 'NvimTree' then
    local ok, api = pcall(require, 'nvim-tree.api')
    local node = ok and api.tree.get_node_under_cursor()
    return node and node.absolute_path
  end
  local path = vim.fn.expand '%:p'
  if path ~= '' then
    return path
  end
end

-- `rex` finds its session from REX_BLOCK, the pane Neovim started in. neorex replaces that pane as
-- windows close and open, and once it's gone `rex split` fails with "block target default is
-- ambiguous". Call this at startup, while the pane still exists: it keeps the session in REX_SESSION.
function M.keep_session()
  if not vim.env.REX_BLOCK or vim.env.REX_SESSION then
    return
  end
  local rex = program 'rex'
  if not rex then
    return
  end
  vim.system({ rex, 'whoami', '--json' }, { text = true }, function(res)
    local ok, info = pcall(vim.json.decode, res.stdout or '')
    if ok and type(info) == 'table' and info.session_id then
      vim.schedule(function()
        vim.env.REX_SESSION = info.session_id
      end)
    end
  end)
end

-- In a new Rex pane, or in a terminal split outside Rex. For a folder, leaf shows its file picker.
function M.open(path)
  if not path or path == '' then
    return notify 'No file under the cursor'
  end
  path = vim.fn.fnamemodify(path, ':p'):gsub('/$', '')
  local leaf = program('leaf', { '/opt/homebrew/bin/leaf', '~/.cargo/bin/leaf' })
  if not leaf then
    return notify 'leaf is not installed (brew install deepanshumishraa/tap/leaf)'
  end
  local is_dir = vim.fn.isdirectory(path) == 1
  local dir = is_dir and path or vim.fn.fnamemodify(path, ':h')
  local cmd = is_dir and { leaf, 'open' } or { leaf, 'open', path }

  local rex = vim.env.REX_SERVER and program 'rex'
  if not rex then
    vim.cmd 'botright vsplit'
    vim.fn.jobstart(cmd, { term = true, cwd = dir })
    vim.cmd.startinsert()
    return
  end

  local args = { rex, 'split', '--cwd', dir, '--label', 'leaf · ' .. vim.fn.fnamemodify(path, ':t'), '--' }
  vim.list_extend(args, cmd)
  vim.system(args, { text = true }, function(res)
    if res.code ~= 0 then
      vim.schedule(function()
        notify('rex split failed: ' .. vim.trim((res.stderr or '') .. (res.stdout or '')), vim.log.levels.ERROR)
      end)
    end
  end)
end

local peek_types = {}
for ext in ('png jpg jpeg webp gif svg heic avif tiff bmp pdf md html'):gmatch '%S+' do
  peek_types[ext] = true
end

function M.peek(path)
  if not path or path == '' then
    return notify 'No file under the cursor'
  end
  local ext = vim.fn.fnamemodify(path, ':e'):lower()
  if not peek_types[ext] then
    return notify(('Peek does not show .%s files; <leader>o opens it in leaf'):format(ext))
  end
  local peek = program('peek', { '~/bin/peek', '~/.local/bin/peek' })
  if not peek then
    return notify 'peek is not installed'
  end
  vim.system({ peek, '-t', vim.fn.fnamemodify(path, ':t'), path }, { text = true }, function(res)
    if res.code ~= 0 then
      vim.schedule(function()
        notify('peek failed: ' .. vim.trim(res.stderr or ''), vim.log.levels.ERROR)
      end)
    end
  end)
end

-- The absolute path of a Telescope entry.
function M.entry_path(entry)
  if not entry then
    return nil
  end
  local path = entry.path or entry.filename
  if not path and type(entry.value) == 'string' then
    path = entry.value
  end
  if not path then
    return nil
  end
  if not vim.startswith(path, '/') then
    path = vim.fs.joinpath(entry.cwd or vim.fn.getcwd(), path)
  end
  return vim.fs.normalize(path)
end

function M.telescope_open(prompt_bufnr)
  local entry = require('telescope.actions.state').get_selected_entry()
  require('telescope.actions').close(prompt_bufnr)
  M.open(M.entry_path(entry))
end

return M
