-- Windows feel for Mac: Windows-style behaviour for macOS (Hammerspoon part).
-- Loaded from ~/.hammerspoon/init.lua with: require("windows-feel-for-mac")
local util = require("windows-feel-for-mac.util")
local config = require("windows-feel-for-mac.config")

hs.autoLaunch(true)   -- start at login
hs.dockIcon(false)
hs.menuIcon(true)

WindowsFeel = { util = util } -- global, so nothing gets garbage-collected

for _, name in ipairs({ "windows", "shortcuts", "finder", "clipboard", "mouse" }) do
  local ok, err = pcall(function() require("windows-feel-for-mac." .. name).start(config) end)
  if not ok then
    print("Windows feel: failed to start " .. name .. ": " .. tostring(err))
    hs.alert.show("Windows feel: " .. name .. " failed to start, see the Hammerspoon console")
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

WindowsFeel.appWatcher = hs.application.watcher.new(function(_, event, app)
  if event == hs.application.watcher.activated then frontChanged(app) end
end)
WindowsFeel.appWatcher:start()
frontChanged(hs.application.frontmostApplication())

hs.alert.show("Windows feel loaded")
