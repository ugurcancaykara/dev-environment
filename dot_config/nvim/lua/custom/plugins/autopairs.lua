return {
  'windwp/nvim-autopairs',
  event = { 'InsertEnter' },
  opts = {
    check_ts = true,
    ts_config = { -- no pairs inside these treesitter nodes
      lua = { 'string' },
      javascript = { 'template_string' },
      java = false,
    },
  },
}
