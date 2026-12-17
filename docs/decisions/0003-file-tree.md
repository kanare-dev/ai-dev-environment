# ADR 0003: broot is the default file tree

Status: accepted (2026-12-17), to be revisited after real use.

broot 1.62.0 and neo-tree were checked for rendering in a narrow pane. yazi was judged from its features.

| Criterion | broot | neo-tree | yazi |
|---|---|---|---|
| Persistent tree | Yes (trimmed to fit) | Yes | Columns, not a tree |
| Expand and collapse | No (navigate and filter) | Yes | - |
| Git status | Yes (`-g`) | Yes | Plugin |
| Follows external changes | `:toggle_watch` (verified) | libuv watcher (configured, not verified) | Yes |
| Extra setup | None | Neovim plugin | - |

neo-tree is the better fit if expanding and collapsing matters. The default is broot because it works on its own; set `DEV_TREE=neotree` to switch.

## broot notes

- Inside tmux the keyboard enhancement query can fail and stop broot from starting, hence `enable_kitty_keyboard: false`.
- `capture_mouse: false` leaves the mouse to tmux.
- To avoid the shell function install prompt, broot gets a private `BROOT_CONFIG_DIR` containing `launcher/refused`.
