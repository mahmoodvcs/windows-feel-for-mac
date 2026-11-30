-- MacPort: Windows-style behaviour for macOS (Hammerspoon part).
-- Loaded from ~/.hammerspoon/init.lua with: require("macport")
local util = require("macport.util")
local config = require("macport.config")

hs.autoLaunch(true)   -- start at login
hs.dockIcon(false)
hs.menuIcon(true)

MacPort = { util = util } -- global, so nothing gets garbage-collected

for _, name in ipairs({ "windows", "shortcuts", "finder", "clipboard", "mouse" }) do
  local ok, err = pcall(function() require("macport." .. name).start(config) end)
  if not ok then
    print("MacPort: failed to start " .. name .. ": " .. tostring(err))
    hs.alert.show("MacPort: " .. name .. " failed to start, see the Hammerspoon console")
  end
end

-- Turn everything off while a VM / remote desktop is in front.
local passthrough = {}
for _, id in ipairs(config.passthroughApps or {}) do passthrough[id] = true end

local function frontChanged(app)
  local id = app and app:bundleID() or ""
  util.setPaused(passthrough[id] == true)
  util.appActivated(id)
end

MacPort.appWatcher = hs.application.watcher.new(function(_, event, app)
  if event == hs.application.watcher.activated then frontChanged(app) end
end)
MacPort.appWatcher:start()
frontChanged(hs.application.frontmostApplication())

hs.alert.show("MacPort loaded")
