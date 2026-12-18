local wezterm = require('wezterm')
local ink = require('colors.ink').palette

local M = {}

local SHELLS = { powershell = true, pwsh = true, cmd = true, bash = true }
local CLEAR = 'rgba(0, 0, 0, 0)'
local nf = wezterm.nerdfonts
local LEFT_CAP = nf.ple_left_half_circle_thick
local RIGHT_CAP = nf.ple_right_half_circle_thick

-- tab icon by the program running in it (Nerd Font names, built into WezTerm)
local ICONS = {
   claude = 'md_creation',
   powershell = 'md_powershell',
   pwsh = 'md_powershell',
   cmd = 'cod_terminal_cmd',
   bash = 'cod_terminal_bash',
   zsh = 'cod_terminal_bash',
   fish = 'cod_terminal_bash',
   wsl = 'cod_terminal_linux',
   git = 'dev_git',
   lazygit = 'dev_git',
   gh = 'cod_github',
   node = 'dev_nodejs_small',
   npm = 'dev_npm',
   pnpm = 'dev_npm',
   bun = 'dev_nodejs_small',
   deno = 'dev_nodejs_small',
   python = 'dev_python',
   python3 = 'dev_python',
   py = 'dev_python',
   uv = 'dev_python',
   ssh = 'md_server_network',
   docker = 'linux_docker',
   kubectl = 'md_kubernetes',
   cargo = 'dev_rust',
   go = 'seti_go',
   dotnet = 'md_language_csharp',
   java = 'dev_java',
   nvim = 'custom_vim',
   vim = 'custom_vim',
}

---@return string the process name without folder and .exe, lowercase
local function process(pane)
   return (pane.foreground_process_name or ''):match('([^/\\]*)$'):gsub('%.exe$', ''):lower()
end

local function icon(pane)
   return nf[ICONS[process(pane)] or 'cod_terminal'] or nf.cod_terminal
end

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
   local proc = process(pane)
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

   -- active tab: a rounded pill. A tab that rang the bell: its number becomes a bell
   -- in a small accent pill until you look at it
   wezterm.on('format-tab-title', function(tab, _tabs, _panes, _config, hover, max_width)
      local unseen = false
      for _, p in ipairs(tab.panes) do
         unseen = unseen or (not tab.is_active and p.has_unseen_output)
      end
      local rang = not tab.is_active and require('events.bell').tab_rang(tab)

      local bg = tab.is_active and ink.raised or CLEAR
      local fg = tab.is_active and ink.bright or (hover and ink.text or ink.dim)
      local mark = rang and nf.md_bell_ring or tostring(tab.tab_index + 1)
      local glyph = icon(tab.active_pane)
      local zoom = tab.active_pane.is_zoomed and ' +' or ''
      -- room for: cap, space, mark, 2 gap, icon, space, ..., zoom, space, cap
      local used = 8 + wezterm.column_width(mark) + #zoom
      local text = wezterm.truncate_right(label(tab), math.max(1, max_width - used))

      local items = {}
      local function push(b, f, t)
         table.insert(items, { Background = { Color = b } })
         table.insert(items, { Foreground = { Color = f } })
         table.insert(items, { Text = t })
      end

      if rang then
         push(CLEAR, ink.accent, LEFT_CAP)
         push(ink.accent, ink.bg, mark)
         push(CLEAR, ink.accent, RIGHT_CAP .. '  ') -- same width as the number
      else
         push(CLEAR, bg == CLEAR and CLEAR or bg, bg == CLEAR and ' ' or LEFT_CAP)
         push(bg, (tab.is_active or unseen) and ink.accent or ink.dim, ' ' .. mark .. '  ')
      end
      push(bg, tab.is_active and ink.accent or fg, glyph .. ' ')
      push(bg, fg, text .. zoom .. ' ')
      push(CLEAR, bg == CLEAR and CLEAR or bg, bg == CLEAR and ' ' or RIGHT_CAP)
      return items
   end)
end

return M
