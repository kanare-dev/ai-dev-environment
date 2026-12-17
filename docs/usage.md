# Usage

## Getting started

`prefix` is tmux's leader key. Press `Ctrl-b` (or whatever your `~/.tmux.conf` sets), release it, then press the next key.

### 1. Start

```sh
cd ~/Projects/my-project
dev
```

```
┌─ tree ──────┬─ claude ─────────────┬─ git ────────┐
│ Files       │ Type requests here   │ Review diffs │
│             │ (focused at start)   ├─ shell ──────┤
│             │                      │ Run commands │
└─────────────┴──────────────────────┴──────────────┘
```

### 2. Move between panes

Click a pane, or press `prefix` then `h` `j` `k` `l` (or an arrow key).
Keystrokes go only to the focused pane.

### 3. The basic loop

1. **Ask:** type a request to Claude Code in the middle pane and press `Enter`. `Shift+Enter` inserts a newline.
2. **Read files:** in the tree, type a few letters to filter, then press `Enter` to view (`:q` then `Enter` closes). `Esc` clears the filter.
3. **Review changes:** select a file in lazygit (top right) to see its diff.
4. **Commit:** in lazygit, `Space` (stage), `c` (commit), `P` (push). Press `?` for all keys.
5. **Verify:** run tests or servers in the shell (bottom right).

### 4. Step away and come back

| Goal | Action |
|---|---|
| Detach (everything keeps running) | `prefix`, `d` |
| Return | run `dev` in the same project |
| Switch to another project | `prefix`, `S`, then pick from the list |
| Shut down | `dev stop my-project` |

### Common situations

- **Small screen:** `prefix`, `z` zooms the current pane (press again to restore).
- **A tool exited and left a shell:** restart it with `"$DEV_HOME/lib/pane.sh" tree` (`git` and `agent` work the same way).
- **A pane looks broken:** quit the tool and restart it as above.

## Commands

| Command | Description |
|---|---|
| `dev [DIR]` | Start or reattach |
| `dev --layout NAME [DIR]` | Choose a layout (new sessions only) |
| `dev --agent claude\|codex [DIR]` | Choose the agent (new sessions only). Defaults to `DEV_AGENT`, else claude |
| `dev ls` | List sessions |
| `dev attach NAME` | Attach or switch. NAME is a session name, or a directory name if unambiguous |
| `dev stop [-y] NAME` | Stop a session. Shows running processes and asks first |
| `dev layout list` / `dev doctor` / `dev version` | |

Running `dev` inside another tmux moves that client to the dev server. The original session stays alive; return to it with `tmux attach` after detaching.

## Agents

There is one session per project. To switch agents after starting, quit the current one and run `codex` or `claude` in that shell, or `dev stop` the session and start it again with `dev --agent`.
Codex must be installed and logged in separately.

## File tree

- Type to filter. `Enter` moves into a directory, or opens a text file in a popup (`:q` closes it).
- `Ctrl-e` opens a file for editing. Changes made outside the tree appear automatically (shown by 👁).
- The mouse only selects the pane; operate the tree with the keyboard.
- broot cannot expand and collapse directories the way an IDE does. If you want that, use neo-tree (requires the neo-tree plugin in Neovim):

```sh
DEV_TREE=neotree dev
```

This takes effect when the session is created.

## Stopping sessions

```sh
dev ls                       # find the name
dev stop <name>              # asks first (-y skips the question)
tmux -L dev kill-server      # stop every dev session (your regular tmux is unaffected)
```

Stopping a session ends the processes in it. Project files are not touched, and a Claude Code conversation can be resumed with `claude --continue`.

## Applying config changes

For tmux settings, run `tmux -L dev source-file config/tmux/dev.conf`.
Settings for a tool in a pane apply when you restart that tool.

## Troubleshooting

Run `make doctor` to check dependencies and conflicts.
