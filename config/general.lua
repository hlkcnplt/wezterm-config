---@type Config
return {
   -- behaviours
   automatically_reload_config = true,
   exit_behavior = 'CloseOnCleanExit', -- if the shell program exited with a successful status
   exit_behavior_messaging = 'Verbose',
   status_update_interval = 500, -- also the walking speed of the cat (utils/cat.lua)
   audible_bell = 'Disabled',
   -- OSC 9 / OSC 777 desktop notifications from programs: only when you aren't looking at that pane
   notification_handling = 'SuppressFromFocusedPane',

   -- extra QuickSelect (Alt+Shift+Space) targets, on top of the built-in hashes, URLs, IPs, numbers
   quick_select_patterns = {
      '[A-Za-z]:\\\\[^\\s:"\'<>|]+', -- Windows path: C:\Users\...
      '(?:[\\w.~-]*/)+[\\w.-]+(?::\\d+)*', -- unix-style path, with optional :line:col
      '[\\w-]+\\.[A-Za-z0-9]{1,5}(?::\\d+)+', -- file.ext:line(:col)
   },

   scrollback_lines = 20000,

   hyperlink_rules = {
      -- Matches: a URL in parens: (URL)
      {
         regex = '\\((\\w+://\\S+)\\)',
         format = '$1',
         highlight = 1,
      },
      -- Matches: a URL in brackets: [URL]
      {
         regex = '\\[(\\w+://\\S+)\\]',
         format = '$1',
         highlight = 1,
      },
      -- Matches: a URL in curly braces: {URL}
      {
         regex = '\\{(\\w+://\\S+)\\}',
         format = '$1',
         highlight = 1,
      },
      -- Matches: a URL in angle brackets: <URL>
      {
         regex = '<(\\w+://\\S+)>',
         format = '$1',
         highlight = 1,
      },
      -- Then handle URLs not wrapped in brackets
      {
         regex = '\\b\\w+://\\S+[)/a-zA-Z0-9-]+',
         format = '$0',
      },
      -- implicit mailto link
      {
         regex = '\\b\\w+@[\\w-]+(\\.[\\w-]+)+\\b',
         format = 'mailto:$0',
      },
   },
}
