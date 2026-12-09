-- Closes a buffer and its windows, like :bd. If no other window shows a file, the window stays and
-- shows the previous buffer, so nvim-tree or a terminal doesn't fill the screen.
local M = {}

-- A file, so not nvim-tree, a terminal, help or a float.
local function other_file_window(buf)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local b = vim.api.nvim_win_get_buf(win)
    if b ~= buf and vim.api.nvim_win_get_config(win).relative == '' and vim.bo[b].buftype == '' then
      return true
    end
  end
  return false
end

-- force: unsaved changes are lost.
function M.close(buf, force)
  if not buf or buf == 0 then
    buf = vim.api.nvim_get_current_buf()
  end
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  if vim.bo[buf].modified and not force then
    vim.notify('Buffer has unsaved changes', vim.log.levels.WARN)
    return
  end
  if not other_file_window(buf) then
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
      vim.api.nvim_win_call(win, function()
        vim.cmd 'bprevious'
        if vim.api.nvim_get_current_buf() == buf then
          vim.cmd 'enew'
        end
      end)
    end
  end
  -- Also closes the windows still showing it.
  vim.api.nvim_buf_delete(buf, { force = force or vim.bo[buf].buftype == 'terminal' })
end

return M
