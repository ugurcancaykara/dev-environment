# Plugins

What each plugin does in this config. The specs are in `init.lua` and `lua/custom/plugins/`, and every key is in [practice.md](practice.md).

## Finding things

| Plugin | What it does here |
|---|---|
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | The search window for files, text, buffers and LSP results (`<leader>s`, `gd`, `grr`) |
| [telescope-fzf-native.nvim](https://github.com/nvim-telescope/telescope-fzf-native.nvim) | Faster sorting for Telescope, built with `make` |
| [telescope-ui-select.nvim](https://github.com/nvim-telescope/telescope-ui-select.nvim) | Shows choice menus, such as code actions, in Telescope |
| [telescope-terraform-doc.nvim](https://github.com/ANGkeith/telescope-terraform-doc.nvim) | `:Telescope terraform_doc` searches the Terraform provider docs |
| [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) | The file tree on `<leader>e` |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Lists the next keys when you press `<leader>` and wait |

## Code and languages

| Plugin | What it does here |
|---|---|
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | The default settings for each language server |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | Installs the language servers, linters, formatters and debuggers (`<leader>lI`) |
| [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim) | Starts every server Mason installed, except rust-analyzer |
| [mason-tool-installer.nvim](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim) | Installs the tool list in `init.lua` on the first start |
| [lazydev.nvim](https://github.com/folke/lazydev.nvim) | Gives lua_ls the Neovim API, so config files get completion |
| [nvim-vtsls](https://github.com/yioneko/nvim-vtsls) | TypeScript commands: go to the source file, organize and fix imports |
| [rustaceanvim](https://github.com/mrcjkb/rustaceanvim) | Runs rust-analyzer and adds the Rust commands (run, debug, expand macro) |
| [go.nvim](https://github.com/ray-x/go.nvim) | Go commands: struct tags, fill struct, `if err`, tests and coverage |
| [guihua.lua](https://github.com/ray-x/guihua.lua) | The floating windows go.nvim opens |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Installs the parsers for highlighting and indenting |
| [nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects) | Functions, classes and parameters as text objects (`af`, `ia`), jumps (`]m`) and parameter swaps |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Formats on save with the formatter the repo is set up for (`lua/custom/format.lua`) |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | Linters with no language server here: eslint_d, golangci-lint, markdownlint, jsonlint and terraform validate |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | Diagnostics, quickfix and TODOs in a list (`<leader>x`, `<leader>ld`) |
| [todo-comments.nvim](https://github.com/folke/todo-comments.nvim) | Colors TODO and FIXME comments; `]t` and `[t` jump between them |

## Writing code

| Plugin | What it does here |
|---|---|
| [blink.cmp](https://github.com/saghen/blink.cmp) | The completion menu |
| [LuaSnip](https://github.com/L3MON4D3/LuaSnip) | Expands the snippets in the completion menu |
| [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | The snippets themselves, for most languages |
| [nvim-autopairs](https://github.com/windwp/nvim-autopairs) | Types the closing bracket or quote for you |
| [neotab.nvim](https://github.com/kawre/neotab.nvim) | `<Tab>` jumps over a closing bracket or quote |
| [mini.nvim](https://github.com/nvim-mini/mini.nvim) | File icons, more text objects (`va)`, `ciq`) and surround keys (`ys`, `ds`, `cs`) |
| [substitute.nvim](https://github.com/gbprod/substitute.nvim) | `s` replaces text with what you last copied |
| [vim-sleuth](https://github.com/tpope/vim-sleuth) | Picks up tab width and indent style from the file |
| [codecompanion.nvim](https://github.com/olimorris/codecompanion.nvim) | Chat with Claude Code and let it edit files (`<leader>a`, see [codecompanion.md](codecompanion.md)) |

## Git and debugging

| Plugin | What it does here |
|---|---|
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Marks changed lines and stages or resets hunks (`<leader>h`, `]c`) |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap) | The debugger: breakpoints, stepping, REPL (`<leader>d`) |
| [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) | The debug windows, which open when a session starts |
| [nvim-dap-virtual-text](https://github.com/theHamsta/nvim-dap-virtual-text) | Shows variable values next to the code while debugging |
| [nvim-dap-go](https://github.com/leoluz/nvim-dap-go) | Debugs Go with delve, including the test under the cursor (`<leader>dT`) |
| [nvim-dap-python](https://github.com/mfussenegger/nvim-dap-python) | Debugs Python with Mason's debugpy |

## Screen and windows

| Plugin | What it does here |
|---|---|
| neorex-theme | The colorscheme, which follows Rex's theme; it comes with neorex, not from GitHub |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | The status line |
| [bufferline.nvim](https://github.com/akinsho/bufferline.nvim) | Open files as tabs at the top (`<S-h>`, `<S-l>`) |
| [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) | Draws a line at each indent level |
| [tiny-cmdline.nvim](https://github.com/rachartier/tiny-cmdline.nvim) | Shows the `:` command line as a box in the middle of the screen, except in neorex |
| [neoscroll.nvim](https://github.com/karb94/neoscroll.nvim) | Smooth scrolling; `<C-d>` and `<C-u>` keep the cursor in the middle |
| [vim-maximizer](https://github.com/szw/vim-maximizer) | `<leader>tm` makes a split full screen and back |
| [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim) | A terminal per repo on `<leader>m` |
| [auto-session](https://github.com/rmagatti/auto-session) | Saves and restores the open files of a folder (`<leader>wa`, `<leader>wr`) |

## Other tools

| Plugin | What it does here |
|---|---|
| [vim-dadbod](https://github.com/tpope/vim-dadbod) | Runs queries against a database |
| [vim-dadbod-ui](https://github.com/kristijanhusak/vim-dadbod-ui) | The database browser, opened with `:DBUI` |
| [vim-dadbod-completion](https://github.com/kristijanhusak/vim-dadbod-completion) | Completes table and column names in SQL files |
| [leetcode.nvim](https://github.com/kawre/leetcode.nvim) | Solves LeetCode problems in Neovim with `:Leet`, in Go by default |
| [dooing](https://github.com/atiladefreitas/dooing) | One todo list for all projects (`<leader>td`) |
| [hardtime.nvim](https://github.com/m4xshen/hardtime.nvim) | Hints when you repeat `hjkl` instead of a better motion (`<leader>tH` turns it on or off) |

## Libraries

Other plugins need these; they do nothing on their own.

| Plugin | Needed by |
|---|---|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | Every plugin: it installs, updates and loads them (`:Lazy`) |
| [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | Telescope, todo-comments, CodeCompanion, leetcode.nvim |
| [nui.nvim](https://github.com/MunifTanjim/nui.nvim) | hardtime.nvim, leetcode.nvim |
| [nvim-nio](https://github.com/nvim-neotest/nvim-nio) | nvim-dap-ui |
