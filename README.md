# WezTerm config

One config for Windows, macOS and Linux. Needs only WezTerm: the fonts are built in.

    git clone https://github.com/hlkcnplt/wezterm-config.git ~/.config/wezterm

- **Windows**: PowerShell prompt loads by itself. Optional blurred-wallpaper background:
  `powershell -File ~\.config\wezterm\shell\make-glass.ps1`
- **macOS / Linux**: uses your login shell. For the same prompt, add to the end of `~/.zshrc` or `~/.bashrc`:
  `[ "$TERM_PROGRAM" = WezTerm ] && . ~/.config/wezterm/shell/integration.sh`

## Keys (`CS` = Ctrl+Shift)

| Key | Action |
| --- | --- |
| `CS+A` / `CS+Q` | Claude in a split / new tab |
| `Shift+Enter` | New line in the Claude prompt |
| `CS+T`, `Ctrl+Tab`, `Alt+1..9` | New tab, next tab, go to tab |
| `CS+D` / `CS+E` | Split right / down |
| `CS+H J K L` | Move between panes |
| `CS+Z` / `CS+W` / `CS+S` | Zoom / close / swap pane |
| `CS+R` | Resize mode (`hjkl`, PageUp/PageDown = font size) |
| `CS+F` / `CS+U` | Search / pick a URL |
| `CS+N` / `CS+M` / `CS+Enter` | New window / minimize / fill screen |
| `F1` `F2` `F3` `F4` `F5` | Copy mode, commands, launcher, tabs, workspaces |
| `F6` / `Shift+F6` / `F7` | Rename tab / reset name / toggle tab bar |
| `F11` / `F12` | Full screen / debug |

On macOS, `Cmd+C V T W N Q` work as usual.

Based on [KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config) (MIT).
