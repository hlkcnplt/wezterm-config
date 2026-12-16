local wezterm = require('wezterm')
local platform = require('utils.platform')

---@type Config
return {
   -- Both ship inside WezTerm: nothing to install on any machine
   font = wezterm.font_with_fallback({ 'JetBrains Mono', 'Symbols Nerd Font Mono' }),
   font_size = platform.is_mac and 12 or 10,
   line_height = 1.2,
}
