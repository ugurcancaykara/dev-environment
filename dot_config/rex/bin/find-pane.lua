-- The Rex side of bin/find-pane, run with `rex do`, on another machine's server with -S.

local dir = debug.getinfo(1, "S").source:match("^@?(.*)/bin/[^/]+$")
package.path = dir .. "/?.lua;" .. package.path
local pane = require("pane")
local args = rex.args

-- Unlike the config, a script has to attach to a session before it can use it.
function pane.view(session_id)
  return (rex.call("session.attach", { session_id = session_id }) or {}).view or {}
end

-- One row per pane: host, session, window, minimized layer, pane, then the text to show.
local function list()
  local clean = function(text) return (text:gsub("%c", " ")) end
  -- Not the pane we came from, and not the finder itself.
  for _, p in ipairs(pane.all{ [args.from or ""] = true, [args.finder or ""] = true }) do
    local where = args.host and args.host .. " · " .. p.where or p.where
    print(table.concat({
      args.host or "-", p.session_id, p.window_id, p.minimized or "-", p.block_id,
      clean(p.title) .. "  \27[2m" .. clean(where) .. "\27[0m",
    }, "\t"))
  end
end

-- The pane's screen, drawn again whenever it changes. fzf stops this when the selection moves.
local function preview()
  local rows, last = tonumber(args.rows) or 20, nil
  pane.view(args.session)
  while true do
    local screen, err = rex.block.call("com.superlogical.terminal", "format", {
      session_id = args.session, block_id = args.block, format = "vt", trim = true,
      area = { from = { tag = "active", x = 0, y = 0 } },
    })
    local text = screen and screen.content or tostring(err)
    if text ~= last then
      last = text
      -- fzf shows colors but doesn't move the cursor, which is how Rex skips empty cells.
      text = text:gsub("\r", ""):gsub("\27%[(%d*)C", function(n) return (" "):rep(tonumber(n) or 1) end)
      local lines = {}
      for line in (text .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = line end
      while #lines > 0 and not lines[#lines]:gsub("\27%[[%d;:]*m", ""):find("%S") do lines[#lines] = nil end
      io.write("\27[2J", table.concat(lines, "\n", math.max(1, #lines - rows + 1)), "\27[0m\n")
      io.flush()
    end
    if screen == nil then return end
    rex.sleep(0.5)
  end
end

if args.mode == "list" then list()
elseif args.mode == "preview" then preview()
elseif args.mode == "focus" then
  pane.view(args.session)
  pane.focus(args.session, args.block, args.layer ~= "-" and args.layer or nil)
else error("find-pane.lua: unknown mode " .. tostring(args.mode), 0) end
