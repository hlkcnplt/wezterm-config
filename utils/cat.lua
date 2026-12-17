-- A tiny cat that walks back and forth in the middle of the bottom bar
local wezterm = require('wezterm')

local TRACK = 30 -- cells it walks across
local STEP = 500 -- ms per cell, same as status_update_interval
local SIZE = 7

---@param cols number width of the window in cells
---@param right_width number cells taken by the status text to the right of the cat
---@return string
return function(cols, right_width)
   -- by clock, not by call count: extra status updates must not make it run
   local tick = math.floor(tonumber(wezterm.time.now():format('%s%3f')) / STEP)
   local span = TRACK - SIZE
   local pos = tick % (2 * span)
   local going_right = pos < span
   if not going_right then
      pos = 2 * span - pos
   end
   local eyes = tick % 9 == 0 and '-.-' or '^.^'
   local cat = going_right and '~(=' .. eyes .. ')' or '(' .. eyes .. '=)~'
   local gap = math.max(2, math.floor((cols - TRACK) / 2) - right_width)
   return cat .. (' '):rep(span - pos + gap)
end