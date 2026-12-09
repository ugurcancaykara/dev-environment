-- ctrl+cmd+p: every pane of every session, also on the other machines in `rex hosts`,
-- with a live view of the selected one. Type part of its title, session, tab, folder
-- or program; enter goes there. bin/find-pane is the window.

local floating = require("floating")
local pane = require("pane")

local DIR = debug.getinfo(1, "S").source:match("^@?(.*)/[^/]+$")

-- Rex's own picker. It can't show a preview, but it needs nothing on the session's machine.
local function pick(ctx)
  local items, found = {}, {}
  for _, p in ipairs(pane.all{ [ctx.block_id or ""] = true }) do
    -- The picker searches the title and the subtitle only.
    items[#items + 1] = { id = p.block_id, title = p.title, subtitle = p.where, icon = "terminal" }
    found[p.block_id] = p
  end
  if #items == 0 then error("There is no other pane.", 0) end
  local picked, why, detail = rex.ui.pick{
    title = "Go to pane", placeholder = "Title, folder, program or session", items = items,
  }
  if why == "cancelled" or why == "timeout" then return end
  if picked == nil then error("Go to Pane: " .. (detail or why), 0) end
  local to = found[picked]
  pane.focus(to.session_id, to.block_id, to.minimized)
  rex.client.queue("session.select", { session_id = to.session_id, window_id = to.window_id })
end

rex.action{
  name     = "find_pane",
  title    = "Go to Pane…",
  keywords = "find pane tab session folder program switch jump preview host machine",
  run      = function(ctx)
    -- A floating pane runs on its session's machine, and only this one has bin/find-pane.
    if ctx.server ~= nil or ctx.client_id == nil then return pick(ctx) end
    -- It exits with 0 when the chosen pane is in this session. Then focus has to stay there,
    -- so this skips floating.run's last step, which focuses the pane we came from.
    floating.run(ctx, ("'%s/bin/find-pane' pick '%s' \"$1\" \"$2\" && exit"):format(DIR, ctx.client_id))
  end,
}

rex.bind("ctrl+cmd+p", "find_pane")
