if not (vim.env.LANG or ''):find('UTF%-8') then
  vim.env.LANG = 'en_US.UTF-8'
end
vim.env.LC_ALL = vim.env.LC_ALL ~= '' and vim.env.LC_ALL or vim.env.LANG
vim.env.LC_CTYPE = vim.env.LC_CTYPE ~= '' and vim.env.LC_CTYPE or vim.env.LANG

-- Must be set before the plugins load.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- No plugin here needs these.
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0

-- localoptions: auto-session restores filetype and highlighting too.
vim.opt.sessionoptions = 'blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions'

-- [[ Options ]]

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'

-- XTSHIFTESCAPE: Ghostty passes Shift+click to Neovim, so it selects within one split.
io.write('\x1b[>1s')
vim.api.nvim_create_autocmd('VimLeave', {
  group = vim.api.nvim_create_augroup('ghostty-shift-escape', { clear = true }),
  callback = function()
    io.write('\x1b[>0s')
  end,
})

vim.opt.showmode = false -- lualine shows it

-- Scheduled because it can slow down startup.
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- Cmd+V in a terminal buffer: send it as a bracketed paste, not as typed keys.
vim.paste = (function(orig)
  return function(lines, phase)
    if vim.bo.buftype == 'terminal' then
      local chan = vim.bo.channel
      if chan ~= 0 then
        local text = table.concat(lines, '\n')
        if phase == -1 then
          vim.fn.chansend(chan, '\27[200~' .. text .. '\27[201~')
          return true
        elseif phase == 1 then
          vim.fn.chansend(chan, '\27[200~' .. text)
          return true
        elseif phase == 2 then
          vim.fn.chansend(chan, text)
          return true
        elseif phase == 3 then
          vim.fn.chansend(chan, text .. '\27[201~')
          return true
        end
      end
    end
    return orig(lines, phase)
  end
end)(vim.paste)

vim.opt.breakindent = true
vim.opt.undofile = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.confirm = true -- :q with unsaved changes asks to save
vim.opt.winborder = 'rounded'

-- Neovim's own message and command line UI (experimental, :help ui2). Messages show in a corner
-- for 4 seconds, g< brings them back. The box for `:` is tiny-cmdline.lua.
vim.o.cmdheight = 0
local function enable_ui2()
  require('vim._core.ui2').enable { msg = { targets = 'msg' } }
  if vim.g.neorex then
    require('custom.neorex_cmdline').setup()
  end
end
if #vim.api.nvim_list_uis() > 0 then
  enable_ui2()
else
  -- neorex attaches its screen after startup, and ui2 does nothing without one.
  vim.api.nvim_create_autocmd('UIEnter', { once = true, callback = enable_ui2 })
end

-- [[ Keymaps ]]

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
vim.keymap.set('t', '<S-LeftMouse>', '<C-\\><C-n><S-LeftMouse>', { desc = 'Shift+Click visual select from terminal' })

vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- [[ Autocommands ]]

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    -- hl_op replaces on_yank in Neovim 0.13; older versions only have on_yank.
    (vim.hl.hl_op or vim.hl.on_yank)()
  end,
})

vim.api.nvim_create_autocmd('FocusGained', {
  desc = 'Reload buffers changed while Neovim was unfocused',
  group = vim.api.nvim_create_augroup('checktime-on-focus', { clear = true }),
  callback = function()
    if vim.bo.buftype == '' then
      vim.cmd 'silent! checktime'
    end
  end,
})

-- Show LSP progress as a message, since lualine doesn't. From :help LspProgress.
vim.api.nvim_create_autocmd('LspProgress', {
  group = vim.api.nvim_create_augroup('lsp-progress', { clear = true }),
  callback = function(ev)
    local value = ev.data.params.value
    if type(value) ~= 'table' then
      return
    end
    vim.api.nvim_echo({ { value.message or 'done' } }, false, {
      id = 'lsp.' .. ev.data.params.token,
      kind = 'progress',
      source = 'vim.lsp',
      title = value.title,
      status = value.kind ~= 'end' and 'running' or 'success',
      percent = value.percentage,
    })
  end,
})

-- [[ lazy.nvim ]]

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

-- [[ Plugins ]]

