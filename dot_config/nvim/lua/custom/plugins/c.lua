-- clangd takes the compiler flags from the project's compile_commands.json or compile_flags.txt.
-- Without one, it uses -Wall -Wextra (init.lua).

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('clangd-keymaps', { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client.name == 'clangd' then
      vim.keymap.set('n', '<leader>ch', '<cmd>LspClangdSwitchSourceHeader<cr>', { buffer = event.buf, desc = 'Header / source (.h, .c)' })
    end
  end,
})

return {}
