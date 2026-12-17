# Keybindings

The prefix and movement keys come from your own `~/.tmux.conf`.

## Keys added by dev

| Key | Action |
|---|---|
| `prefix b` | Hide or show the file tree |
| `prefix =` | Reset widths to tree 15% / lazygit and shell 30% |
| `prefix S` | Pick a dev session from a list |

`prefix =` replaces tmux's default "choose paste buffer" inside dev only.

## Useful standard keys

| Key | Action |
|---|---|
| `prefix d` | Detach (the session stays alive) |
| `prefix z` | Zoom or unzoom the pane |
| Mouse | Select, resize and scroll panes |

## Conflicts with Ghostty

Keys bound with Ghostty's `keybind` never reach applications inside tmux.
If you bind `ctrl+h/j/k/l` or `ctrl+x`, for example, you lose Claude Code's newline (`Ctrl+J`), kill line (`Ctrl+K`) and more.
`make doctor` lists the affected keys. Whether to remove them is up to your Ghostty config.
