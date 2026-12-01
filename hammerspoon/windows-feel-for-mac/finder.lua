-- Finder behaves like Explorer:
--   Enter opens          F2 renames            Delete -> Trash (Shift+Delete: delete now)
--   Backspace = Back     Ctrl+X/Ctrl+V cut and move files
--   Ctrl+E search        Ctrl+L "Go to folder" (address bar)   Ctrl+D -> Trash
-- These only apply while the file list has focus, so typing a file name still works.
-- (Ctrl+<key> arrives here as Cmd+<key> because Karabiner already converted it.)
local util = require("windows-feel-for-mac.util")
local M = {}

local FINDER = "com.apple.finder"
local key = hs.keycodes.map
local FILE_VIEW_ROLES = {
  AXOutline = true, AXTable = true, AXList = true, AXBrowser = true,
  AXScrollArea = true, AXGroup = true, AXRow = true, AXColumn = true, AXCell = true,
}

local function inFileView()
  local ok, role = pcall(function()
    local el = hs.axuielement.systemWideElement():attributeValue("AXFocusedUIElement")
    return el and el:attributeValue("AXRole")
  end)
  return ok and role ~= nil and FILE_VIEW_ROLES[role] == true
end

local cut = nil -- nil | "pending" | pasteboard change count of the cut files

local function onKey(e)
  if util.isSynthetic(e) then return false end
  local code, f = e:getKeyCode(), e:getFlags()
  local noMods = not (f.cmd or f.alt or f.ctrl or f.shift)
  local cmdOnly = f.cmd and not (f.alt or f.ctrl or f.shift)

  if code == key["return"] and noMods and inFileView() then
    util.send({ "cmd" }, "o")
    return true
  elseif code == key.f2 and noMods and inFileView() then
    util.send({}, "return")
    return true
  elseif code == key.forwarddelete and not (f.cmd or f.alt or f.ctrl) and inFileView() then
    util.send(f.shift and { "cmd", "alt" } or { "cmd" }, "delete")
    return true
  elseif code == key.delete and noMods and inFileView() then
    util.send({ "cmd" }, "[")
    return true
  elseif cmdOnly and code == key.x and inFileView() then
    util.send({ "cmd" }, "c")
    cut = "pending"
    hs.timer.doAfter(0.3, function() if cut == "pending" then cut = hs.pasteboard.changeCount() end end)
    return true
  elseif cmdOnly and code == key.v and cut and inFileView() then
    local stillCut = cut == "pending" or cut == hs.pasteboard.changeCount()
    cut = nil
    if stillCut then
      util.send({ "cmd", "alt" }, "v") -- Finder's "Move Item Here"
      return true
    end
  elseif cmdOnly and code == key.c then
    cut = nil
  elseif cmdOnly and code == key.e then
    util.send({ "cmd" }, "f")
    return true
  elseif cmdOnly and code == key.l then
    util.send({ "cmd", "shift" }, "g")
    return true
  elseif cmdOnly and code == key.d and inFileView() then
    util.send({ "cmd" }, "delete")
    return true
  end
  return false
end

function M.start()
  M.tap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, onKey)
  util.onAppActivated(function(bundleID)
    if bundleID == FINDER and not util.isPaused() then M.tap:start() else M.tap:stop() end
  end)
end

return M
