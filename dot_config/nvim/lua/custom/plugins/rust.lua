return {
  {
    'mrcjkb/rustaceanvim',
    version = '^8',
    lazy = false,
    init = function()
      vim.g.rustaceanvim = function()
        return {
          tools = {
            test_executor = 'background',
            code_actions = {
              ui_select_fallback = true,
            },
            float_win_config = {
              auto_focus = false,
            },
          },

          server = {
            capabilities = require('blink.cmp').get_lsp_capabilities(),
          on_attach = function(_, bufnr)
            local map = function(keys, cmd, desc)
              vim.keymap.set('n', keys, cmd, { buffer = bufnr, desc = desc })
            end

            -- Groups related actions, unlike the general <leader>la.
            map('<leader>la', function()
              vim.cmd.RustLsp 'codeAction'
            end, 'Code action')

            map('K', function()
              vim.cmd.RustLsp { 'hover', 'actions' }
            end, 'Hover actions')

            map('<leader>cm', function()
              vim.cmd.RustLsp 'expandMacro'
            end, 'Expand macro')

            map('<leader>cd', function()
              vim.cmd.RustLsp 'openDocs'
            end, 'Open docs.rs')

            map('<leader>cr', function()
              vim.cmd.RustLsp 'runnables'
            end, 'Run...')

            map('<leader>cD', function()
              vim.cmd.RustLsp 'debuggables'
            end, 'Debug...')

            map('<M-k>', function()
              vim.cmd.RustLsp { 'moveItem', 'up' }
            end, 'Move item up')
            map('<M-j>', function()
              vim.cmd.RustLsp { 'moveItem', 'down' }
            end, 'Move item down')

            map('<leader>cc', function()
              vim.cmd.RustLsp 'flyCheck'
            end, 'Run Clippy')

            map('<leader>cw', function()
              vim.cmd.RustLsp 'reloadWorkspace'
            end, 'Reload workspace')

            map('J', function()
              vim.cmd.RustLsp 'joinLines'
            end, 'Join lines')
          end,

          default_settings = {
            ['rust-analyzer'] = {
              check = {
                command = 'clippy',
              },

              cargo = {
                allFeatures = true,
                loadOutDirsFromCheck = true,
                buildScripts = {
                  enable = true,
                },
              },

              procMacro = {
                enable = true,
                attributes = {
                  enable = true,
                },
              },

              inlayHints = {
                bindingModeHints = { enable = false },
                chainingHints = { enable = true },
                closingBraceHints = { enable = true, minLines = 20 },
                closureReturnTypeHints = { enable = 'with_block' },
                lifetimeElisionHints = {
                  enable = 'skip_trivial',
                  useParameterNames = true,
                },
                maxLength = 25,
                parameterHints = { enable = true },
                typeHints = {
                  enable = true,
                  hideClosureInitialization = false,
                  hideNamedConstructor = false,
                },
              },

              diagnostics = {
                enable = true,
              },

              completion = {
                autoimport = { enable = true },
                postfix = { enable = true },
                callable = { snippets = 'fill_arguments' },
              },

              -- 'client' avoids inotify issues on large repos.
              files = {
                watcher = 'client',
                excludeDirs = {
                  '.direnv',
                  '.git',
                  '.github',
                  'node_modules',
                  'target',
                  'venv',
                  '.venv',
                },
              },
            },
          },
        },
      }
      end
    end,
  },
}
