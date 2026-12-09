-- Ruff and tflint aren't here: they run as language servers, and listing them here too showed
-- every warning twice.
return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local lint = require 'lint'

    lint.linters_by_ft = {
      terraform = { 'terraform_validate' },
      go = { 'golangcilint' },
      javascript = { 'eslint_d' },
      javascriptreact = { 'eslint_d' },
      typescript = { 'eslint_d' },
      typescriptreact = { 'eslint_d' },
      markdown = { 'markdownlint-cli2' },
      json = { 'jsonlint' },
    }

    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave', 'TextChanged' }, {
      group = vim.api.nvim_create_augroup('lint', { clear = true }),
      callback = function()
        local go_root = vim.bo.filetype == 'go' and vim.fs.root(0, { 'go.mod' })
        lint.try_lint(nil, go_root and { cwd = go_root } or nil)
      end,
    })
  end,
}
