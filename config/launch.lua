local platform = require('utils.platform')

local options = {
   launch_menu = { { label = 'Claude Code', args = platform.claude } },
   wsl_domains = {},
}

-- Mac/Linux: no default_prog, so WezTerm starts your login shell (zsh, bash, fish, ...)
if platform.is_win then
   options.default_prog = {
      'powershell',
      '-NoLogo',
      '-NoExit',
      '-File',
      require('wezterm').config_dir .. '\\shell\\integration.ps1',
   }
   table.insert(options.launch_menu, { label = 'PowerShell', args = { 'powershell' } })
   table.insert(options.launch_menu, { label = 'Command Prompt', args = { 'cmd' } })
   table.insert(options.launch_menu, {
      label = 'Git Bash',
      args = { 'C:\\Program Files\\Git\\bin\\bash.exe', '-l' },
   })
end

return options
