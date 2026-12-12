# Non-default Vim behaviour

- `w` saves the file in normal mode (`lua/custom/plugins/keymaps.lua`), so it no longer moves to the next word there. `dw`, `cw` and `w` in visual mode still move by word, and in help, lists and plugin windows `w` is a motion as before. Use `e` or `W` to move forward by word.
- `q` and `Q` close files here (see [practice.md](practice.md#windows-tabs-scrolling)), so Vim's macro recording (`q`), replaying the last macro (`Q`) and the command-line window (`q:`, `q/`, `q?`) are gone; I don't use them.
