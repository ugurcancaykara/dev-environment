-- ctrl+cmd+g: lazygit in a floating pane, in the focused pane's directory.
-- Works from any pane: a shell, Claude Code, nvim, or leaf's browser.

local floating = require("floating")
local pane = require("pane")

rex.action{
  name     = "lazygit_popup",
  title    = "Open lazygit in a Floating Pane",
  keywords = "lazygit git floating popup",
  run      = function(ctx)
    floating.run(ctx, "lazygit", (pane.program(ctx.block_id)))
  end,
}

rex.bind("ctrl+cmd+g", "lazygit_popup")
