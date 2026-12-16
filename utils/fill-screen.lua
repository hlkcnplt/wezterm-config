local wezterm = require('wezterm')
local platform = require('utils.platform')

local TASKBAR = 48 -- Windows 11 taskbar height at 100% scaling

---Fill the screen but keep the taskbar visible.
---A borderless window (`window_decorations = 'NONE'`) would cover it when maximized.
return function(gui_window)
   if not platform.is_win then
      gui_window:maximize()
      return
   end
   local screen = wezterm.gui.screens().active
   local dpi = screen.effective_dpi or 96
   gui_window:set_position(screen.x, screen.y)
   gui_window:set_inner_size(screen.width, screen.height - math.ceil(TASKBAR * dpi / 96))
end