require('lazy').setup({
  'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically

  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    config = function()
      require('which-key').setup {
        -- By letter. The default puts buffer-local keys first.
        sort = { 'order', 'group', 'alphanum', 'mod' },
      }

      -- neorex moves floats that can't take focus to their own Rex pane, which is slow and hides
      -- the last keys. A focusable menu stays in the current pane, so size it to that pane.
      if vim.g.neorex then
        local win = require 'which-key.win'
        local defaults = win.defaults
        win.defaults = function(opts)
          local o = defaults(opts)
          o.focusable = true
          if not o.width or o.width == math.huge then -- math.huge: the whole editor
            o.width = vim.api.nvim_win_get_width(0)
          end
          if type(o.height) ~= 'number' then
            o.height = { min = 4, max = math.min(25, vim.api.nvim_win_get_height(0)) }
          end
          return o
        end
      end

      -- Menu names. The keys are in lua/custom/plugins/keymaps.lua.
      require('which-key').add {
        { '<leader>a', group = 'AI chat' },
        { '<leader>c', group = 'Code (this language)' },
        { '<leader>d', group = 'Debug' },
        { '<leader>g', group = 'Git' },
        { '<leader>h', group = 'Git hunks', mode = { 'n', 'v' } },
        { '<leader>l', group = 'LSP' },
        { '<leader>s', group = 'Search', mode = { 'n', 'v' } },
        { '<leader>t', group = 'Toggle' },
        { '<leader>w', group = 'Session' },
        { '<leader>x', group = 'Lists' },
      }
    end,
  },

  {
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
      'nvim-mini/mini.nvim', -- icons
    },
    config = function()
      local leaf_open = function(prompt_bufnr)
        require('custom.leaf').telescope_open(prompt_bufnr)
      end
      require('telescope').setup {
        defaults = {
          mappings = {
            i = { ['<C-o>'] = leaf_open },
            n = { ['<C-o>'] = leaf_open },
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }

      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')
    end,
  },

  { -- Neovim API types for lua_ls
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {},
  },
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', config = true }, -- must load before the next two
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      'saghen/blink.cmp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
          -- Neovim's own keys, but in Telescope.
          map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
          map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
          map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype definition')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          -- Only for a server that has declarations, such as clangd. This runs for every server that
          -- attaches, so without the check eslint attaching after vtsls replaced typescript.lua's gD.
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_declaration) then
            map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
          end

          -- Highlight the other uses of the word under the cursor.
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, 'Inlay hints')
          end
        end,
      })

      -- Already includes Neovim's own capabilities.
      local capabilities = require('blink.cmp').get_lsp_capabilities()

      -- Keeps yamlls off Helm templates.
      vim.filetype.add {
        pattern = {
          ['.*/templates/.*%.yaml'] = 'helm',
          ['.*/templates/.*%.tpl'] = 'helm',
          ['helmfile.*%.yaml'] = 'helm',
        },
      }

      -- vtsls settings for both TypeScript and JavaScript.
      local js_ts = {
        updateImportsOnFileMove = { enabled = 'always' },
        suggest = {
          completeFunctionCalls = true,
        },
        inlayHints = {
          enumMemberValues = { enabled = true },
          functionLikeReturnTypes = { enabled = true },
          parameterNames = { enabled = 'literals' },
          parameterTypes = { enabled = true },
          propertyDeclarationTypes = { enabled = true },
          variableTypes = { enabled = false },
        },
        preferences = {
          quoteStyle = 'single',
          importModuleSpecifier = 'non-relative',
        },
      }

      -- Only what differs from the defaults.
      local servers = {
        clangd = {
          cmd = {
            'clangd',
            '--fallback-style=Google',
            '--pch-storage=memory',
            '-j=4',
            '--function-arg-placeholders=1',
          },
          -- Warnings for files the project's compile_commands.json doesn't cover, or when there is none.
          init_options = { fallbackFlags = { '-Wall', '-Wextra' } },
        },

        gopls = {
          settings = {
            gopls = {
              analyses = {
                shadow = true,
              },
              staticcheck = true,
              usePlaceholders = true,
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
              codelenses = {
                test = true,
              },
            },
          },
        },

        pyright = {
          settings = {
            pyright = {
              disableOrganizeImports = true,
            },
            python = {
              analysis = {
                typeCheckingMode = 'basic',
                diagnosticMode = 'workspace',
                diagnosticSeverityOverrides = {
                  reportUnusedImport = 'none',
                  reportUnusedVariable = 'none',
                  reportMissingModuleSource = 'none',
                },
              },
            },
          },
        },

        -- No rust_analyzer here: rustaceanvim runs it (rust.lua).

        vtsls = {
          settings = {
            vtsls = {
              autoUseWorkspaceTsdk = true,
              enableMoveToFileCodeAction = true,
              experimental = {
                completion = {
                  enableServerSideFuzzyMatch = true,
                },
                maxInlayHintLength = 30,
              },
            },
            typescript = js_ts,
            javascript = js_ts,
          },
        },

        yamlls = {
          settings = {
            yaml = {
              schemas = {
                kubernetes = {
                  '**/k8s/**/*.yaml',
                  '**/kubernetes/**/*.yaml',
                  '**/manifests/**/*.yaml',
                },
              },
              format = {
                enable = false, -- only prettier formats YAML, where the repo has a config for it
              },
            },
          },
        },

        templ = {},
        taplo = {},
        terraformls = {},
        tflint = {},
        terragrunt_ls = {},
        html = {
          filetypes = { 'html', 'templ' },
        },
        htmx = {
          filetypes = { 'html', 'templ' },
        },
        -- These two include templ by default.
        tailwindcss = {},
        emmet_ls = {},

        lua_ls = {
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
            },
          },
        },
      }

      local ensure_installed = vim.tbl_keys(servers)
      vim.list_extend(ensure_installed, {
        'stylua',
        -- Linters
        'eslint_d',
        'golangci-lint',
        'ruff',
        'jsonlint',
        -- Formatters
        'goimports',
        'black',
        'isort',
        'prettier',
        -- Debuggers
        'delve',
        'debugpy',
        'codelldb',
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- mason-lspconfig enables every installed server with these settings.
      vim.lsp.config('*', { capabilities = capabilities })
      for name, server in pairs(servers) do
        vim.lsp.config(name, server)
      end

      require('mason-lspconfig').setup {
        automatic_enable = { exclude = { 'rust_analyzer' } },
      }
    end,
  },

  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    opts = {
      notify_on_error = false,
      -- The repo decides what runs: lua/custom/format.lua.
      format_on_save = function(bufnr)
        return require('custom.format').opts(bufnr)
      end,
      -- Only in repos that have a config for them.
      formatters = {
        biome = { require_cwd = true },
        prettier = { require_cwd = true },
        stylua = { require_cwd = true },
      },
      formatters_by_ft = {
        lua = { 'stylua' },
        python = function(bufnr)
          return require('custom.format').python(bufnr)
        end,
        javascript = { 'biome', 'prettier', stop_after_first = true },
        typescript = { 'biome', 'prettier', stop_after_first = true },
        javascriptreact = { 'biome', 'prettier', stop_after_first = true },
        typescriptreact = { 'biome', 'prettier', stop_after_first = true },
        svelte = { 'prettier' },
        css = { 'biome', 'prettier', stop_after_first = true },
        html = { 'prettier' },
        json = { 'biome', 'prettier', stop_after_first = true },
        yaml = { 'prettier' },
        markdown = { 'prettier' },
        templ = { 'templ' },
        graphql = { 'prettier' },
        go = function(bufnr)
          return require('custom.format').go(bufnr)
        end,
        terraform = { 'terraform_fmt' },
        ['terraform-vars'] = { 'terraform_fmt' },
      },
    },
  },

  {
    'saghen/blink.cmp',
    version = '1.*', -- releases come with a prebuilt fuzzy matcher
    event = 'InsertEnter',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        build = (function()
          -- For regex support in snippets.
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          'rafamadriz/friendly-snippets',
          config = function()
            require('luasnip.loaders.from_vscode').lazy_load()
          end,
        },
      },
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
      keymap = {
        -- <CR> accepts, <C-Space> opens the menu, <C-e> closes it, <C-b>/<C-f> scroll the docs.
        preset = 'enter',
        ['<Tab>'] = { 'select_next', 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'fallback' },
        ['<C-l>'] = { 'snippet_forward', 'fallback' },
        ['<C-h>'] = { 'snippet_backward', 'fallback' },
      },
      completion = {
        -- Nothing is inserted until you accept.
        list = { selection = { preselect = true, auto_insert = false } },
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
      },
      snippets = { preset = 'luasnip' },
      sources = {
        default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
        -- dadbod: table and column names from the database.
        per_filetype = {
          sql = { 'dadbod', 'snippets', 'buffer' },
          mysql = { 'dadbod', 'snippets', 'buffer' },
          plsql = { 'dadbod', 'snippets', 'buffer' },
        },
        providers = {
          lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
          dadbod = { name = 'Dadbod', module = 'vim_dadbod_completion.blink' },
        },
      },
      cmdline = { enabled = false }, -- Neovim's own completion there
      signature = { enabled = true }, -- the function's parameters while you type them
    },
  },

  { -- Colorscheme that follows Rex's theme: it only uses the terminal's 16 colors, so plain nvim
    -- needs 'notermguicolors'. Without neorex installed, nvim keeps its default.
    dir = vim.g.neorex_runtime or vim.fn.expand '~/.local/share/neorex/share/neorex/runtime',
    name = 'neorex-theme',
    cond = vim.fn.isdirectory(vim.g.neorex_runtime or vim.fn.expand '~/.local/share/neorex/share/neorex/runtime') == 1,
    lazy = false,
    priority = 1000, -- before the other plugins
    config = function()
      if not vim.g.neorex then
        vim.o.termguicolors = false
      end
      vim.cmd.colorscheme 'neorex'
    end,
  },

  {
    'nvim-mini/mini.nvim',
    config = function()
      -- File icons in the colorscheme's colors. The mock is for plugins that ask for
      -- nvim-web-devicons; they list mini.nvim as a dependency so this runs first.
      require('mini.icons').setup()
      MiniIcons.mock_nvim_web_devicons()

      -- Text objects: va) yinq ci'
      require('mini.ai').setup { n_lines = 500 }

      -- vim-surround's keys: ysiw) yss) ds' cs)' and S) (:help MiniSurround-vim-surround-config)
      require('mini.surround').setup {
        mappings = {
          add = 'ys',
          delete = 'ds',
          replace = 'cs',
          find = '',
          find_left = '',
          highlight = '',
          suffix_last = '',
          suffix_next = '',
        },
        search_method = 'cover_or_next',
      }
      vim.keymap.del('x', 'ys')
      vim.keymap.set('x', 'S', [[:<C-u>lua MiniSurround.add('visual')<CR>]], { silent = true, desc = 'Add surrounding to selection' })
      vim.keymap.set('n', 'yss', 'ys_', { remap = true, desc = 'Add surrounding to line' })
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    opts = {
      ensure_installed = {
        'bash',
        'c',
        'diff',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'go',
        'gomod',
        'gowork',
        'helm',
        'json',
        'yaml',
        'javascript',
        'rego',
        'terraform',
        'hcl',
        'toml',
        'make',
        'typescript',
        'svelte',
        'regex',
        'rust',
        'ron',
        'python',
        'tsx',
        'css',
        'gosum',
        'sql',
        'gotmpl',
        'comment',
        'latex',
      },
    },
    config = function(_, opts)
      local ts = require 'nvim-treesitter'
      ts.setup { install_dir = vim.fn.stdpath('data') .. '/site' }
      ts.install(opts.ensure_installed)

      local function attach(buf, lang)
        if not vim.api.nvim_buf_is_valid(buf) or not vim.treesitter.language.add(lang) then
          return
        end
        vim.treesitter.start(buf, lang)
        -- Without an indents query, treesitter would start every new line at column 0.
        if vim.treesitter.query.get(lang, 'indents') then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      local available = ts.get_available()
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang then
            return
          end
          if vim.tbl_contains(available, lang) and not vim.tbl_contains(ts.get_installed 'parsers', lang) then
            ts.install(lang):await(function()
              attach(args.buf, lang)
            end)
          else
            attach(args.buf, lang)
          end
        end,
      })
    end,
  },

  { import = 'custom.plugins' },
}, {
  -- lazy.nvim resets 'runtimepath'; this keeps neorex's folder in it.
  performance = { rtp = { paths = { vim.g.neorex_runtime } } },
  rocks = { enabled = false }, -- no plugin here needs luarocks
})
