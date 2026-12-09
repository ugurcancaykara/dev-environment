-- What runs in a terminal pane and where, and the list of all panes. Used by
-- lazygit.lua, copy_folder.lua, find_pane.lua and bin/find-pane.lua.

local M = {}

local TERMINAL = "com.superlogical.terminal"
local HOME = os.getenv("HOME") or ""

--- Calls a terminal method on a pane; nil when the pane isn't a terminal.
-- session_id can be left out for a pane in the action's own session.
function M.call(method, block_id, session_id)
  return (rex.block.call(TERMINAL, method, { block_id = block_id, session_id = session_id }))
end

--- The working directory and the name of the program in front.
function M.program(block_id, session_id)
  if block_id == nil then return nil end
  local info = M.call("process", block_id, session_id)
  if info == nil then return nil end
  local front = info.foreground or info.child or {}
  local dir = front.cwd
  -- A program of another user (sudo) hides its directory; the shell it was run from has one.
  for _, parent in ipairs(info.ancestors or {}) do dir = dir or parent.cwd end
  local name = front.script or front.argv0 or front.name
  return dir, name and name:gsub("^%-", ""):match("[^/]+$")
end

--- A path as it's written in a shell: ~ for the home directory.
function M.short(dir)
  if dir == HOME or dir:sub(1, #HOME + 1) == HOME .. "/" then return "~" .. dir:sub(#HOME + 1) end
  return dir
end

--- A session's tabs and panes. bin/find-pane.lua replaces this one.
function M.view(session_id)
  return rex.session.view{ session_id = session_id } or {}
end

--- Every pane of every session on the server, except the ones in `skip` (pane ID = true).
function M.all(skip)
  local panes = {}
  local sessions, err = rex.call("session.list")
  if sessions == nil then error(err, 0) end
  for _, session in ipairs(sessions.sessions or {}) do
    for _, window in ipairs(M.view(session.session_id).windows or {}) do
      for _, layer in ipairs(window.layers or {}) do
        for _, block in ipairs(layer.blocks or {}) do
          if not skip[block.block_id] then
            local title = (M.call("title", block.block_id, session.session_id) or {}).title
            local dir, program = M.program(block.block_id, session.session_id)
            if title == nil or title == "" then title = program or block.label or window.label end
            local where = { session.label }
            -- A tab without a name is called "Window" and its ID.
            local tab = window.label or ""
            if tab ~= "" and not tab:match("^Window %x+$") then where[#where + 1] = tab end
            if dir then where[#where + 1] = M.short(dir) end
            if program then where[#where + 1] = program end
            panes[#panes + 1] = {
              block_id = block.block_id, session_id = session.session_id, window_id = window.window_id,
              minimized = layer.state == "minimized" and layer.layer_id or nil,
              title = title, where = table.concat(where, " · "),
            }
          end
        end
      end
    end
  end
  return panes
end

--- Focuses a pane, and brings it back first if its floating layer is minimized.
function M.focus(session_id, block_id, minimized)
  if minimized then
    rex.session.set_layer_state{ session_id = session_id, layer_id = minimized, state = "normal" }
  end
  local _, err = rex.session.focus_block{ session_id = session_id, block_id = block_id }
  if err ~= nil then error(err, 0) end
end

return M
