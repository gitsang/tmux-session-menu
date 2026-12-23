# tmux-session-menu

Click the session name at the left end of the tmux status line to open a pull-up
menu (`display-menu`) above the status bar and switch sessions with the mouse or
the keyboard.

![demo](docs/demo.gif)

- Click the session name once → the menu opens (no need to keep the button held)
- Move the mouse out of the menu → it stays open
- Click an item / press its number key / `↑` `↓` + `Enter` → switch session
- Click outside the menu (including the session name again) → close
- `q` / `Esc` → close

## Requirements

- tmux **>= 3.8**
  (3.8 fixed the menu bug where the menu closed as soon as the pointer left it;
  on 3.5 ~ 3.7 the menu would vanish on mouse-out)
- bash

## Install (TPM)

In `~/.tmux.conf`:

```tmux
set -g @plugin 'gitsang/tmux-session-menu'
run '~/.tmux/plugins/tpm/tpm'
```

Then `prefix + I` to install, `prefix + U` to update.

## Options

```tmux
set -g @session-menu-key         'MouseUp1StatusLeft'  # trigger key (root table, no prefix)
set -g @session-menu-title       ' sessions '           # menu title
set -g @session-menu-x           '0'                    # x position: column / C / R / M
set -g @session-menu-y           'S'                    # y position: row / S = above status line / C / M
set -g @session-menu-marker      '* '                   # prefix for the current session
set -g @session-menu-indent      '  '                   # prefix for other sessions (same width as marker)
set -g @session-menu-number-keys '1 2 3 4 5 6 7 8 9 0'  # number shortcuts; empty string disables them
```

### Why `MouseUp1StatusLeft` and not `MouseDown1StatusLeft`

The default trigger is the mouse **release** on the left part of the status
line. If the menu were opened on button press, the release of that very click
would arrive as "release outside the menu" and close it immediately — the menu
would only be usable by holding the button and dragging to an item.

## Notes

- **ASCII markers only** (default `* `): some terminals render ambiguous-width
  characters such as `●` as 2 columns while tmux counts them as 1, which shifts
  the name column and the shortcut column out of alignment.
- **Menu ownership**: since tmux 3.8 menus belong to a window, so the script
  passes both `-c <client_tty>` and `-t <pane>`; otherwise the menu can end up
  on another session's window and be invisible.
- **Socket**: the script connects back with `-S #{socket_path}`, so it also works
  on non-default sockets (`tmux -L ...`).
- tmux 3.8 removed the command prompt's completion candidate menu (the
  "pull-up box" for Tab completion, now inline candidates). That is unrelated to
  this plugin — `display-menu` itself is still available and is what this plugin
  uses.

## Files

- `tmux-session-menu.tmux` — plugin entry: reads options and binds the key
- `scripts/session-menu.sh` — builds the items and calls `tmux display-menu`
- `docs/demo.gif`, `docs/demo.png` — demo recording
