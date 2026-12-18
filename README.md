# WezTerm config

One config for Windows, macOS and Linux. Needs only WezTerm: the fonts are built in.

    git clone https://github.com/hlkcnplt/wezterm-config.git ~/.config/wezterm

- **Windows**: PowerShell prompt loads by itself. Optional blurred-wallpaper background:
  `powershell -File ~\.config\wezterm\shell\make-glass.ps1`
- **macOS / Linux**: uses your login shell. For the same prompt, add to the end of `~/.zshrc` or `~/.bashrc`:
  `[ "$TERM_PROGRAM" = WezTerm ] && . ~/.config/wezterm/shell/integration.sh`

## Keys (`AS` = Alt+Shift, on macOS Ctrl+Shift)

| Key | Action |
| --- | --- |
| `AS+A` / `AS+Q` | Claude in a split / new tab |
| `Shift+Enter` | New line in the Claude prompt |
| `Alt+T` (macOS `Ctrl+Shift+T`), `Ctrl+Tab`, `Alt+1..9` | New tab, next tab, go to tab |
| `AS+D` / `AS+E` | Split right / down |
| `AS+H J K L` | Move between panes |
| `AS+Z` / `AS+W` / `AS+S` | Zoom / close / swap pane |
| `AS+R` | Resize mode (`hjkl`, PageUp/PageDown = font size) |
| `AS+F` / `AS+U` | Search / pick a URL |
| `AS+Space` | Quick select: copy a hash, path or URL from the screen |
| `AS+N` / `AS+M` / `AS+Enter` | New window / minimize / fill screen |
| `F1` `F2` `F3` `F4` `F5` | Copy mode, commands, launcher, tabs, workspaces |
| `F6` / `Shift+F6` / `F7` | Rename tab / reset name / toggle tab bar |
| `F11` / `F12` | Full screen / debug |

On macOS, `Cmd+C V T W N Q` work as usual.

A tab whose program rings the bell gets a bell icon until you look at it, plus a desktop notification when WezTerm is in the background. For Claude Code, add `"preferredNotifChannel": "terminal_bell"` to `~/.claude/settings.json`.

Based on [KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config) (MIT).
