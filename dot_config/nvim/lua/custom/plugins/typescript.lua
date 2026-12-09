vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('vtsls-keymaps', { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client.name == 'vtsls' then
      local map = function(keys, func, desc)
        vim.keymap.set('n', keys, func, { buffer = event.buf, desc = desc })
      end

      -- The .ts file, not the .d.ts.
      map('gD', function()
        require('vtsls').commands.goto_source_definition(0)
      end, 'Go to source definition')

      map('<leader>co', function()
        require('vtsls').commands.organize_imports(0)
      end, 'Organize imports')

      map('<leader>cM', function()
        require('vtsls').commands.add_missing_imports(0)
      end, 'Add missing imports')

      map('<leader>cu', function()
        require('vtsls').commands.remove_unused_imports(0)
      end, 'Remove unused imports')

      map('<leader>cR', function()
        require('vtsls').commands.file_references(0)
      end, 'Files that import this one')

      map('<leader>cV', function()
        require('vtsls').commands.select_ts_version(0)
      end, 'Select TypeScript version')
    end
  end,
})

return {
  {
    'yioneko/nvim-vtsls',
    lazy = true,
  },
}
