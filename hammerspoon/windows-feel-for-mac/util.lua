-- Shared helpers: hotkeys and event taps that pause while a VM is in front,
-- and synthetic key presses that our own taps ignore.
local M = {}

M.WIN = { "ctrl", "alt", "cmd" }               -- Karabiner sends Win+<key> as this
M.WIN_SHIFT = { "ctrl", "alt", "cmd", "shift" }

local props = hs.eventtap.event.properties
local MARK = 0x5746 -- "WF": tags the events we post ourselves

local hotkeys, taps, appListeners = {}, {}, {}
local paused = false

function M.isSynthetic(event)
  return event:getProperty(props.eventSourceUserData) == MARK
end

-- Press and release a key combination, e.g. M.send({"cmd"}, "v").
function M.send(mods, key)
  for _, isDown in ipairs({ true, false }) do
    local e = hs.eventtap.event.newKeyEvent(mods, key, isDown)
    e:setProperty(props.eventSourceUserData, MARK)
    e:post()
  end
end

function M.hotkey(mods, key, fn)
  local hk = hs.hotkey.new(mods, key, fn)
  table.insert(hotkeys, hk)
  if not paused then hk:enable() end
  return hk
end

-- A global event tap that is stopped while a passthrough app is in front.
function M.tap(eventTypes, fn)
  local t = hs.eventtap.new(eventTypes, fn)
  table.insert(taps, t)
  if not paused then t:start() end
  return t
end

-- fn(bundleID) is called whenever another app comes to the front.
function M.onAppActivated(fn)
  table.insert(appListeners, fn)
end

function M.setPaused(p)
  if p == paused then return end
  paused = p
  for _, hk in ipairs(hotkeys) do if p then hk:disable() else hk:enable() end end
  for _, t in ipairs(taps) do if p then t:stop() else t:start() end end
end

function M.isPaused() return paused end

function M.appActivated(bundleID)
  for _, fn in ipairs(appListeners) do
    local ok, err = pcall(fn, bundleID)
    if not ok then print("Windows feel: " .. tostring(err)) end
  end
end

-- Event taps can be switched off by macOS if they are slow; turn them back on.
M.watchdog = hs.timer.doEvery(5, function()
  if paused then return end
  for _, t in ipairs(taps) do if not t:isEnabled() then t:start() end end
end)

function M.standardWindows(app)
  local out = {}
  for _, w in ipairs(app:allWindows()) do
    if w:isStandard() then table.insert(out, w) end
  end
  return out
end

return M
