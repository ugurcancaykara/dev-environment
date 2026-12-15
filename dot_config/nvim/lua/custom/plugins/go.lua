return {
  {
    'ray-x/go.nvim',
    dependencies = {
      'ray-x/guihua.lua',
      'neovim/nvim-lspconfig',
      'nvim-treesitter/nvim-treesitter',
    },
    ft = { 'go', 'gomod', 'gowork', 'gotmpl' },
    -- No build step: its update_all_sync() put a second copy of each Go tool in ~/go/bin, ahead of
    -- Homebrew's on PATH. The tools come from the Brewfile; go.nvim installs one only when it isn't on PATH.
    config = function()
      require('go').setup {
        -- gopls is set up in init.lua.
        lsp_keymaps = false,
        lsp_codelens = false,
        lsp_document_formatting = false,

        -- The debug windows and keys are in dap.lua.
        dap_debug_gui = false,
        dap_debug_vt = false,
        dap_debug_keymap = false,

        icons = { breakpoint = '●', currentpos = '→' },
      }
    end,
    -- Menu names, only in Go files.
    init = function()
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('go-menus', { clear = true }),
        pattern = 'go',
        callback = function(event)
          require('which-key').add {
            buffer = event.buf,
            { '<leader>ca', group = 'Generate tests' },
            { '<leader>cc', group = 'Coverage' },
            { '<leader>cf', group = 'Fill' },
            { '<leader>ci', group = 'If err / implement' },
            { '<leader>cm', group = 'Modules' },
            { '<leader>ct', group = 'Test / tags' },
          }
        end,
      })
    end,
    keys = {
      { '<leader>cta', '<cmd>GoAddTag<cr>', ft = 'go', desc = 'Tags: add' },
      { '<leader>ctr', '<cmd>GoRmTag<cr>', ft = 'go', desc = 'Tags: remove' },

      { '<leader>cfs', '<cmd>GoFillStruct<cr>', ft = 'go', desc = 'Fill struct' },
      {
        '<leader>cfw',
        -- Not :GoFillSwitch, which doesn't work in projects with a go.mod.
        function()
          -- gopls's own kind, which isn't in Neovim's list of LSP kinds.
          ---@diagnostic disable-next-line: assign-type-mismatch
          vim.lsp.buf.code_action { context = { only = { 'refactor.rewrite.fillSwitch' } }, apply = true }
        end,
        ft = 'go',
        desc = 'Fill switch',
      },
      { '<leader>cie', '<cmd>GoIfErr<cr>', ft = 'go', desc = 'Add if err' },
      { '<leader>cim', '<cmd>GoImpl<cr>', ft = 'go', desc = 'Implement interface' },

      { '<leader>ctf', '<cmd>GoTestFunc<cr>', ft = 'go', desc = 'Test: this function' },
      { '<leader>ctt', '<cmd>GoTestFile<cr>', ft = 'go', desc = 'Test: this file' },
      { '<leader>ctp', '<cmd>GoTestPkg<cr>', ft = 'go', desc = 'Test: this package' },
      { '<leader>cat', '<cmd>GoAddTest<cr>', ft = 'go', desc = 'Generate test: this function' },
      { '<leader>caa', '<cmd>GoAddAllTest<cr>', ft = 'go', desc = 'Generate tests: all functions' },

      { '<leader>cmt', '<cmd>GoModTidy<cr>', ft = 'go', desc = 'go mod tidy' },

      { '<leader>ccv', '<cmd>GoCoverage<cr>', ft = 'go', desc = 'Coverage (writes cover.cov)' },
    },
  },

  -- go.nvim's floating windows
  {
    'ray-x/guihua.lua',
    build = 'cd lua/fzy && make',
    lazy = true,
  },
}
