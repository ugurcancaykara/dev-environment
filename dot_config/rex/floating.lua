-- Runs one command in a floating pane over the current tab. The pane closes
-- when the command exits, and focus goes back to the pane the action was run
-- from. lazygit.lua uses it; other full-screen programs (k9s, btop) can use it
-- the same way.

local M = {}

-- x, y, width and height, as fractions of the window.
local BOUNDS = { 0.05, 0.05, 0.9, 0.9 }

-- Rex starts the command with a login PATH (Homebrew and Rex's own folder),
-- but without ~/.local/bin, which ~/.zshrc adds. claude lives there.
local PRELUDE = 'export PATH="$HOME/.local/bin:$PATH"\n'

-- Rex focuses another pane when a floating pane closes, so the script focuses
-- the pane it came from before it exits. "$1" is the session, "$2" the pane.
local REFOCUS = '\n[ -n "$2" ] && rex focus -s "$1" "$2" >/dev/null 2>&1\n'

--- Runs `command`, a shell command line, in a floating pane.
-- @param ctx      The action's ctx (session_id, block_id).
-- @param command  The command line, run by /bin/sh.
-- @param dir      Working directory; nil starts in the home directory.
function M.run(ctx, command, dir)
  local script = PRELUDE .. command .. REFOCUS
  local options = {
    command = { "/bin/sh", "-c", script, "floating", ctx.session_id or "", ctx.block_id or "" },
  }
  if dir ~= nil and dir ~= "" then options.cwd = dir end
  local layer, err = rex.session.new_layer{
    bounds = BOUNDS,
    focus  = true,
    layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = options },
  }
  if err ~= nil then error("floating: " .. tostring(err), 0) end
  return layer
end

-- Where a pane is in its tab: x, y, width and height, as fractions.
local function find_rect(node, block_id)
  if node == nil then return nil end
  if node.block_id == block_id then return node.rect end
  return node.split and (find_rect(node.split.before, block_id) or find_rect(node.split.after, block_id))
end

--- Shows one line at the bottom of the tab for a moment, without taking focus.
-- Rex shows an action's errors itself, but has nothing for "it worked".
function M.note(ctx, text)
  local view = rex.session.view{} or {}
  local size = rex.block.call("com.superlogical.terminal", "size", { block_id = ctx.block_id })
  for _, window in ipairs(view.windows or {}) do
    for _, layer in ipairs(window.layers or {}) do
      local rect = find_rect(layer.layout, ctx.block_id)
      if rect and size then
        -- The text and a space on both sides, plus the frame Rex draws around it.
        local width = math.min((#text + 5) * rect[3] / size.columns, 0.9)
        local height = math.min(3.5 * rect[4] / size.rows, 0.5)
        rex.session.new_layer{
          window_id = window.window_id,
          bounds    = { (1 - width) / 2, 0.97 - height, width, height },
          focus     = false,
          layout    = rex.layout.block{
            flavor  = "com.superlogical.terminal.shell",
            options = {
              command = { "/bin/sh", "-c", "printf '\\033[H\\033[2J\\033[?25l %s' \"$1\"; sleep 1.5", "note", text },
              shell   = "none",
            },
          },
        }
        return
      end
    end
  end
end

return M
