-- AI chat and inline edits with Claude Code, on its own login. Guide: doc/codecompanion.md
return {
  {
    'olimorris/codecompanion.nvim',
    version = '*',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-treesitter/nvim-treesitter',
      'saghen/blink.cmp', -- completes / # and @ in the chat
    },
    cmd = { 'CodeCompanion', 'CodeCompanionChat', 'CodeCompanionActions', 'CodeCompanionCodeReview' },
    keys = {
      { '<leader>aa', desc = 'Chat: whole project' },
      { '<leader>aS', desc = "Chat: this file's repo" },
      { '<leader>ac', desc = 'Show/hide chat' },
      { '<leader>ap', mode = { 'n', 'v' }, desc = 'Actions' },
      { '<leader>ad', mode = 'v', desc = 'Add selection to chat' },
      { '<leader>ai', mode = { 'n', 'v' }, desc = 'Edit this file' },
    },
    config = function()
      -- Claude Code skips AGENTS.md if the project has a CLAUDE.md, in its folder or one above.
      -- Your own ~/.claude/CLAUDE.md doesn't make it skip.
      local function has_claude_md()
        local dirs = { vim.fn.getcwd() }
        vim.list_extend(dirs, vim.iter(vim.fs.parents(dirs[1])):totable())
        for _, dir in ipairs(dirs) do
          for _, name in ipairs { 'CLAUDE.md', 'CLAUDE.local.md', '.claude/CLAUDE.md' } do
            local own = dir == vim.uv.os_homedir() and name == '.claude/CLAUDE.md'
            if not own and vim.uv.fs_stat(vim.fs.joinpath(dir, name)) then
              return true
            end
          end
        end
        return false
      end

      require('codecompanion').setup {
        adapters = {
          acp = {
            claude_code = function()
              return require('codecompanion.adapters').extend('claude_code', {
                commands = {
                  default = { 'claude-agent-acp' },
                },
                defaults = {
                  -- No permission prompts. claude-agent-acp ignores the adapter's --yolo.
                  session_config_options = {
                    mode = 'bypassPermissions',
                  },
                  timeout = 30000, -- the first reply can be slow
                },
              })
            end,
            -- Inline is limited to the current buffer by its permission requests, which
            -- bypassPermissions skips.
            claude_inline = function()
              return require('codecompanion.adapters').extend('claude_code', {
                name = 'claude_inline',
                formatted_name = 'Claude Code (inline)',
                defaults = {
                  session_config_options = { mode = 'default' },
                  timeout = 30000,
                },
              })
            end,
          },
        },

        interactions = {
          chat = {
            adapter = 'claude_code',
            -- If you set `roles`, no spaces around the name: your message is then dropped.
          },
          inline = { adapter = 'claude_inline' },
        },

        -- Claude Code reads CLAUDE.md, .claude/ and .mcp.json itself, so send only the other tools' files.
        rules = {
          not_read_by_claude = {
            description = 'Rule files Claude Code does not read itself',
            files = {
              '.clinerules',
              '.cursorrules',
              '.goosehints',
              '.rules',
              '.windsurfrules',
              '.github/copilot-instructions.md',
              { path = 'AGENT.md', parser = 'claude' },
            },
          },
          agents_md = {
            description = 'AGENTS.md, which Claude Code skips when there is a CLAUDE.md',
            files = { { path = 'AGENTS.md', parser = 'claude' } },
          },
          opts = {
            chat = {
              autoload = function()
                return has_claude_md() and { 'not_read_by_claude', 'agents_md' } or 'not_read_by_claude'
              end,
            },
          },
        },

        opts = {
          log_level = 'ERROR',
        },
      }

      local map = vim.keymap.set

      -- A chat stays in the folder it was opened in. Terminal windows have their own
      -- (:lcd), so go to the right one first.
      local function open_chat_at(dir, label)
        local win_cwd = vim.fn.getcwd(0)
        vim.cmd('cd ' .. vim.fn.fnameescape(dir))
        if win_cwd ~= dir then
          vim.notify(('codecompanion: normalised cwd %s -> %s'):format(win_cwd, dir), vim.log.levels.INFO)
        end
        vim.notify('codecompanion root -> ' .. dir, vim.log.levels.INFO)
        vim.cmd('CodeCompanionChat ' .. (label or ''))
      end

      map('n', '<leader>aa', function()
        open_chat_at(vim.fn.getcwd(-1, -1)) -- the global folder, not the window's
      end, { desc = 'Chat: whole project' })

      map('n', '<leader>aS', function()
        local base = vim.fn.expand '%:p:h'
        if base == '' or vim.fn.isdirectory(base) == 0 then
          base = vim.fn.getcwd()
        end
        open_chat_at(vim.fs.root(base, '.git') or base)
      end, { desc = "Chat: this file's repo" })

      map('n', '<leader>ac', '<cmd>CodeCompanionChat Toggle<cr>', { desc = 'Show/hide chat' })
      map({ 'n', 'v' }, '<leader>ap', '<cmd>CodeCompanionActions<cr>', { desc = 'Actions' })

      -- With a selection, only those lines can change.
      map({ 'n', 'v' }, '<leader>ai', ':CodeCompanion<cr>', { silent = true, desc = 'Edit this file' })

      -- Back to normal mode afterwards, to add more selections.
      map('v', '<leader>ad', function()
        vim.cmd 'CodeCompanionChat Add'
        vim.schedule(function()
          if vim.fn.mode():match '^[iR]' then
            vim.cmd 'stopinsert'
          end
        end)
      end, { desc = 'Add selection to chat' })

      vim.cmd [[cabbrev cc CodeCompanion]]

      local grp = vim.api.nvim_create_augroup('CodeCompanionAutoRead', { clear = true })
      vim.api.nvim_create_autocmd('User', {
        group = grp,
        pattern = 'CodeCompanionFileEdited',
        callback = function(ev)
          local path = ev.data and ev.data.path
          local bufnr = path and vim.fn.bufnr(vim.fn.fnamemodify(path, ':p'))
          if bufnr and bufnr > 0 and vim.api.nvim_buf_is_loaded(bufnr) then
            vim.api.nvim_buf_call(bufnr, function()
              vim.cmd 'silent! checktime'
            end)
          else
            vim.cmd 'silent! checktime'
          end
        end,
        desc = 'Reload the buffer codecompanion just edited',
      })
    end,
  },
}
