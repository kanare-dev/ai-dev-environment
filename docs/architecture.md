# Architecture

```
Ghostty
 └─ tmux -L dev (dedicated server, config/tmux/dev.conf)
     ├─ session app-93a8bf   @dev_root=/path/to/app
     │   └─ panes: tree / agent / git / shell (@dev_role)
     └─ session other-1a2b3c
```

| Path | Responsibility |
|---|---|
| `bin/dev` | CLI: argument parsing and subcommands |
| `lib/common.sh` | Project root detection, naming, session lookup, attaching |
| `lib/layout.sh` / `layouts/*.sh` | Split helpers and layout definitions |
| `lib/pane.sh` | Launches the tool for each role; falls back to a shell when it exits |
| `lib/toggle-tree.sh` | Hides and restores the file tree |
| `config/` | Tool settings used only by dev |
| `scripts/` | install / uninstall / doctor |

## Sessions

- The project root is `git rev-parse --show-toplevel`, or the directory itself outside Git. A worktree has its own root, so it gets its own session.
- Names are `<directory>-<first 6 hex digits of the path's SHA-1>`, so identically named directories do not collide.
- Reattaching matches on `@dev_root`, not on the name.
- From inside tmux, dev uses `switch-client` on the dev server, or `detach-client -E` from any other server, so sessions never nest.

## Adding a layout

Write `layouts/<name>.sh` with a `# description:` line and a `layout_create <session> <root> <width> <height>` function, then run `dev --layout <name>`.
New pane roles go in `lib/pane.sh`.
