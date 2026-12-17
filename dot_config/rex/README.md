# Rex

Config for [Rex](https://www.superlogical.com/rex), Superlogical's terminal ([docs](https://www.superlogical.com/rex/docs)). Rex's default key bindings are unchanged.

## Files

- `setup.lua`: my config. It loads the amber plugins and the local modules below.
- `init.lua`: the file Rex loads. It requires `setup.lua` and holds the block that leaf writes, so chezmoi only creates it when it's missing (`create_init.lua`).
- `amber-lock.json`: the plugin commits amber installs.
- `update.sh`: shows what's out of date; `--apply` updates leaf, neorex, peek, amber and the plugins.
- `patches/neorex/`: my neorex fix, applied at every build.

## Plugins

- [amber](https://github.com/rawnly/amber/tree/v0.2.2) v0.2.2: plugin manager. It installs the two plugins below at the commits in `amber-lock.json`.
- [rex-projects](https://github.com/almonk/rex-projects/tree/0838ed4579afa30048c5efdde2171f6a43d637de): `alt+cmd+n` opens a session in a project or one of its git worktrees.
- [rex-hints](https://github.com/jmayaalv/rex-hints/tree/9bf180b96f8787c478e8b13f6b65107d92c2ab52): `shift+cmd+j` puts letter hints on URLs, paths and hashes to copy, open or edit them; `ctrl+cmd+j` jumps the cursor to a word.

## Tools

- [neorex](https://github.com/alexrlocke/neorex/tree/v0.3.1) v0.3.1: runs nvim with its splits as Rex panes. Built from source with `patches/neorex/0001-…`, which keeps the pane open when nvim-tree replaces its window.
- [leaf](https://github.com/DeepanshuMishraa/leaf/tree/v0.21.1) v0.21.1: diff and plan review for agents, a Markdown and PDF reader, and a browser pane. `leaf rex install` adds its palette actions.
- [peek](https://github.com/terryops/peek/tree/v1.4.3) v1.4.3: floating preview cards for the files agents make. It stays on 1.4.3 because releases from 1.4.4 on aren't notarized ([#1](https://github.com/terryops/peek/issues/1)).

## Local modules

| Key | What it does | File |
|---|---|---|
| `ctrl+cmd+g` | lazygit in a floating pane, in the focused pane's folder | `lazygit.lua` |
| `ctrl+cmd+p` | Search the panes in every session and on the machines in `rex hosts`, with a live preview | `find_pane.lua`, `bin/find-pane*` |
| `ctrl+cmd+y` | Copy the focused pane's folder | `copy_folder.lua` |
| `C` in lazygit's files panel | Commits the staged changes with a Conventional Commit message (`feat:`, `fix:` ...) the AI writes | `bin/ai-commit`, `~/.config/lazygit/config.yml` |
| `C` in lazygit's branches panel | Opens a pull request for the selected branch. Pick the base branch (the closest one is first, then the default branch) and read the AI's title and description: `y` opens it, `d` opens a draft, `e` edits first. Version bumps get the upstream changes between the two versions. If the pull request is already open, you see the lines the AI would change: `y` pushes and updates them, `k` pushes and keeps the text. Commits made on the base or default branch aren't pushed there: they move to a new branch named after the title (`b` renames it), and the base branch goes back to the remote's copy. | `bin/ai-pr`, `~/.config/lazygit/config.yml` |

Both `C` keys ask the AI through `bin/ai-ask`, which gives it no tools. It runs Claude Code, or Copilot CLI where Claude Code isn't installed. `AI_CLI=claude` or `AI_CLI=copilot` in `~/.zshenv` picks one, and `AI_MODEL` the model.

`floating.lua` and `pane.lua` are helpers the modules share. The lazygit popup is my own take on [craftzdog's](https://github.com/craftzdog/dotfiles/tree/86edf45783045c56cdc74bf0a83f2fffcb7be828/dot_config/rex).

## Outside this folder

- [Session restore](https://www.superlogical.com/rex/docs/features/session-restore): `rex skill setup` adds the hook that reopens Claude Code conversations after Rex restarts.
- `rex terminfo setup` installs the `xterm-rex` terminfo and includes `ssh_config` from `~/.ssh/config`.
- The superlogical MCP server gives agents the Rex docs, changelog and Discord feedback.

## New machine

The dev-environment repo installs this folder, the Homebrew packages, neorex and peek. Then:

```sh
rex terminfo setup && rex skill setup
rex do client.setting.terminal.keyboard.option value=left_sends_alt   # left Option sends Alt; the right one types special characters
claude mcp add -s user --transport http superlogical https://www.superlogical.com/rex/community-mcp
leaf agent setup --yes && leaf rex install
leaf browser setup   # installs terminal-browser, which leaf's browser opens
amber install && amber build   # amber-lock.json marks the plugins built, so install alone skips the build
rex config check && rex config reload
```

After changing the config, run `rex config check && rex config reload`, then copy it to the repo with `chezmoi re-add ~/.config/rex`. Don't `add` the whole folder: that takes `init.lua` and leaf's block with it.
