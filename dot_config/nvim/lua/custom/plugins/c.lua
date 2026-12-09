-- clangd takes the compiler flags from the project's compile_commands.json or compile_flags.txt.
-- Without one, it uses -Wall -Wextra (init.lua).

-- Treat .h files as C. Neovim's default is C++, which has no parser installed here.
vim.g.c_syntax_for_h = 1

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
