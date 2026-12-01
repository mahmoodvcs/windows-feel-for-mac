-- Mouse like Windows:
--   * mouse wheel scrolls the Windows way, the trackpad stays "natural"
--   * Ctrl+click = Cmd+click (add to selection) instead of right-click
--   * Ctrl+scroll = zoom (browsers use Cmd+scroll on the Mac)
local util = require("windows-feel-for-mac.util")
local M = {}

local types = hs.eventtap.event.types
local props = hs.eventtap.event.properties
local WHEEL_PROPS = {
  props.scrollWheelEventDeltaAxis1, props.scrollWheelEventPointDeltaAxis1,
  props.scrollWheelEventFixedPtDeltaAxis1,
  props.scrollWheelEventDeltaAxis2, props.scrollWheelEventPointDeltaAxis2,
  props.scrollWheelEventFixedPtDeltaAxis2,
}

local function ctrlToCmd(e)
  local f = e:getFlags()
  if f.ctrl and not f.cmd then
    f.ctrl = nil
    f.cmd = true
    e:setFlags(f)
  end
end

function M.start(config)
  local natural = true
  if hs.mouse.scrollDirection then natural = hs.mouse.scrollDirection() == "natural" end
  local reverseWheel = config.reverseMouseWheel and natural

  util.tap({ types.scrollWheel }, function(e)
    -- a mouse wheel sends line-based ("not continuous") events, a trackpad does not
    if reverseWheel and e:getProperty(props.scrollWheelEventIsContinuous) == 0 then
      for _, p in ipairs(WHEEL_PROPS) do e:setProperty(p, -e:getProperty(p)) end
    end
    if config.ctrlClickLikeWindows then ctrlToCmd(e) end
    return false
  end)

  if config.ctrlClickLikeWindows then
    util.tap({ types.leftMouseDown, types.leftMouseUp, types.leftMouseDragged }, function(e)
      ctrlToCmd(e)
      return false
    end)
  end
end

return M
