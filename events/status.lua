-- tmux-style bottom bar:  [workspace/mode]  tabs ...   cat   folder  branch  cpu  ram  battery  [time]
local wezterm = require('wezterm')
local ink = require('colors.ink').palette
local folder = require('events.tabs').folder
local sysinfo = require('utils.sysinfo')
local cat = require('utils.cat')

local nf = wezterm.nerdfonts
local CLEAR = 'rgba(0, 0, 0, 0)'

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

M.setup = function()
   wezterm.on('update-status', function(window, pane)
      require('events.bell').clear_seen(window)

      -- left: workspace, or the active mode
      local mode = window:active_key_table()
      local name = mode and mode:gsub('_', ' '):upper() or window:active_workspace()
      local left = {}
      add(left, mode and ink.bright or ink.accent, ink.bg, '  ' .. name .. '  ', true)
      add(left, CLEAR, ink.dim, ' ')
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
      add(right, ink.raised, ink.bright, wezterm.strftime('  %d.%m  %H:%M  '))

      -- middle: the cat. With many tabs open WezTerm cuts this side first, so it hides behind them
      local width = 0
      for _, item in ipairs(right) do
         width = width + (item.Text and wezterm.column_width(item.Text) or 0)
      end
      local tab = window:active_tab()
      local middle = {}
      if tab then
         add(middle, CLEAR, ink.accent, cat(tab:get_size().cols, width))
      end
      window:set_right_status(wezterm.format(middle) .. wezterm.format(right))
   end)
end

return M
