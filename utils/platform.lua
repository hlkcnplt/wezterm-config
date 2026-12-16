local triple = require('wezterm').target_triple

local is_win = triple:find('windows') ~= nil

return {
   is_win = is_win,
   is_mac = triple:find('apple') ~= nil,
   -- Mac/Linux apps don't see the shell's PATH, so start claude through the login shell
   claude = is_win and { 'claude' } or { os.getenv('SHELL') or '/bin/sh', '-lic', 'exec claude' },
}
