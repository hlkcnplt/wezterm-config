local wezterm = require('wezterm')
local ink = require('colors.ink').palette

local M = {}

local SHELLS = { powershell = true, pwsh = true, cmd = true, bash = true }

---Last part of the pane's folder, `~` for home
---@return string|nil
function M.folder(cwd)
   local path = cwd and (type(cwd) == 'string' and cwd or cwd.file_path)
   if not path then
      return nil
   end
   path = path:gsub('\\', '/'):gsub('^/(%a:)', '%1'):gsub('/+$', '')
   if path:lower() == wezterm.home_dir:gsub('\\', '/'):lower() then
      return '~'
   end
   return path:match('([^/]+)$')
end

---Renamed tabs keep their name, shells show the folder, programs show their own title
local function label(tab)
   if tab.tab_title and #tab.tab_title > 0 then
      return tab.tab_title
   end
   local pane = tab.active_pane
   local proc = (pane.foreground_process_name or ''):match('([^/\\]*)$'):gsub('%.exe$', ''):lower()
   local title = pane.title:gsub('^InputSelector: ', '')
   local is_exe_title = title:lower():find('%.exe$') ~= nil
   if SHELLS[proc] and (is_exe_title or title:lower():find(proc, 1, true)) then
      return M.folder(pane.current_working_dir) or proc
   end
   if is_exe_title or title == '' then
      return proc ~= '' and proc or 'terminal'
   end
   return title
end

M.setup = function()
   wezterm.on('tabs.manual-update-tab-title', function(window, pane)
      window:perform_action(
         wezterm.action.PromptInputLine({
            description = 'Tab name:',
            action = wezterm.action_callback(function(win, _pane, line)
               if line then
                  win:active_tab():set_title(line)
               end
            end),
         }),
         pane
      )
   end)

   wezterm.on('tabs.reset-tab-title', function(window, _pane)
      window:active_tab():set_title('')
   end)

   wezterm.on('tabs.toggle-tab-bar', function(window, _pane)
      window:set_config_overrides({
         enable_tab_bar = not window:effective_config().enable_tab_bar,
      })
   end)

   wezterm.on('format-tab-title', function(tab, _tabs, _panes, _config, hover, max_width)
      local unseen = false
      for _, p in ipairs(tab.panes) do
         unseen = unseen or (not tab.is_active and p.has_unseen_output)
      end

      local bg = tab.is_active and ink.raised or 'rgba(0, 0, 0, 0)'
      local fg = tab.is_active and ink.bright or (hover and ink.text or ink.dim)
      -- a bell (Claude waiting, build done) replaces the number until you look at the tab
      local rang = not tab.is_active and require('events.bell').tab_rang(tab)
      local index = rang and wezterm.nerdfonts.md_bell_ring or tostring(tab.tab_index + 1)
      -- room for: 2 left, index, 2 gap, 2 right
      local text = wezterm.truncate_right(label(tab), math.max(1, max_width - wezterm.column_width(index) - 6))

      return {
         { Background = { Color = rang and ink.accent or bg } },
         { Foreground = { Color = rang and ink.bg or ((tab.is_active or unseen) and ink.accent or ink.dim) } },
         { Text = '  ' .. index .. '  ' },
         { Background = { Color = bg } },
         { Foreground = { Color = fg } },
         { Text = text .. (tab.active_pane.is_zoomed and ' +' or '  ') },
      }
   end)
end

return M
