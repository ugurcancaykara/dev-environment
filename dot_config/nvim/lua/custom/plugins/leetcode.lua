return {
  "kawre/leetcode.nvim",
  build = ":TSUpdate html",
  cmd = "Leet",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-telescope/telescope.nvim",
    "nvim-mini/mini.nvim", -- icons
  },
  opts = {
    arg = "leetcode.nvim",
    lang = "golang", -- :Leet lang changes it for one question
    picker = { provider = "telescope" },
    injector = {
      ["golang"] = {
        before = true, -- adds package and imports, so gopls doesn't complain
      },
    },
  },
}
