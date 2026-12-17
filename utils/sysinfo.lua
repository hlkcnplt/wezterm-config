-- CPU and RAM usage, measured by one background script per WezTerm process (Windows only)
local wezterm = require('wezterm')
local platform = require('utils.platform')

local STALE = 15 -- seconds without a fresh value: hide it and start the script again
local pid = wezterm.procinfo.pid()
local out = (os.getenv('TEMP') or '.') .. '\\wezterm-sysinfo-' .. pid .. '.txt'

---@return number|nil cpu, number|nil ram percentages
return function()
   if not platform.is_win then
      return nil
   end
   local now = os.time()
   local file = io.open(out, 'r')
   if file then
      local cpu, ram, time = (file:read('*a') or ''):match('^(%d+) (%d+) (%d+)')
      file:close()
      if cpu and now - tonumber(time) < STALE then
         wezterm.GLOBAL.sysinfo_seen = now
         return tonumber(cpu), tonumber(ram)
      end
   end
   -- GLOBAL survives config reloads, so a reload doesn't start a second script
   local last = math.max(wezterm.GLOBAL.sysinfo_seen or 0, wezterm.GLOBAL.sysinfo_started or 0)
   if now - last >= STALE then
      wezterm.GLOBAL.sysinfo_started = now
      wezterm.background_child_process({
         'powershell', '-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-File',
         wezterm.config_dir .. '\\shell\\sysinfo.ps1',
         '-ParentId', tostring(pid), '-Out', out,
      })
   end
end