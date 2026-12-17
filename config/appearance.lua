local platform = require('utils.platform')
local ink = require('colors.ink')

---@type Config
return {
   max_fps = 120,
   front_end = 'OpenGL', -- WebGpu crashed in the AMD driver (amdxc64.dll)
   underline_thickness = '1.5pt',

   -- cursor
   animation_fps = 120,
   cursor_blink_ease_in = 'EaseOut',
   cursor_blink_ease_out = 'EaseOut',
   default_cursor_style = 'SteadyBar',
   cursor_blink_rate = 650,

   -- color scheme
   colors = ink.scheme,

   background = require('utils.background'),

   -- scrollbar
   enable_scroll_bar = false,

   -- tab bar
   enable_tab_bar = true,
   tab_bar_at_bottom = true,
   hide_tab_bar_if_only_one_tab = false,
   use_fancy_tab_bar = false,
   tab_max_width = 32,
   show_tab_index_in_tab_bar = false,
   switch_to_last_active_tab_when_closing_tab = true,

   -- command palette
   command_palette_fg_color = ink.palette.text,
   command_palette_bg_color = ink.palette.raised,
   command_palette_font_size = 12,
   command_palette_rows = 25,

   -- window
   -- no title bar, but keep the resizable frame: without it Windows can't snap (Win+Arrow)
   -- or drag the window, and a Mac window can't be moved or resized
   window_decorations = 'RESIZE',
   window_padding = {
      left = 20,
      right = 20,
      top = 16,
      bottom = 12,
   },
   adjust_window_size_when_changing_font_size = false,
   window_close_confirmation = 'NeverPrompt',
   window_frame = {
      active_titlebar_bg = ink.palette.bg,
   },
   inactive_pane_hsb = {
      -- dim other panes strongly so the active one stands out
      saturation = 0.6,
      brightness = 0.45,
   },

   visual_bell = {
      fade_in_function = 'EaseIn',
      fade_in_duration_ms = 250,
      fade_out_function = 'EaseOut',
      fade_out_duration_ms = 250,
      target = 'CursorColor',
   },
}
