local wezterm = require('wezterm')
local platform = require('utils.platform')
local act = wezterm.action

-- Layout rules (US + Turkish Q):
--   * No CTRL|ALT: Windows treats it as AltGr, which Turkish Q needs for [ ] \ { } @ etc.
--   * No punctuation keys and no `i`: they differ between the two layouts.
--   * No ALT+letter / ALT+arrow: Claude Code uses them (ALT+V paste image, ALT+P model, ...).
local CS = 'CTRL|SHIFT'

local claude_cmd = { args = platform.claude, domain = 'CurrentPaneDomain' }

---Scroll the terminal, or pass the key on to full-screen programs (vim, less, Claude fullscreen)
local function page_key(key, amount)
   return wezterm.action_callback(function(window, pane)
      if pane:is_alt_screen_active() then
         window:perform_action(act.SendKey({ key = key }), pane)
      else
         window:perform_action(act.ScrollByPage(amount), pane)
      end
   end)
end

---@type Key[]
local keys = {
   -- misc --
   { key = 'F1',  mods = 'NONE', action = act.ActivateCopyMode },
   { key = 'F2',  mods = 'NONE', action = act.ActivateCommandPalette },
   { key = 'F3',  mods = 'NONE', action = act.ShowLauncher },
   { key = 'F4',  mods = 'NONE', action = act.ShowLauncherArgs({ flags = 'FUZZY|TABS' }) },
   { key = 'F5',  mods = 'NONE', action = act.ShowLauncherArgs({ flags = 'FUZZY|WORKSPACES' }) },
   { key = 'F11', mods = 'NONE', action = act.ToggleFullScreen },
   { key = 'F12', mods = 'NONE', action = act.ShowDebugOverlay },
   { key = 'f',   mods = CS,     action = act.Search({ CaseInSensitiveString = '' }) },
   {
      key = 'u',
      mods = CS,
      action = act.QuickSelectArgs({
         label = 'open url',
         patterns = {
            '\\((https?://\\S+)\\)',
            '\\[(https?://\\S+)\\]',
            '\\{(https?://\\S+)\\}',
            '<(https?://\\S+)>',
            '\\bhttps?://\\S+[)/a-zA-Z0-9-]+'
         },
         action = wezterm.action_callback(function(window, pane)
            local url = window:get_selection_text_for_pane(pane)
            wezterm.log_info('opening: ' .. url)
            wezterm.open_with(url)
         end),
      }),
   },

   -- claude --
   { key = 'a',     mods = CS,      action = act.SplitHorizontal(claude_cmd) },
   { key = 'q',     mods = CS,      action = act.SpawnCommandInNewTab(claude_cmd) },
   -- ESC+CR: new line in the prompt instead of submitting
   { key = 'Enter', mods = 'SHIFT', action = act.SendString('\x1b\r') },

   -- copy/paste --
   { key = 'c', mods = CS,     action = act.CopyTo('Clipboard') },
   { key = 'v', mods = CS,     action = act.PasteFrom('Clipboard') },
   { key = 'v', mods = 'CTRL', action = act.PasteFrom('Clipboard') },
   {
      -- copy when text is selected, otherwise interrupt as usual
      key = 'c',
      mods = 'CTRL',
      action = wezterm.action_callback(function(window, pane)
         if window:get_selection_text_for_pane(pane) ~= '' then
            window:perform_action(act.CopyTo('Clipboard'), pane)
            window:perform_action(act.ClearSelection, pane)
         else
            window:perform_action(act.SendKey({ key = 'c', mods = 'CTRL' }), pane)
         end
      end),
   },

   -- tabs --
   { key = 't',        mods = CS,     action = act.SpawnTab('CurrentPaneDomain') },
   { key = 'Tab',      mods = 'CTRL', action = act.ActivateTabRelative(1) },
   { key = 'Tab',      mods = CS,     action = act.ActivateTabRelative(-1) },
   { key = 'PageUp',   mods = CS,     action = act.MoveTabRelative(-1) },
   { key = 'PageDown', mods = CS,     action = act.MoveTabRelative(1) },
   { key = 'F6',       mods = 'NONE', action = act.EmitEvent('tabs.manual-update-tab-title') },
   { key = 'F6',       mods = 'SHIFT', action = act.EmitEvent('tabs.reset-tab-title') },
   { key = 'F7',       mods = 'NONE', action = act.EmitEvent('tabs.toggle-tab-bar') },

   -- window --
   { key = 'n', mods = CS, action = act.SpawnWindow },
   { key = 'm', mods = CS, action = act.Hide },
   {
      key = 'Enter',
      mods = CS,
      action = wezterm.action_callback(function(window, _pane)
         require('utils.fill-screen')(window)
      end)
   },

   -- panes --
   { key = 'd',          mods = CS, action = act.SplitHorizontal({ domain = 'CurrentPaneDomain' }) },
   { key = 'e',          mods = CS, action = act.SplitVertical({ domain = 'CurrentPaneDomain' }) },
   { key = 'z',          mods = CS, action = act.TogglePaneZoomState },
   { key = 'w',          mods = CS, action = act.CloseCurrentPane({ confirm = true }) },
   { key = 'k', mods = CS, action = act.ActivatePaneDirection('Up') },
   { key = 'j', mods = CS, action = act.ActivatePaneDirection('Down') },
   { key = 'h', mods = CS, action = act.ActivatePaneDirection('Left') },
   { key = 'l', mods = CS, action = act.ActivatePaneDirection('Right') },
   {
      key = 's',
      mods = CS,
      action = act.PaneSelect({ alphabet = '1234567890', mode = 'SwapWithActiveKeepFocus' }),
   },

   -- scroll --
   { key = 'PageUp',   mods = 'NONE',  action = page_key('PageUp', -0.75) },
   { key = 'PageDown', mods = 'NONE',  action = page_key('PageDown', 0.75) },
   { key = 'Home',     mods = CS,      action = act.ScrollToTop },
   { key = 'End',      mods = CS,      action = act.ScrollToBottom },

   -- font size (also CTRL + mouse wheel) --
   { key = '0', mods = 'CTRL', action = act.ResetFontSize },

   -- resize mode: hjkl = pane size, PageUp/PageDown = font size --
   {
      key = 'r',
      mods = CS,
      action = act.ActivateKeyTable({
         name = 'resize',
         one_shot = false,
         timeout_milliseconds = 2000,
      }),
   },
}

