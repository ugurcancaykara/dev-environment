# Working with Claude

There are four ways in, one for each kind of work. All of them run on your Claude subscription, so you don't need an API key.

| Work | Way |
|---|---|
| A change across several files, or a question | [Chat](#chat): `<leader>aa` |
| A small change in the open file | [Inline edit](#inline-edit): `<leader>ai` |
| Checking what Claude wrote | [Code review](#code-review): `:CodeCompanionCodeReview` |
| A Vim command you can't remember | [Vim command](#vim-command): `<leader>a:` |

## Keys

| Key | What it does |
|---|---|
| `<leader>aa` | New chat, whole project |
| `<leader>aS` | New chat, only this file's repo |
| `<leader>ac` | Show / hide the chat |
| `<leader>ai` | Have Claude edit this file. With a selection, only those lines |
| `<leader>ad` | Add the selection to the chat (visual mode) |
| `<leader>ap` | All commands and open chats |
| `<leader>a:` | Write a Vim command from a description. With a selection, for those lines |

## Chat

If `server.go` has an error and you don't know why, press `<leader>aa`, type `#{diagnostics} fix this`, and send it with `<C-s>`.

Claude changes files and runs commands without asking. Check what it changed with [code review](#code-review).

A chat stays in the folder it was opened in. If that's the wrong folder, close it and open a new one.

| Key | What it does |
|---|---|
| `<C-s>` | Send (`<CR>` also works in normal mode) |
| `q` | Stop the answer |
| `<C-c>` | Close the chat |
| `gm` | Queue a message while Claude is working |
| `ga` | Change the model |
| `gy` | Copy the last code block |
| `gR` | Open the file under the cursor |
| `K` | Details of what Claude did |
| `]]` / `[[` | Next / previous message |
| `}` / `{` | Next / previous chat |
| `?` | All keys |

While typing (insert mode), these characters open a menu:

| Character | What it adds | Example |
|---|---|---|
| `#` | Something on screen | `#{buffer}`, `#{diagnostics}`, `#{quickfix}`, `#{terminal}` |
| `/` | A file, symbol or setting | `/file`, `/symbols`, `/resume` |
| `\` | Claude Code's own commands and skills | `\compact` |

- `#{buffer}` and `/file` send only the file's path; Claude reads it from disk. Save first.
- `/resume` goes back to an earlier chat in this folder. Use it in a new chat, before the first message.
- `/acp_session_options` changes the permission mode, the model and the thinking level.
- The `\` menu fills a few seconds after the chat opens.

## Inline edit

Select a function with `V`, press `<leader>ai`, type `add error handling`, press Enter. The changes show in color in the file; if you like them, `g2`.

| Key | What it does |
|---|---|
| `g2` / `g3` | Accept / reject all |
| `ga` / `gr` | Accept / reject only this change |
| `}` / `{` | Next / previous change |
| `u` | Undo the last decision |
| `q` | Stop Claude while it works |

Here Claude can change only this file and can't run commands. If you ask a question, the answer opens in a small window; `q` closes it. To continue the same conversation, press `<Up>` after `<leader>ai`.

## Code review

Shows everything Claude changed since the last review, in a separate tab. Needs a git repo.

When Claude has finished, open `:CodeCompanionCodeReview`, press `ga` on what's good and `gc` to comment on what needs fixing. Then type `#{code_review} fix these` in the chat and send it.

| Key | What it does |
|---|---|
| `ga` / `gr` | Accept / revert |
| `gc` | Comment on the line |
| `]h` / `[h` | Next / previous change |
| `i` | Open the file itself at this line |
| `u` | Undo the last decision |
| `gs` | Write the comments to a file and copy its path, to paste into `claude` in a terminal |

- `:CodeCompanionCodeReview Branch` shows every change on the branch.
- `:CodeCompanionCodeReview Comment` adds a comment on the cursor's line in any file.

## Vim command

Press `<leader>a:`, type `delete empty lines` and press Enter. A few seconds later `:g/^$/d` waits on the command line. Check it, then press Enter to run it or `<Esc>` to drop it. `:ClaudeCmd delete empty lines` does the same.

Claude knows only the file type, not the file's text. It uses the fast model, Haiku.

## What Claude reads

The same as `claude` in a terminal, in the folder where the chat opened:

- `CLAUDE.md` and `CLAUDE.local.md`, there and in the folders above
- `.claude/`: `CLAUDE.md`, `rules/`, `settings.json`, skills, agents, commands
- `~/.claude/`: your own `CLAUDE.md`, settings and skills
- `.mcp.json` and the servers you added with `claude mcp add`

Claude reads `AGENTS.md` only when there's no `CLAUDE.md` in the folder or above it. When there is one, the config sends the chat folder's `AGENTS.md` with your first message, so Claude gets both.

Changes to these files apply from the next chat. Every MCP server starts with each new chat and with `<leader>ai`, so keep the list short.

## Troubleshooting

| Problem | Fix |
|---|---|
| An MCP server needs a login, like `linear` | Log in once in a terminal: `claude`, then `/mcp` |
| You switched accounts with `cswap` | Open a new chat. For `<leader>ai`, restart nvim |
| Any other error | `:checkhealth codecompanion` (open a chat first) and `~/.local/state/nvim/codecompanion.log` |

Settings: [`lua/custom/plugins/codecompanion.lua`](../lua/custom/plugins/codecompanion.lua). Official docs: <https://codecompanion.olimorris.dev>
