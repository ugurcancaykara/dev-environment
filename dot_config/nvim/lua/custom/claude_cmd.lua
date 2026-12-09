-- <leader>a: and :ClaudeCmd. Claude writes the command, you press Enter to run it.
-- :CodeCompanionCmd does the same, but only with an API key.
local M = {}

local SYSTEM =
  [[You write one Neovim Ex command for the user's request. Reply with the command only: plain text on one line, no backticks, no explanation, no leading colon.]]

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = 'Claude' })
end

-- Haiku sometimes adds backticks or a leading colon anyway.
local function clean(reply)
  local line = vim.trim(reply):gsub('^```%w*%s*', ''):gsub('%s*```$', '')
  line = vim.trim(vim.split(line, '\n')[1] or ''):gsub('^`(.*)`$', '%1'):gsub('^:', '')
  return line
end

---@param request string
---@param range? string the lines the command is for, such as '<,'> or 5,10
function M.ask(request, range)
  if vim.fn.executable 'claude' == 0 then
    return notify('claude is not installed', vim.log.levels.ERROR)
  end
  local prompt = ('Filetype: %s. Request: %s'):format(vim.bo.filetype ~= '' and vim.bo.filetype or 'none', request)
  if range then
    prompt = prompt .. ('\nOnly for lines %s: start the command with %s'):format(range, range)
  end
  notify 'Writing the command...'
  vim.system({
    'claude',
    '-p',
    '--model',
    'haiku',
    '--system-prompt',
    SYSTEM,
    '--tools',
    '',
    '--strict-mcp-config',
    '--disable-slash-commands',
    '--no-session-persistence',
    '--setting-sources',
    '',
    prompt,
  }, { text = true }, function(res)
    vim.schedule(function()
      local cmd = res.code == 0 and clean(res.stdout or '') or ''
      if cmd == '' then
        return notify('No command: ' .. vim.trim(res.stderr or res.stdout or ''), vim.log.levels.ERROR)
      end
      vim.fn.histadd('cmd', cmd)
      if vim.api.nvim_get_mode().mode == 'n' then
        vim.api.nvim_feedkeys(':' .. cmd, 'n', false)
      else
        notify('Ready: press : then <Up>\n' .. cmd)
      end
    end)
  end)
end

function M.prompt(range)
  vim.ui.input({ prompt = 'Vim command for: ' }, function(request)
    if request and vim.trim(request) ~= '' then
      M.ask(request, range)
    end
  end)
end

return M
