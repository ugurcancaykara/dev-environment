-- neorex only: keeps the command line in the current pane. Otherwise every `:` and `/` opens a new
-- Rex pane; a float attached to a window stays in that window's pane. `:` is a box in the middle,
-- `/` and `?` are at the bottom so they don't hide the matches.
local M = {}

local function place(win)
  local parent = vim.api.nvim_get_current_win()
  if parent == win then
    return
  end
  local w, h = vim.api.nvim_win_get_width(parent), vim.api.nvim_win_get_height(parent)
  local search = vim.fn.getcmdtype():match '[/?]' ~= nil
  local cfg = { relative = 'win', win = parent, row = 0, col = 0, width = w, border = 'none' }
  if not search and w > 24 and h > 4 then
    cfg.width = math.min(math.max(math.floor(w * 0.6), 40), 80, w - 2)
    cfg.col = math.floor((w - cfg.width - 2) / 2)
    cfg.border = 'rounded'
  end
  vim.api.nvim_win_set_config(win, cfg)
  -- Long commands wrap, so the height is known only once the width is set.
  local lines = math.min(vim.api.nvim_win_text_height(win, {}).all, math.max(h - 2, 1))
  local row = cfg.border == 'none' and h - lines or math.floor((h - lines - 2) / 2)
  vim.api.nvim_win_set_config(win, { relative = 'win', win = parent, row = row, col = cfg.col, height = lines })
end

function M.setup()
  local ui = require 'vim._core.ui2'
  local cmdline = require 'vim._core.ui2.cmdline'
  local show, hide = cmdline.cmdline_show, cmdline.cmdline_hide

  cmdline.cmdline_show = function(...)
    show(...)
    place(ui.wins.cmd)
  end

  cmdline.cmdline_hide = function(...)
    hide(...)
    -- Detach it, or it closes together with the window on `:q`.
    if cmdline.level == 0 and vim.api.nvim_win_is_valid(ui.wins.cmd) then
      vim.api.nvim_win_set_config(ui.wins.cmd, { relative = 'laststatus', row = 1, col = 0, width = 10000, border = 'none' })
    end
  end

  -- Questions like :confirm q. A clickable float stays in the pane too.
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('neorex-cmdline', { clear = true }),
    pattern = 'dialog',
    callback = function()
      vim.api.nvim_win_set_config(0, { mouse = true })
    end,
  })
end

return M
