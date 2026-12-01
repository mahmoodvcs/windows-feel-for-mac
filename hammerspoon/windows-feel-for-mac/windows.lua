-- Window management like Windows 11:
--   Win+←/→      snap left/right half; again moves to the next monitor
--   Win+↑        maximise (or top quarter if snapped to a side)
--   Win+↓        restore / bottom quarter / minimise
--   Win+Shift+←/→ move window to the other monitor
--   Win+D        show desktop      Win+Tab  Mission Control (Task View)
--   Win+M        minimise all      Win+Shift+M  restore them
--   Win+1..9     taskbar apps (cycle that app's windows if already in front)
--   Alt+F4       close window (quit the app when it was the last window)
local util = require("windows-feel-for-mac.util")
local M = {}

local U = {
  left        = { x = 0,   y = 0,   w = 0.5, h = 1 },
  right       = { x = 0.5, y = 0,   w = 0.5, h = 1 },
  max         = { x = 0,   y = 0,   w = 1,   h = 1 },
  topLeft     = { x = 0,   y = 0,   w = 0.5, h = 0.5 },
  bottomLeft  = { x = 0,   y = 0.5, w = 0.5, h = 0.5 },
  topRight    = { x = 0.5, y = 0,   w = 0.5, h = 0.5 },
  bottomRight = { x = 0.5, y = 0.5, w = 0.5, h = 0.5 },
}
local saved = {} -- window id -> frame before it was snapped, for restore

local function near(a, b) return math.abs(a - b) <= 24 end

local function currentSnap(win)
  local f, s = win:frame(), win:screen():frame()
  for name, u in pairs(U) do
    if near(f.x, s.x + u.x * s.w) and near(f.y, s.y + u.y * s.h)
        and near(f.w, u.w * s.w) and near(f.h, u.h * s.h) then
      return name
    end
  end
  return nil
end

local function place(win, name, screen)
  if not currentSnap(win) then saved[win:id()] = win:frame() end
  local s = (screen or win:screen()):frame()
  local u = U[name]
  win:setFrame({ x = s.x + u.x * s.w, y = s.y + u.y * s.h, w = u.w * s.w, h = u.h * s.h })
end

local function restore(win)
  local f = saved[win:id()]
  if f then
    win:setFrame(f)
    saved[win:id()] = nil
  else
    local s = win:screen():frame() -- no remembered size: centre at 2/3 of the screen
    win:setFrame({ x = s.x + s.w / 6, y = s.y + s.h / 6, w = s.w * 2 / 3, h = s.h * 2 / 3 })
  end
end

local function withWindow(fn)
  return function()
    local win = hs.window.focusedWindow()
    if win and win:isStandard() then fn(win) end
  end
end

local function snapSide(side)
  local other = side == "left" and "right" or "left"
  local top, bottom = "top" .. side:gsub("^%l", string.upper), "bottom" .. side:gsub("^%l", string.upper)
  local otherTop, otherBottom = "top" .. other:gsub("^%l", string.upper), "bottom" .. other:gsub("^%l", string.upper)
  return withWindow(function(win)
    local cur = currentSnap(win)
    if cur == side or cur == top or cur == bottom then
      local nextScreen = side == "left" and win:screen():toWest() or win:screen():toEast()
      if nextScreen then place(win, other, nextScreen) end
    elseif cur == other then
      restore(win)
    elseif cur == otherTop then
      place(win, top)
    elseif cur == otherBottom then
      place(win, bottom)
    else
      place(win, side)
    end
  end)
end

local snapUp = withWindow(function(win)
  local cur = currentSnap(win)
  local nextOf = { left = "topLeft", right = "topRight", bottomLeft = "left", bottomRight = "right" }
  place(win, nextOf[cur] or "max")
end)

local snapDown = withWindow(function(win)
  local cur = currentSnap(win)
  local nextOf = { left = "bottomLeft", right = "bottomRight", topLeft = "left", topRight = "right" }
  if nextOf[cur] then
    place(win, nextOf[cur])
  elseif cur == "max" then
    restore(win)
  else
    win:minimize()
  end
end)

local minimisedByWinM = {}
local function minimiseAll()
  minimisedByWinM = {}
  for _, w in ipairs(hs.window.visibleWindows()) do
    if w:isStandard() then
      table.insert(minimisedByWinM, w)
      w:minimize()
    end
  end
end
local function restoreAll()
  for i = #minimisedByWinM, 1, -1 do minimisedByWinM[i]:unminimize() end
  minimisedByWinM = {}
end

-- Find a running app by its name in /Applications ("Visual Studio Code" runs as "Code").
local function findApp(name)
  local suffix = "/" .. name .. ".app"
  for _, a in ipairs(hs.application.runningApplications()) do
    local path = a:path()
    if a:name() == name or (path and path:sub(-#suffix) == suffix) then return a end
  end
  return nil
end

local function taskbar(name)
  return function()
    local app = findApp(name)
    if not app then hs.application.launchOrFocus(name) return end
    local wins = util.standardWindows(app)
    local front = hs.application.frontmostApplication()
    if not front or front:pid() ~= app:pid() or #wins == 0 then
      hs.application.launchOrFocus(name) -- also reopens a window if there is none
      local focused = app:focusedWindow()
      if (not focused or focused:isMinimized()) and wins[1] then wins[1]:unminimize():focus() end
      return
    end
    -- already in front: next window, or minimise if it only has one (like the taskbar)
    local focused = app:focusedWindow()
    if #wins == 1 then
      if focused then focused:minimize() else wins[1]:unminimize():focus() end
      return
    end
    table.sort(wins, function(a, b) return a:id() < b:id() end)
    local idx = 0
    for i, w in ipairs(wins) do if focused and w:id() == focused:id() then idx = i end end
    local nextWin = wins[idx % #wins + 1]
    if nextWin:isMinimized() then nextWin:unminimize() end
    nextWin:focus()
  end
end

local function altF4(config)
  return function()
    local app = hs.application.frontmostApplication()
    if not app then return end
    local win = app:focusedWindow()
    local isFinder = app:bundleID() == "com.apple.finder"
    if not win then
      if isFinder then -- Alt+F4 on the desktop: the shut-down dialog
        hs.osascript.applescript('tell application "loginwindow" to «event aevtrsdn»')
      elseif config.altF4QuitsLastWindow then
        app:kill()
      end
      return
    end
    win:close()
    if isFinder or not config.altF4QuitsLastWindow then return end
    hs.timer.doAfter(0.6, function()
      -- only quit if the window really closed (not waiting on "Save changes?")
      -- and the app has no other windows, including minimised ones
      if app:isRunning() and #util.standardWindows(app) == 0 then app:kill() end
    end)
  end
end

function M.start(config)
  hs.window.animationDuration = 0
  local W, WS = util.WIN, util.WIN_SHIFT

  util.hotkey(W, "left", snapSide("left"))
  util.hotkey(W, "right", snapSide("right"))
  util.hotkey(W, "up", snapUp)
  util.hotkey(W, "down", snapDown)
  util.hotkey(WS, "left", withWindow(function(w) w:moveOneScreenWest(false, true) end))
  util.hotkey(WS, "right", withWindow(function(w) w:moveOneScreenEast(false, true) end))
  util.hotkey(WS, "up", withWindow(function(w) place(w, "max") end))

  util.hotkey(W, "d", function() hs.spaces.toggleShowDesktop() end)
  util.hotkey(W, "tab", function() hs.spaces.toggleMissionControl() end)
  util.hotkey(W, "m", minimiseAll)
  util.hotkey(WS, "m", restoreAll)

  for i, name in ipairs(config.taskbar or {}) do
    if i <= 9 then util.hotkey(W, tostring(i), taskbar(name)) end
  end

  util.hotkey({ "alt" }, "f4", altF4(config))
end

return M
