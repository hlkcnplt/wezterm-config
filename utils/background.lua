-- Frosted glass from a pre-blurred wallpaper (shell/make-glass.ps1) instead of the live
-- Windows acrylic effect, so games and focus changes can't break it.
-- Without glass.png the background is a solid color.
local wezterm = require('wezterm')
local ink = require('colors.ink')

local layers = {}
local path = wezterm.config_dir .. '/glass.png'
local file = io.open(path, 'rb')
if file then
   file:close()
   table.insert(layers, {
      source = { File = path },
      width = '100%',
      height = '100%',
      repeat_x = 'NoRepeat',
      repeat_y = 'NoRepeat',
   })
end
table.insert(layers, {
   source = { Color = ink.palette.bg },
   height = '120%',
   width = '120%',
   vertical_offset = '-10%',
   horizontal_offset = '-10%',
   opacity = file and ink.glass or 1,
})

return layers
