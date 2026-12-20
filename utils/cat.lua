-- A tiny cat that walks back and forth in the middle of the bottom bar.
-- Its mood follows the machine: it runs when the CPU or RAM is busy, looks up when a tab
-- rang the bell, sleeps late at night, and sleeps on a deck chair all weekend.
local wezterm = require('wezterm')

local TRACK = 30 -- cells it walks across
local STEP = 500 -- ms per cell, same as status_update_interval
local SIZE = 8 -- every face below is this wide

---@param cols number width of the window in cells
---@param right_width number cells taken by the status text to the right of the cat
---@param mood {cpu: number|nil, ram: number|nil, alert: boolean}|nil
---@return string
return function(cols, right_width, mood)
   mood = mood or {}
   -- by clock, not by call count: extra status updates must not make it run
   local now = wezterm.time.now()
   local tick = math.floor(tonumber(now:format('%s%3f')) / STEP)
   local hour = tonumber(now:format('%H'))
   local busy = (mood.cpu or 0) >= 90 or (mood.ram or 0) >= 90
   -- %u: 1 = Monday ... 7 = Sunday
   local weekend = tonumber(now:format('%u')) >= 6
   local asleep = not busy and not mood.alert and hour < 6
   local gap = math.max(2, math.floor((cols - TRACK) / 2) - right_width)

   if weekend then
      -- weekends off: lies on the deck chair at the left edge and sleeps, nothing wakes it
      local zs = ({ 'z    ', 'z z  ', 'z z z' })[tick % 3 + 1]
      local lounge = '\\_(-.-) ' .. zs
      return lounge .. (' '):rep(TRACK - #lounge + gap)
   end

   local span = TRACK - SIZE
   local pos
   if asleep then
      pos = math.floor(span / 2) -- curled up in the middle
   else
      local t = busy and tick * 2 or tick -- busy: twice the speed
      if mood.alert then
         t = wezterm.GLOBAL.cat_tick or t -- stops where it is
      end
      wezterm.GLOBAL.cat_tick = t
      pos = t % (2 * span)
   end
   local going_right = pos < span
   if not going_right then
      pos = 2 * span - pos
   end

   local eyes
   if asleep then
      eyes = '-.-'
   elseif mood.alert then
      eyes = 'O.O'
   elseif busy then
      eyes = '>.<'
   else
      eyes = tick % 9 == 0 and '-.-' or '^.^'
   end

   local cat
   if asleep then
      cat = (tick % 4 < 2) and '(' .. eyes .. ')zZ ' or '(' .. eyes .. ')Zz '
   elseif mood.alert then
      cat = going_right and '~(=' .. eyes .. ')!' or '!(' .. eyes .. '=)~'
   elseif busy then
      cat = going_right and '~(=' .. eyes .. ');' or ';(' .. eyes .. '=)~'
   else
      cat = going_right and '~(=' .. eyes .. ') ' or ' (' .. eyes .. '=)~'
   end
   return cat .. (' '):rep(span - pos + gap)
end
