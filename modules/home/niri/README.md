# niri shortcuts

Keybindings defined in [`config.kdl`](./config.kdl). **Mod = Super/Windows key.**

> Press **Mod+Shift+/** anytime for the built-in hotkey overlay.

## Apps

| Shortcut | Action |
|---|---|
| Mod+Return | Ghostty terminal |
| Mod+D | rofi app launcher |
| Alt+Tab / Alt+Shift+Tab | niri window switcher (hold Alt, Tab to cycle) |
| Alt+` | cycle windows of the same app |
| **Ctrl+Alt+V** | **clipboard history** (cliphist → rofi) |
| Mod+Q | close window |

## Focus

| Shortcut | Action |
|---|---|
| Mod+H / L (or ←/→) | focus column left / right |
| Mod+J / K (or ↓/↑) | focus window down / up in column |
| Mod+Home / End | first / last column |
| Mod+Shift+←/→ | focus monitor left / right |

## Move

| Shortcut | Action |
|---|---|
| Mod+Ctrl+H/J/K/L (or arrows) | move column / window |
| Mod+Ctrl+Home / End | move column to first / last |
| Mod+Shift+Ctrl+←/→ | move column to monitor left / right |

## Workspaces

| Shortcut | Action |
|---|---|
| Mod+1…9 | go to workspace N |
| Mod+Ctrl+1…9 | send column to workspace N |
| Mod+U / I (or PgDn/PgUp) | workspace down / up |
| Mod+Ctrl+U / I | move column to workspace down / up |
| Mod+scroll wheel | cycle workspaces |
| Mod+Shift+scroll wheel | cycle columns |

## Columns & windows

| Shortcut | Action |
|---|---|
| Mod+R | cycle preset widths (⅓, ½, ⅔) |
| Mod+Shift+R | cycle preset window heights |
| Mod+Minus / Equal | width −10% / +10% |
| Mod+Shift+Minus / Equal | height −10% / +10% |
| Mod+F | maximize column |
| Mod+Shift+F | fullscreen |
| Mod+C | center column |
| Mod+Comma / Period | merge / split window into/from column |
| Mod+BracketLeft / Right | consume-or-expel window left / right |
| Mod+W | toggle tabbed column |
| Mod+V | toggle floating |
| Mod+Shift+V | switch focus floating ↔ tiling |

## Screenshots

| Shortcut | Action |
|---|---|
| Print | select area (niri built-in UI) |
| Ctrl+Print | full screen |
| Alt+Print | focused window |

Saved to `~/Pictures/Screenshots/`.

## Media keys (work even when locked)

| Shortcut | Action |
|---|---|
| Volume up / down / mute | `wpctl` on default sink |
| Mic mute | toggle default source |
| Play / Pause / Stop / Prev / Next | `playerctl` |

## System

| Shortcut | Action |
|---|---|
| Mod+Alt+L | lock screen (hyprlock) |
| Mod+O | overview (birds-eye of all workspaces) |
| Mod+Escape | toggle keyboard-shortcuts inhibit |
| Mod+Shift+P | power off monitors |
| Mod+Shift+E | quit niri |

## Tips

- Windows open as columns in an infinite horizontal strip — scroll through them instead of squeezing everything on screen.
- To pin the monitor mode: run `niri msg outputs`, then uncomment and adjust the `output` block in `config.kdl` (Gigabyte M32U: `3840x2160@144`, scale 1.0).
