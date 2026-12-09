return {
  'lewis6991/gitsigns.nvim',
  opts = {
    signs = {
      add = { text = '+' },
      change = { text = '~' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
    },
    on_attach = function(bufnr)
      local gitsigns = require 'gitsigns'

      local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buffer = bufnr
        vim.keymap.set(mode, l, r, opts)
      end

      map('n', ']c', function()
        if vim.wo.diff then
          vim.cmd.normal { ']c', bang = true }
        else
          gitsigns.nav_hunk 'next'
        end
      end, { desc = 'Jump to next git [c]hange' })

      map('n', '[c', function()
        if vim.wo.diff then
          vim.cmd.normal { '[c', bang = true }
        else
          gitsigns.nav_hunk 'prev'
        end
      end, { desc = 'Jump to previous git [c]hange' })

      map('v', '<leader>hs', function()
        gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
      end, { desc = 'Stage selection' })
      map('v', '<leader>hr', function()
        gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
      end, { desc = 'Reset selection' })
      map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'Stage hunk' })
      map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'Reset hunk' })
      map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'Stage file' })
      map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'Reset file' })
      map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'Preview hunk' })
      map('n', '<leader>hi', gitsigns.preview_hunk_inline, { desc = 'Preview hunk inline' })
      map('n', '<leader>hb', function()
        gitsigns.blame_line { full = true }
      end, { desc = 'Blame line' })
      map('n', '<leader>hd', gitsigns.diffthis, { desc = 'Diff with staged' })
      map('n', '<leader>hD', function()
        gitsigns.diffthis '@'
      end, { desc = 'Diff with last commit' })
      map('n', '<leader>hq', gitsigns.setqflist, { desc = 'Hunks in this file to quickfix' })
      map('n', '<leader>hQ', function()
        gitsigns.setqflist 'all'
      end, { desc = 'Hunks in the repo to quickfix' })
      map('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = 'Git blame on the line' })
      map('n', '<leader>tw', gitsigns.toggle_word_diff, { desc = 'Changed words in git lines' })
      map('n', '<leader>tD', function()
        gitsigns.diffthis(nil, { unified = true })
      end, { desc = 'Deleted git lines' })
      map({ 'o', 'x' }, 'ih', gitsigns.select_hunk, { desc = 'Git hunk' })
    end,
  },
}
