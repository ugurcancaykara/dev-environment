-- Formats on save and on <leader>lf, with the formatter the repo is set up for. Without one, the
-- file stays as it is.
--   Go                  golangci-lint fmt where .golangci.yml enables formatters, else goimports
--                       (gofmt's style plus the imports)
--   JS, TS, CSS, JSON,  Biome or Prettier, only where the repo has a config for it
--   YAML, Markdown...   (require_cwd, init.lua)
--   Python              black, isort or ruff, only where pyproject.toml or ruff.toml has it
--   Lua                 StyLua, only where stylua.toml exists
--   C, C++              clangd (clang-format), only where .clang-format exists
--   Rust, Terraform...  their one standard style
local M = {}

-- The content of the nearest of these files, going up from the buffer's folder, or ''.
local function read_up(bufnr, names)
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
  local path = vim.fs.find(names, { upward = true, path = dir, type = 'file' })[1]
  local file = path and io.open(path, 'r')
  if not file then
    return ''
  end
  local text = file:read '*a'
  file:close()
  return text
end

function M.go(bufnr)
  local config = read_up(bufnr, { '.golangci.yml', '.golangci.yaml' })
  -- What's under `formatters:`, up to the next top-level key.
  local section = ('\n' .. config .. '\nend'):match '\nformatters:[^\n]*(\n.-)\n%a'
  if section and section:find '\n%s+enable:' then
    return { 'golangci-lint' } -- conform's name for `golangci-lint fmt`
  end
  return { 'goimports' }
end

function M.python(bufnr)
  local project = read_up(bufnr, { 'pyproject.toml' })
  local ruff = read_up(bufnr, { 'ruff.toml', '.ruff.toml' })
  local formatters = {}
  if project:find('[tool.isort]', 1, true) then
    table.insert(formatters, 'isort')
  end
  if project:find('[tool.black]', 1, true) then
    table.insert(formatters, 'black')
  elseif ruff ~= '' or project:find('[tool.ruff', 1, true) then
    -- Ruff sorts imports only where its "I" rules are on.
    if (ruff .. project):find '["\']I["\']' then
      table.insert(formatters, 'ruff_organize_imports')
    end
    table.insert(formatters, 'ruff_format')
  end
  return formatters
end

-- Filetypes the language server doesn't format when the repo has no formatter.
local no_lsp = {}
for _, ft in ipairs {
  'c', 'cpp', 'css', 'go', 'graphql', 'html', 'javascript', 'javascriptreact', 'json', 'jsonc',
  'lua', 'markdown', 'python', 'svelte', 'toml', 'typescript', 'typescriptreact', 'yaml',
} do
  no_lsp[ft] = true
end

function M.opts(bufnr)
  local ft = vim.bo[bufnr].filetype
  local lsp = not no_lsp[ft]
  if ft == 'c' or ft == 'cpp' then
    lsp = read_up(bufnr, { '.clang-format', '_clang-format' }) ~= ''
  end
  return { timeout_ms = 1500, lsp_format = lsp and 'fallback' or 'never' }
end

-- <leader>lf
function M.run()
  local opts = M.opts(0)
  opts.async = true
  opts.quiet = true
  if not require('conform').format(opts) then
    vim.notify 'This repo has no formatter set up for this file'
  end
end

return M
