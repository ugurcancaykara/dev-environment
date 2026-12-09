-- ctrl+cmd+y: copies the focused pane's folder, also while a program runs in it.

local floating = require("floating")
local pane = require("pane")

rex.action{
  name     = "copy_folder",
  title    = "Copy the Pane's Folder",
  keywords = "copy folder directory path pwd cwd clipboard",
  run      = function(ctx)
    local dir = pane.program(ctx.block_id)
    if dir == nil then error("This pane has no folder to copy.", 0) end
    local r, err = rex.exec({ "/usr/bin/pbcopy" }, { stdin = dir, env = { LC_CTYPE = "UTF-8" } })
    if r == nil then error(err, 0) end
    if not r.ok then error("pbcopy: " .. r.stderr, 0) end
    floating.note(ctx, "Copied " .. pane.short(dir))
  end,
}

rex.bind("ctrl+cmd+y", "copy_folder")