-- ALT+1..9: jump to tab
for i = 1, 9 do
   table.insert(keys, { key = tostring(i), mods = 'ALT', action = act.ActivateTab(i - 1) })
end

-- Mac: the usual CMD shortcuts
if platform.is_mac then
   for key, action in pairs({
      c = act.CopyTo('Clipboard'),
      v = act.PasteFrom('Clipboard'),
      t = act.SpawnTab('CurrentPaneDomain'),
      w = act.CloseCurrentPane({ confirm = true }),
      n = act.SpawnWindow,
      q = act.QuitApplication,
   }) do
      table.insert(keys, { key = key, mods = 'CMD', action = action })
   end
end

---@type table<string, Key[]>
local key_tables = {
   resize = {
      { key = 'k',        action = act.AdjustPaneSize({ 'Up', 2 }) },
      { key = 'j',        action = act.AdjustPaneSize({ 'Down', 2 }) },
      { key = 'h',        action = act.AdjustPaneSize({ 'Left', 2 }) },
      { key = 'l',        action = act.AdjustPaneSize({ 'Right', 2 }) },
      { key = 'PageUp',     action = act.IncreaseFontSize },
      { key = 'PageDown',   action = act.DecreaseFontSize },
      { key = 'Escape',     action = 'PopKeyTable' },
      { key = 'Enter',      action = 'PopKeyTable' },
   },
}

---@type MouseBinding[]
local mouse_bindings = {
   -- Ctrl-click will open the link under the mouse cursor
   {
      event = { Up = { streak = 1, button = 'Left' } },
      mods = 'CTRL',
      action = act.OpenLinkAtMouseCursor,
   },
   {
      event = { Down = { streak = 1, button = { WheelUp = 1 } } },
      mods = 'CTRL',
      action = act.IncreaseFontSize,
   },
   {
      event = { Down = { streak = 1, button = { WheelDown = 1 } } },
      mods = 'CTRL',
      action = act.DecreaseFontSize,
   },
}

---@type Config
return {
   disable_default_key_bindings = true,
   keys = keys,
   key_tables = key_tables,
   mouse_bindings = mouse_bindings,
}
