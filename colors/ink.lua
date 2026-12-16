-- Quiet charcoal with a single terracotta accent
local ink = {
   bg      = '#17181c',
   raised  = '#26282f',
   line    = '#30323b',
   dim     = '#a0a2ae',
   text    = '#d9dae0',
   bright  = '#f1f1f4',
   accent  = '#e08a6a',
}

return {
   palette = ink,
   glass = 0.82, -- tint over the blurred wallpaper: 0 = none, 1 = solid
   scheme = {
      foreground = ink.text,
      background = ink.bg,
      cursor_bg = ink.accent,
      cursor_border = ink.accent,
      cursor_fg = ink.bg,
      selection_bg = '#3b3e4a',
      selection_fg = ink.bright,
      ansi = {
         '#2a2c34', '#e5737d', '#8fbf87', '#e0b572',
         '#7fa6e0', '#c094d8', '#74bdbd', '#c9cad2',
      },
      brights = {
         '#747786', '#f08c94', '#a6d49e', '#eec98b',
         '#9bbcf0', '#d3aceb', '#8fd3d3', ink.bright,
      },
      tab_bar = {
         background = 'rgba(0, 0, 0, 0)',
         active_tab = { bg_color = ink.raised, fg_color = ink.bright },
         inactive_tab = { bg_color = 'rgba(0, 0, 0, 0)', fg_color = ink.dim },
         inactive_tab_hover = { bg_color = 'rgba(0, 0, 0, 0)', fg_color = ink.text },
         new_tab = { bg_color = 'rgba(0, 0, 0, 0)', fg_color = ink.dim },
         new_tab_hover = { bg_color = 'rgba(0, 0, 0, 0)', fg_color = ink.accent },
      },
      visual_bell = ink.raised,
      scrollbar_thumb = ink.line,
      split = ink.line,
      compose_cursor = ink.accent,
   },
}
