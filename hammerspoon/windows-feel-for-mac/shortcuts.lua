-- Other Win-key shortcuts:  Win+E  File Explorer (new Finder window)
--                           Win+L  lock screen
--                           Win+I  Settings
-- (Win+R / Win+S / Win+. / Win+Shift+S / Win+Space are mapped directly by Karabiner.)
local util = require("windows-feel-for-mac.util")
local M = {}

local function newFinderWindow(folder)
  local script = string.format([[
    tell application "Finder"
      make new Finder window to (POSIX file %q as alias)
      activate
    end tell]], folder)
  local ok = hs.osascript.applescript(script)
  if not ok then hs.execute(string.format("open %q", folder)) end
end

function M.start(config)
  local W = util.WIN
  util.hotkey(W, "e", function() newFinderWindow(config.explorerFolder or os.getenv("HOME")) end)
  util.hotkey(W, "l", function() hs.caffeinate.lockScreen() end)
  util.hotkey(W, "i", function() hs.application.launchOrFocusByBundleID("com.apple.systempreferences") end)
end

return M
