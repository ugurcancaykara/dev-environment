return {
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      {
        'rcarriga/nvim-dap-ui',
        dependencies = { 'nvim-neotest/nvim-nio' },
        opts = {
          icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
        },
      },
      { 'theHamsta/nvim-dap-virtual-text', opts = {} },
      { 'leoluz/nvim-dap-go', opts = {} },
      {
        'mfussenegger/nvim-dap-python',
        lazy = true, -- otherwise it loads nvim-dap and the rest at startup
        config = function()
          -- Mason's debugpy. The system python3 doesn't have it.
          require('dap-python').setup 'debugpy-adapter'
        end,
      },
    },
    keys = {
      { '<leader>db', function() require('dap').toggle_breakpoint() end, desc = 'Breakpoint' },
      { '<leader>dB', function() require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, desc = 'Breakpoint with condition' },
      { '<leader>dc', function() require('dap').continue() end, desc = 'Start / continue' },
      { '<leader>di', function() require('dap').step_into() end, desc = 'Step into' },
      { '<leader>do', function() require('dap').step_over() end, desc = 'Step over' },
      { '<leader>dO', function() require('dap').step_out() end, desc = 'Step out' },
      { '<leader>dr', function() require('dap').repl.toggle() end, desc = 'REPL' },
      { '<leader>dl', function() require('dap').run_last() end, desc = 'Run last again' },
      { '<leader>du', function() require('dapui').toggle() end, desc = 'Debug windows' },
      { '<leader>dt', function() require('dap').terminate() end, desc = 'Stop' },
      { '<leader>dT', function() require('dap-go').debug_test() end, ft = 'go', desc = 'Debug test at cursor' },
    },
    config = function()
      local dap = require 'dap'
      local dapui = require 'dapui'

      dap.listeners.after.event_initialized['dapui_config'] = dapui.open
      dap.listeners.before.event_terminated['dapui_config'] = dapui.close
      dap.listeners.before.event_exited['dapui_config'] = dapui.close

      -- The text can't be empty: nvim-dap finds its breakpoints by their signs.
      vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DiagnosticError' })
      vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = 'DiagnosticWarn' })
      vim.fn.sign_define('DapLogPoint', { text = '◇', texthl = 'DiagnosticInfo' })
      vim.fn.sign_define('DapStopped', { text = '→', texthl = 'DiagnosticOk', linehl = 'DapStoppedLine' })

      local codelldb_path = vim.fn.exepath 'codelldb'
      if codelldb_path ~= '' then
        dap.adapters.codelldb = {
          type = 'server',
          port = '${port}',
          executable = {
            command = codelldb_path,
            args = { '--port', '${port}' },
          },
        }
        dap.configurations.c = {
          {
            name = 'Launch',
            type = 'codelldb',
            request = 'launch',
            program = function()
              return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
            end,
            cwd = '${workspaceFolder}',
            stopOnEntry = false,
          },
        }
        dap.configurations.cpp = dap.configurations.c
      end
    end,
  },
}
