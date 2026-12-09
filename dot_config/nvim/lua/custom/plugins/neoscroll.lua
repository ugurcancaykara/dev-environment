-- The scroll animation: one of the presets below.
local ACTIVE = 'sine'

local presets = {
  sine = { easing = 'sine', duration = 200, half = 120 },
  cubic = { easing = 'cubic', duration = 200, half = 120 },
  circular = { easing = 'circular', duration = 200, half = 120 },
  slow = { easing = 'quadratic', duration = 420, half = 220 },
  linear = { easing = 'linear', duration = 340, half = 180 },
  quint = { easing = 'quintic', duration = 400, half = 220 },
}

return {
  'karb94/neoscroll.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local neoscroll = require 'neoscroll'
    local p = presets[ACTIVE] or presets.sine

    neoscroll.setup {
      -- <C-u> and <C-d> are mapped below.
      mappings = {
        '<C-b>',
        '<C-f>',
        '<C-y>',
        '<C-e>',
        'zt',
        'zz',
        'zb',
      },
      respect_scrolloff = true,
      easing = p.easing,
      post_hook = function(info)
        -- Center the cursor after <C-d> and <C-u>, like <C-d>zz.
        if info == 'center' then
          vim.defer_fn(function()
            neoscroll.zz { half_win_duration = p.half }
          end, 10)
        end
      end,
    }

    local function centered_scroll(fn)
      return function()
        fn { duration = p.duration, info = 'center' }
      end
    end

    local keymap = {
      ['<C-u>'] = centered_scroll(neoscroll.ctrl_u),
      ['<C-d>'] = centered_scroll(neoscroll.ctrl_d),
    }
    local modes = { 'n', 'v', 'x' }
    for key, func in pairs(keymap) do
      vim.keymap.set(modes, key, func, { desc = 'Neoscroll ' .. key .. ' (centered)' })
    end
  end,
}
