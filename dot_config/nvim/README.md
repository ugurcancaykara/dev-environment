# Neovim config

My Neovim setup for Go, Rust, TypeScript, Python, C and Terraform. Built on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim).

## Install

Needs Neovim 0.12+, `git`, `make`, `rg`, the `tree-sitter` CLI, Go and Node. The icons need Nerd Font symbols: Rex has them built in, so its default font works. In other terminals, use a Nerd Font.

Put the folder at `~/.config/nvim` and open `nvim`. Plugins, LSPs and formatters install on the first start.

`<leader>` is the space bar. Press it and wait, and a menu shows the keys that follow.

## Files

| Where | What's in it |
|---|---|
| `init.lua` | General settings, LSP, formatting, completion |
| `lua/custom/plugins/` | The other plugins, one file each; general keys are in `keymaps.lua` |
| `lua/custom/` | Helper code that isn't a plugin |

## Docs

- [doc/practice.md](doc/practice.md): every key binding, with examples
- [doc/plugins.md](doc/plugins.md): what each plugin does here
- [doc/codecompanion.md](doc/codecompanion.md): chatting with Claude, editing files, code review and Vim commands (`<leader>a`)
