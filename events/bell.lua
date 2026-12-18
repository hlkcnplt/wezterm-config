-- A program rang the bell (Claude Code waiting for you, a long build done, ...):
-- mark its tab with a bell until you look at it, and show a Windows/macOS toast
-- when the window isn't in front.
local wezterm = require('wezterm')

local M = {}

---Panes that rang while you weren't looking at them. GLOBAL survives config reloads.
local function rung()
   wezterm.GLOBAL.bell_panes = wezterm.GLOBAL.bell_panes or {}
   return wezterm.GLOBAL.bell_panes
end

---@return boolean true if one of the tab's panes rang and hasn't been seen yet
function M.tab_rang(tab)
   local panes = rung()
   for _, p in ipairs(tab.panes) do
      if panes[tostring(p.pane_id)] then
         return true
      end
   end
   return false
end

---@return boolean true if any pane rang and hasn't been seen yet
function M.any_rang()
   for _ in pairs(rung()) do
      return true
   end
   return false
end

---Clear the mark once the pane is in front of you. Called from the status update.
function M.clear_seen(window)
   local panes = rung()
   local active = window:active_pane()
   if window:is_focused() and active then
      panes[tostring(active:pane_id())] = nil
   end
   -- forget panes that were closed before you looked at them
   for id in pairs(panes) do
      local ok, pane = pcall(wezterm.mux.get_pane, tonumber(id))
      if not ok or not pane then
         panes[id] = nil
      end
   end
end

M.setup = function()
   wezterm.on('bell', function(window, pane)
      local id = tostring(pane:pane_id())
      local active = window:active_pane()
      local seen = window:is_focused() and active and tostring(active:pane_id()) == id
      if seen then
         return
      end
      rung()[id] = true
      if not window:is_focused() then
         local tab = pane:tab()
         local title = tab and tab:get_title() or ''
         window:toast_notification(
            'WezTerm',
            (title ~= '' and title or pane:get_title()) .. ' needs you',
            nil,
            4000
         )
      end
   end)
end

return M
