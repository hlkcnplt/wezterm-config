-- tmux-style bottom bar:  [workspace/mode]  tabs ...   cat   folder  branch  cpu  ram  battery  [time]
local wezterm = require('wezterm')
local ink = require('colors.ink').palette
local folder = require('events.tabs').folder
local sysinfo = require('utils.sysinfo')
local cat = require('utils.cat')

local nf = wezterm.nerdfonts
local CLEAR = 'rgba(0, 0, 0, 0)'
local scheme = require('colors.ink').scheme

-- modes: their own color in the bottom-left pill and on the cursor
local MODES = {
   resize = { label = 'RESIZE', color = scheme.ansi[3] }, -- green
   search_mode = { label = 'SEARCH', color = scheme.ansi[4] }, -- yellow
   zoom = { label = 'ZOOM', color = scheme.ansi[5] }, -- blue
}

local M = {}

local function read(path)
   local f = io.open(path, 'r')
   if not f then
      return nil
   end
   local text = f:read('*a')
   f:close()
   return text
end

---Branch (or short commit) of the repo containing `dir`, read straight from .git
local function branch(dir)
   while dir and #dir > 0 do
      local git = dir .. '/.git'
      local link = read(git) -- worktrees/submodules: .git is a file pointing elsewhere
      local target = link and link:match('^gitdir:%s*(.-)%s*$')
      if target then
         git = target:match('^%a:') and target or (dir .. '/' .. target)
      end
      local head = read(git .. '/HEAD')
      if head then
         return head:match('^ref: refs/heads/(.-)%s*$') or head:sub(1, 7)
      end
      dir = dir:match('^(.+)/[^/]*$')
   end
end

local function add(items, bg, fg, text, bold)
   table.insert(items, { Background = { Color = bg } })
   table.insert(items, { Foreground = { Color = fg } })
   table.insert(items, { Attribute = { Intensity = bold and 'Bold' or 'Normal' } })
   table.insert(items, { Text = text })
end

---Text in a rounded pill
local function pill(items, bg, fg, text, bold)
   add(items, CLEAR, bg, nf.ple_left_half_circle_thick)
   add(items, bg, fg, text, bold)
   add(items, CLEAR, bg, nf.ple_right_half_circle_thick)
end

---@return table|nil the mode you're in: a key table, or a zoomed pane
local function current_mode(window)
   local key_table = window:active_key_table()
   if key_table then
      return MODES[key_table] or { label = key_table:gsub('_', ' '):upper(), color = ink.bright }
   end
   local tab = window:active_tab()
   for _, p in ipairs(tab and tab:panes_with_info() or {}) do
      if p.is_active and p.is_zoomed then
         return MODES.zoom
      end
   end
end

---Cursor in the mode's color, back to normal after. Only touches the overrides on a change,
---and keeps the others (F7 tab bar toggle).
local function mode_cursor(window, mode)
   local color = mode and mode.color or nil
   local id = tostring(window:window_id())
   wezterm.GLOBAL.mode_cursor = wezterm.GLOBAL.mode_cursor or {}
   if wezterm.GLOBAL.mode_cursor[id] == (color or '') then
      return
   end
   wezterm.GLOBAL.mode_cursor[id] = color or ''
   local overrides = window:get_config_overrides() or {}
   if color then
      local colors = {}
      for k, v in pairs(scheme) do
         colors[k] = v
      end
      colors.cursor_bg = color
      colors.cursor_border = color
      overrides.colors = colors
   else
      overrides.colors = nil
   end
   window:set_config_overrides(overrides)
end

M.setup = function()
   wezterm.on('update-status', function(window, pane)
      require('events.bell').clear_seen(window)

      -- left: workspace, or the mode you're in
      local mode = current_mode(window)
      -- only zoom recolors the cursor: set_config_overrides reloads the config, and a reload
      -- drops the active key table, so doing it in resize/search mode would end that mode at once
      mode_cursor(window, mode == MODES.zoom and mode or nil)
      local left = {}
      add(left, CLEAR, ink.dim, ' ')
      pill(left, mode and mode.color or ink.accent, ink.bg, ' ' .. (mode and mode.label or window:active_workspace()) .. ' ', true)
      add(left, CLEAR, ink.dim, '  ')
      window:set_left_status(wezterm.format(left))

      -- right: where you are, and the time
      local right = {}
      local cwd = pane:get_current_working_dir()
      local path = cwd and (type(cwd) == 'string' and cwd or cwd.file_path)
      if path then
         path = path:gsub('\\', '/'):gsub('^/(%a:)', '%1'):gsub('/+$', '')
         add(right, CLEAR, ink.text, nf.cod_folder .. ' ' .. (folder(cwd) or path) .. '   ')
         local ref = branch(path)
         if ref then
            add(right, CLEAR, ink.accent, nf.dev_git_branch .. ' ')
            add(right, CLEAR, ink.text, wezterm.truncate_right(ref, 28) .. '   ')
         end
      end
      local cpu, ram = sysinfo()
      for _, item in ipairs(cpu and { { 'CPU', cpu }, { 'RAM', ram } } or {}) do
         add(right, CLEAR, ink.dim, item[1] .. ' ')
         -- fixed width, so the bar doesn't jump; accent when nearly full
         add(right, CLEAR, item[2] >= 90 and ink.accent or ink.text, string.format('%3d%%   ', item[2]))
      end
      for _, b in ipairs(wezterm.battery_info()) do
         local low = b.state_of_charge <= 0.2 and b.state ~= 'Charging'
         local text = string.format('%.0f%%   ', b.state_of_charge * 100)
         add(right, CLEAR, low and ink.accent or ink.text, text)
      end
      pill(right, ink.raised, ink.bright, wezterm.strftime(' %d.%m  %H:%M '))
      add(right, CLEAR, ink.dim, ' ')

      -- middle: the cat. With many tabs open WezTerm cuts this side first, so it hides behind them
      local width = 0
      for _, item in ipairs(right) do
         width = width + (item.Text and wezterm.column_width(item.Text) or 0)
      end
      local tab = window:active_tab()
      local middle = {}
      if tab then
         local mood = { cpu = cpu, ram = ram, alert = require('events.bell').any_rang() }
         add(middle, CLEAR, ink.accent, cat(tab:get_size().cols, width, mood))
      end
      window:set_right_status(wezterm.format(middle) .. wezterm.format(right))
   end)
end

return M
