-- Our Rex config, loaded by init.lua. Rex's built-in default key bindings are used
-- as they are; this file adds plugins and a few local modules. What each one does:
-- README.md.

-- Plugins from GitHub, installed and locked by amber (amber-lock.json). After adding
-- one: `rex config reload && amber install`. ./update.sh updates them with the rest.
--
-- amber loads a plugin from its lua/ folder. The ones without it get one from `build`:
-- links to their own files, ignored by git so that amber can still update the clone.
local LUA = "mkdir -p lua && echo '*' > lua/.gitignore && "

local has_amber, amber = pcall(dofile, "/opt/homebrew/opt/amber-rex/libexec/amber.lua")
if has_amber then
  amber.setup{
    plugins = {
      -- alt+cmd+n: "New Session in Project…". Repositories directly under ~ are listed;
      -- others are added with "Add project…".
      { "almonk/rex-projects", main = "projects", opts = { roots = { "~" } },
        build = LUA .. "ln -sfn ../projects.lua lua/projects.lua" },

      -- shift+cmd+j: hints. ctrl+cmd+j: jump.
      { "jmayaalv/rex-hints", opts = { editor = "nvim" },
        build = LUA .. "ln -sfn .. lua/rex-hints" },

      -- cmd+`: Rexbox, the music player. build.sh downloads the release's app.
      { "ugurcancaykara/rexbox", version = "^0.1.0", build = "./build.sh" },
    },
  }
else
  rex.log("warn", "setup.lua: amber isn't installed, so its plugins are off (README.md): " .. tostring(amber))
end

-- neorex: lets neorex show Rex's native pickers. neorex writes this file each
-- time it starts; until then the pcall does nothing.
pcall(dofile, os.getenv("HOME") .. "/.local/state/neorex/rex.lua")

-- Local modules in this folder.
require("lazygit")      -- ctrl+cmd+g: lazygit in a floating pane
require("find_pane")    -- ctrl+cmd+p: go to any pane in any session
require("copy_folder")  -- ctrl+cmd+y: copy the pane's folder
