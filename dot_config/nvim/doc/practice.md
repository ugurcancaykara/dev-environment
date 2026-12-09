# Neovim key bindings

`<leader>` is the space bar. Press it and wait, and a menu shows what you can press next. `<leader>sk` searches every key binding.

**Before you practice, type `:set timeoutlen=1000`.** This config waits only 0.3 seconds between keys. If you type slower, `ysiw"`, `ss` and `daf` get cut short and do something else: `ysiw"` drops into insert mode, and `daf` deletes the call inside the function instead of the function. The setting goes back to normal when you close nvim.

Claude's keys (`<leader>a`) are in [codecompanion.md](codecompanion.md).

## Map

| Menu | Topic | Letter from |
|---|---|---|
| [`<leader>b`](#leaderb-open-files) | Open files | buffer |
| [`<leader>c`](#leaderc-tools-for-this-language) | Tools for the open file's language | code |
| [`<leader>d`](#leaderd-debug) | Debugging, any language | debug |
| [`<leader>g`](#leaderg-and-leaderh-git) | Git: the repo | git |
| [`<leader>h`](#leaderg-and-leaderh-git) | Git: changes in this file | hunk |
| [`<leader>l`](#leaderl-lsp) | Errors, rename, format, symbols | LSP |
| [`<leader>s`](#leaders-search) | Search | search |
| [`<leader>t`](#leadert-toggle) | Toggle things on and off | toggle |
| [`<leader>w`](#leaderw-session) | Save and restore the session | workspace |
| [`<leader>x`](#leaderx-lists) | Lists that stay open at the bottom | |

Without `<leader>`: [movement](#movement), [jumping in code](#jumping-in-code), [editing text](#editing-text), [visual mode](#visual-mode), [while typing](#while-typing-insert-mode), [windows](#windows-tabs-scrolling), [file tree](#file-tree-leadere).

## `<leader>` + one key

| Key | What it does |
|---|---|
| `<leader><leader>` | Pick an open file |
| `<leader>/` | Search this file |
| `<leader>e` | Open / close the file tree |
| `<leader>m` | Open / close a terminal in the file's repo |
| `<leader>o` | Open the file in leaf, in a side pane |
| `<leader>O` | Show the file in Peek (images, PDF, md, html) |

In the file tree, `<leader>o` and `<leader>O` open the file under the cursor.

## `<leader>b`: open files

| Key | What it does |
|---|---|
| `<leader>bd` | Close this file and its split |
| `<leader>bD` | Close all; unsaved ones stay |
| `H` / `L` | Previous / next tab |

## `<leader>c`: tools for this language

The menu shows only the tools for the open file's language.

### Every language

| Key | What it does | Before (cursor on `src`) | After |
|---|---|---|---|
| `<leader>cs` | Swap the parameter with the next one | `f(src, dst)` | `f(dst, src)` |
| `<leader>cS` | Swap the parameter with the previous one | `f(dst, src)` | `f(src, dst)` |

### C

| Key | What it does |
|---|---|
| `<leader>ch` | Switch between `.h` and `.c` |

### Go

| Key | What it does |
|---|---|
| `<leader>ctf` / `ctt` / `ctp` | Test this function / file / package |
| `<leader>cat` / `caa` | Write test tables in `_test.go`: this function / all |
| `<leader>ccv` | Coverage (writes `cover.cov`) |
| `<leader>cie` | Add `if err != nil` |
| `<leader>cim` | Implement an interface: on the struct's name, type something like `io.Reader`, Enter |
| `<leader>cfs` / `cfw` | Fill in struct fields / switch cases |
| `<leader>cta` / `ctr` | Add / remove struct tags |
| `<leader>cmt` | `go mod tidy` |

Failing tests show in a list at the bottom. If `<leader>ctf` opens an empty list, you opened nvim in the folder above `go.mod`. Go to the module's folder in the file tree, press `<leader>cd` and try again.

Try: on a function name, press `<leader>cat`, fill in a test case, then press `<leader>ctf` inside the test.

### Rust

| Key | What it does |
|---|---|
| `<leader>cr` / `cD` | Run / debug (pick from a list) |
| `<leader>cc` | Clippy |
| `<leader>cm` | Expand the macro |
| `<leader>cd` | Open its docs in the browser |
| `<leader>cw` | Reload the workspace |
| `Alt-j` / `Alt-k` | Move the function or struct down / up |
| `J` | Join lines the way Rust expects |

### TypeScript and JavaScript

| Key | What it does |
|---|---|
| `<leader>co` | Organize imports |
| `<leader>cM` / `cu` | Add missing imports / remove unused ones |
| `<leader>cR` | Files that import this file |
| `<leader>cV` | Pick the TypeScript version |

## `<leader>d`: debug

| Key | What it does |
|---|---|
| `<leader>db` | Set / remove a breakpoint |
| `<leader>dB` | Breakpoint with a condition, like `i == 5` |
| `<leader>dc` | Start; when stopped, continue |
| `<leader>do` | Next line, without stepping into functions |
| `<leader>di` / `dO` | Step into / out of the function |
| `<leader>dl` | Run the last debug session again |
| `<leader>dt` | Stop |
| `<leader>du` | Open / close the debug windows |
| `<leader>dr` | REPL: type a variable to see its value |
| `<leader>dT` | Debug the Go test under the cursor |

In C, compile with `-g` first. `<leader>dc` then asks for the program's path.

Try: `<leader>db` on a line, `<leader>dc` to run up to it (the variables show on the side), `<leader>do` a few times, then `<leader>dt`.

## `<leader>g` and `<leader>h`: git

`<leader>g` is for the repo. `<leader>h` is for hunks, the groups of neighboring changed lines in this file.

| Key | What it does |
|---|---|
| `<leader>go` | Changed files |
| `<leader>gb` | Branches |
| `<leader>gC` | Commits |
| `<leader>hp` / `hi` | Show the hunk's old and new lines: in a window / in the file |
| `<leader>hs` / `hS` | Stage the hunk / the whole file. On a staged hunk, `hs` unstages it |
| `<leader>hr` / `hR` | Discard the hunk / every change in the file |
| `<leader>hb` | Who wrote this line, and when |
| `<leader>hd` / `hD` | Side-by-side diff against the stage / the last commit |
| `<leader>hq` / `hQ` | Every hunk in a list: this file / the repo |

In visual mode, `<leader>hs` and `<leader>hr` work only on the selected lines. `u` brings back what `<leader>hr` discarded. `ih` is the hunk as a text object: `yih` copies it, `vih` selects it.

Try: change two places in a file. On one of them, `<leader>hp` to look, `<leader>hs` to stage, then commit from lazygit in Rex.

## `<leader>l`: LSP

| Key | What it does |
|---|---|
| `<leader>la` | Code action: suggested fixes for the error |
| `<leader>lr` | Rename across the whole project |
| `<leader>lf` | Format (in visual mode, only the selection) |
| `<leader>ld` / `lw` | Error list: this file / the project |
| `<leader>lj` / `lk` | Next / previous error, same as `]d` / `[d` |
| `gl` | The whole error on this line |
| `<leader>ls` / `lS` | Symbols: this file / the project (type a name) |
| `<leader>ll` | Run a code lens |
| `<leader>li` / `lI` | LSP status / Mason |

Saving with `:w` also formats. Both follow the repo's settings, and the rules are at the top of [format.lua](../lua/custom/format.lua).

Try: `<leader>lr` on a function name, type a new name, then `:wa` to save every changed file.

## `<leader>s`: search

| Key | What it does |
|---|---|
| `<leader>sf` | File names |
| `<leader>sg` | Text in the project |
| `<leader>sw` | The word under the cursor (or the text selected with `v`) in the project |
| `<leader>s/` | Text in the open files |
| `<leader>s.` | Recently opened files |
| `<leader>sr` | Bring back the last search |
| `<leader>sk` | Key bindings |
| `<leader>sh` | Neovim help |
| `<leader>sM` | Man pages, including C functions like `strcpy` |
| `<leader>sN` | This config's files |
| `<leader>sC` / `sR` / `sc` | Commands / registers / color schemes |
| `<leader>ss` | All of Telescope's searches |

### In the search window

| Key | What it does |
|---|---|
| `Ctrl-n` / `Ctrl-p` | Down / up |
| `Enter` | Open |
| `Ctrl-v` / `Ctrl-x` | Open in a split on the right / below |
| `Ctrl-o` | Open in leaf |
| `Ctrl-d` / `Ctrl-u` | Scroll the preview |
| `Ctrl-q` | Send the results to the quickfix list |
| `Ctrl-/` | All the keys here |
| `Esc Esc` | Close |

Try: `<leader>sg`, type a few words of an error message from a log, open a result, then `<leader>sr` to get the list back.

## `<leader>t`: toggle

| Key | What it does |
|---|---|
| `<leader>td` | Todo list for quick notes |
| `<leader>tm` | Maximize the split; press again to restore it |
| `<leader>th` | Inlay hints: the faint types and parameter names in the code |
| `<leader>te` | Errors and warnings in this file. Off hides them; the linter keeps running |
| `<leader>tv` | Error and warning messages at the end of lines, in every file. The signs on the left stay, and `gl` shows the message |
| `<leader>tb` | Git blame next to the line |
| `<leader>tD` | Show deleted lines |
| `<leader>tw` | Highlight the changed words in changed lines |
| `<leader>tH` / `tr` | Hardtime warnings / report |

### Todo list

The same list opens in every project. To add a note, press `<leader>td`, then `i`, type it and press Enter. When it asks for a priority, press Enter again to skip it.

| Key | What it does |
|---|---|
| `i` | New note |
| `x` | Started; press again for done |
| `e` | Edit |
| `d` / `u` | Delete (confirm with `y`) / bring back what you deleted |
| `q` | Close |
| `?` | All keys |

## `<leader>w`: session

| Key | What it does |
|---|---|
| `<leader>wr` | Restore this folder's last session (files, splits) |
| `<leader>wa` | Save the session |

If you started nvim with `nvim` or `nvim .`, the session saves by itself when you quit. With `nvim main.go` it doesn't.

Try: open a few files, quit, run `nvim .` in the same folder and press `<leader>wr`.

## `<leader>x`: lists

| Key | What it does |
|---|---|
| `<leader>xq` | Quickfix: `:make` errors, and results sent from search with `Ctrl-q` |
| `<leader>xt` | `TODO:` comments in the project's code |
| `<leader>xl` | Location list |

## Movement

| Key | Where to |
|---|---|
| `w` / `b` / `e` | Next word / start of the word / end of the word |
| `0` / `^` / `$` | Start of the line / first letter / end |
| `f)` / `t)` | The next `)` on the line / just before it. `F)` `T)` go backwards |
| `;` / `,` | Repeat the last `f` or `t` / in the opposite direction |
| `}` / `{` | Next / previous blank line |
| `%` | The matching bracket |
| `gg` / `G` / `42G` | Start of the file / end / line 42 |
| `5j` / `5k` | Five lines down / up |
| `/word` Enter | Search. `n` next, `N` previous |
| `*` / `#` | Next / previous place the word under the cursor appears |

If you also learn from other Vim guides: here `H` and `L` switch tabs, and `s` and `S` replace text with what you copied. For Vim's usual `s`, use `cl`. For `S`, use `cc`.

Try: at the start of the line `foo(a, b) bar`, press `fb`, then `;` for the next `b`.

## Jumping in code

| Key | Where to |
|---|---|
| `gd` | The definition |
| `grr` | Where it's used |
| `gri` | Implementations of the interface |
| `grt` | The variable's type |
| `gD` | The declaration (in C, the line in the header). Works in C and Rust |
| `K` | Show its docs without going there |
| `Ctrl-o` / `Ctrl-i` | Back / forward to where you came from |
| `gx` | Open the link under the cursor in the browser |
| `]m` / `[m` | Next / previous function start. `]M` `[M` for the end |
| `]]` / `[[` | Next / previous struct or class. In Go, every top-level `func` and `type` |
| `]d` / `[d` | Next / previous error |
| `]c` / `[c` | Next / previous git change |
| `]t` / `[t` | Next / previous TODO |
| `]q` / `[q` | Next / previous quickfix line |

Try: `gd` on a function call to read the function, `Ctrl-o` to come back, then `grr` to see where else it's used.

## Editing text

Most editing commands are letters typed one after another in normal mode. They have three parts:

```
c   i   "
│   │   └── of what: quotes
│   └────── inside (type a to include the quotes)
└────────── what to do: delete and start typing
```

`iw`, `i"` and `af` don't work alone. They need an action in front: `ciw`, `di"`, `yaf`. If you type `iw` on its own, `i` starts insert mode and you get the letter `w`.

| First letter | What it does |
|---|---|
| `c` | Delete and start typing |
| `d` | Delete |
| `y` | Copy |
| `v` | Select |
| `s` | Replace with what you copied ([substitute](#substitute-replace-with-what-you-copied)) |
| `gc` | Comment out, or uncomment if it's a comment (also on a selection) |

### With lines and movements

A [movement](#movement) can also follow the first letter: `dw`, `ct)`, `y$`.

| Key | What it does |
|---|---|
| `dw` | Delete up to the next word |
| `ct)` | Delete up to `)` and type |
| `D` / `C` | Delete the rest of the line / delete it and type |
| `dd` / `yy` / `cc` | Delete / copy / retype the line |
| `p` / `P` | Paste after / before |
| `x` / `r` + letter | Delete / replace the letter |
| `J` | Join the line below onto this one |
| `I` / `A` | Type at the start / end of the line |
| `o` / `O` | Open a new line below / above and type |
| `u` / `Ctrl-r` | Undo / redo |
| `.` | Repeat the last change |

### Word, quotes, brackets, parameter

After a key that starts with `c`, type the new text and press `Esc`.

| Key | What it does | Before | After |
|---|---|---|---|
| `ciw` `total` | Change a word | `count := 1` | `total := 1` |
| `daw` | Delete a word | `foo bar baz` | `foo baz` |
| `ci"` `bye` | Change what's inside quotes | `Println("hello")` | `Println("bye")` |
| `ci)` `3, 4` | Change all the arguments | `add(1, 2)` | `add(3, 4)` |
| `di)` | Delete all the arguments | `add(1, 2)` | `add()` |
| `cia` `x int` | Change one parameter | `add(a int, b int)` | `add(x int, b int)` |
| `daa` (on `b`) | Delete a parameter with its comma | `add(a int, b int)` | `add(a int)` |
| `ci]` `i` | Inside square brackets | `list[10]` | `list[i]` |
| `ci}` `B: 2` | Inside curly braces | `T{A: 1}` | `T{B: 2}` |
| `cit` `new` | Inside an HTML tag | `<b>old</b>` | `<b>new</b>` |
| `cin)` `x` (on `a`) | Inside the next brackets | `f(a) g(b)` | `f(a) g(x)` |
| `cil)` `x` (on `b`) | Inside the previous brackets | `f(a) g(b)` | `f(x) g(b)` |

`ciq` works with any kind of quote, `cib` with any kind of bracket. `q`, `b`, `n` and `l` come from mini.ai, `a`, `f` and `c` from treesitter, and the rest are built into Vim. `ciw` changes only that word; to rename it everywhere, use `<leader>lr`.

### Function and struct

The cursor can be anywhere inside the function.

| Key | What it does |
|---|---|
| `yaf` | Copy the function (then go somewhere else and `p`) |
| `daf` | Delete the function |
| `cif` | Delete the body and rewrite it |
| `gcaf` | Comment out the function |
| `vaf` | Select the function |
| `yac` / `dac` / `vac` | Copy / delete / select a struct |
| `gcc` | Comment out one line |

In Go, after `cif` the closing `}` sticks to the last line. `:w` fixes it.

Try: in any Go or Lua function, `vaf` to see what it covers, `Esc`, then `yaf`, move below the function and `p`.

### Substitute: replace with what you copied

In these examples, `NEW` was copied first. What you copied isn't lost, so `.` repeats the replacement.

| Key | What it does | Before | After |
|---|---|---|---|
| `siw` | Replace a word | `foo bar baz` | `foo NEW baz` |
| `si"` | Replace what's inside quotes | `say "hi"` | `say "NEW"` |
| `S` (on `bar`) | Replace the rest of the line | `foo bar baz` | `foo NEW` |
| `ss` | Replace the whole line | `foo bar baz` | `NEW` |
| select, `s` | Replace the selection | `foo bar baz` | `foo NEW baz` |

Try: `yiw` on a word, `siw` on another, then `.` on a third.

### Surround: add, delete or change what's around

`ys` adds, `ds` deletes, `cs` changes.

| Key | What it does | Before | After |
|---|---|---|---|
| `ysiw"` | Put a word in quotes | `bar` | `"bar"` |
| `ysiw)` | Put it in brackets | `bar` | `(bar)` |
| `ysiw(` | Put it in brackets with spaces | `bar` | `( bar )` |
| `yss)` | Put the line in brackets | `foo bar` | `(foo bar)` |
| select, `S"` | Put the selection in quotes | `bar` | `"bar"` |
| `ysiwf` `print` Enter | Wrap it in a function call | `bar` | `print(bar)` |
| `ysiwt` `div` Enter | Wrap it in an HTML tag | `bar` | `<div>bar</div>` |
| `ds"` | Remove the quotes | `"hi"` | `hi` |
| `dsf` (on `y`) | Remove a call, keep what's inside | `print(y)` | `y` |
| `cs)'` | Turn brackets into quotes | `(b)` | `'b'` |

`ci"` and `si"` change the text inside the quotes. `cs"'` and `ds"` change the quotes themselves. `S` is substitute in normal mode and surround in visual mode.

Try: on any word, `ysiw"`, then `cs"'`, then `ds'`.

### Blank line

`]` then Space adds a blank line below, `[` then Space above. The cursor stays where it is.

## Visual mode

| Key | What it does |
|---|---|
| `v` / `V` / `Ctrl-v` | Select by character / line / column |
| `>` / `<` | Indent / unindent; the selection stays |
| `Alt-j` / `Alt-k` | Move the lines down / up |

To replace the selection with what you copied, press [`s`](#substitute-replace-with-what-you-copied). `p` pastes in the wrong place when the selection ends at the end of a line.

## While typing (insert mode)

| Key | What it does |
|---|---|
| `Enter` | Accept the selected suggestion |
| `Tab` / `Shift-Tab` | Next / previous suggestion. With the list closed, `Tab` jumps out of the brackets |
| `Ctrl-Space` | Open the suggestion list |
| `Ctrl-e` | Close the suggestion list |
| `Ctrl-f` / `Ctrl-b` | Scroll the docs beside it |
| `Ctrl-k` | Hide / show the function's parameters, which appear by themselves as you type |
| `Ctrl-l` / `Ctrl-h` | Next / previous placeholder in a snippet |

## Windows, tabs, scrolling

| Key | What it does |
|---|---|
| `Ctrl-h` `j` `k` `l` | Go to the left, lower, upper, right window |
| `Ctrl-w v` / `Ctrl-w s` | Open a split on the right / below |
| `Ctrl-w q` | Close the window |
| `Ctrl-d` / `Ctrl-u` | Half a page down / up, cursor centered |
| `zz` `zt` `zb` | Put the line at the middle, top, bottom of the screen |
| `Esc` | Clear search highlighting |
| `Esc Esc` | In a terminal: back to normal mode |

## File tree (`<leader>e`)

| Key | What it does |
|---|---|
| `Enter` | Open |
| `Ctrl-v` / `Ctrl-x` | Open in a split on the right / below |
| `a` | New file; end it with `/` for a folder |
| `r` / `d` | Rename / delete |
| `c` / `x` / `p` | Copy / cut / paste |
| `y` / `Y` / `gy` | Copy the name / relative path / full path to the clipboard |
| `f` / `F` | Filter / clear the filter |
| `H` / `I` | Show or hide hidden files / gitignored files |
| `E` / `W` | Expand / collapse all folders |
| `Ctrl-t` | Go up one folder |
| `<leader>cd` | Make this the working folder |
| `?` | All keys |

## Changing a key

The general keys are in [keymaps.lua](../lua/custom/plugins/keymaps.lua). The top of that file says where the others are. Menu names are in `init.lua`, in the `which-key` section. When you change a key, update this page too.
