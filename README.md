# ai-dev-environment

A terminal-first development environment for macOS (Apple Silicon), built around Claude Code.
Codex CLI can be used in place of Claude Code.
A single `dev` command starts, or reattaches to, an isolated tmux session for each project.

![dev running in Ghostty: file tree, Claude Code, lazygit and a shell](docs/images/screenshot.png)

```
┌─────────────┬──────────────────────┬──────────────┐
│             │                      │   lazygit    │
│  File Tree  │     Claude Code      ├──────────────┤
│  (broot)    │                      │    Shell     │
└─────────────┴──────────────────────┴──────────────┘
     15%               55%                 30%
```

## Features

- **Leaves your setup alone:** runs on a dedicated tmux server and does not rewrite your config files.
- **No nesting:** running `dev` from inside tmux switches sessions.
- **No collisions:** directories with the same name, and Git worktrees, get separate sessions.
- **Few dependencies:** the CLI is plain bash (3.2+) and tmux.
- **Tested:** integration tests run on a private tmux socket with a temporary `HOME`.

Design alternatives and the reasoning behind each choice are recorded in [docs/decisions/](docs/decisions/).

> CLI messages and code comments are currently in Japanese.

## Setup

1. Install [Homebrew](https://brew.sh).
2. Install [Claude Code](https://code.claude.com/docs/en/setup) and log in.
3. Clone this repository, review the planned changes, then install.

```sh
make install DRY_RUN=1      # preview the changes
make install                # create ~/.local/bin/dev and check dependencies
make doctor                 # check only
```

`make install` does not install packages, so it will not conflict with a setup you already manage (dotfiles, for example).
To install missing dependencies from this repository's Brewfile:

```sh
make install BREW=1              # missing entries in Brewfile
make install BREW=1 OPTIONAL=1   # plus Brewfile.optional
```

Without `BREW=1`, the only change outside the repository is the `~/.local/bin/dev` symlink.
Your existing `~/.tmux.conf` and Ghostty, Neovim, lazygit and broot settings are not modified.
Add `~/.local/bin` to your `PATH` if it is not there already.

Once running, `dev` keeps broot's state in `~/.local/state/ai-dev-environment/`.

## Usage

```sh
cd ~/repos/my-project
dev                  # start; reattaches on later runs
dev ~/repos/other    # another project
dev --agent codex    # run Codex in the middle pane
dev ls
dev attach other
dev stop other       # asks before stopping
```

Detach with `prefix d` (the prefix follows your tmux config; the default is `Ctrl-b`).
If this is your first time, read [Getting started](docs/usage.md#getting-started).
Commands and keys are listed in [docs/usage.md](docs/usage.md) and [docs/keybindings.md](docs/keybindings.md).

## Development

```sh
make test     # private socket and temporary HOME; your tmux sessions are untouched
make lint     # shellcheck (plus a formatting check if shfmt is installed)
make uninstall
```

## Documentation

- [Architecture](docs/architecture.md)
- [Design decisions](docs/decisions/)
- [Roadmap](docs/roadmap.md)

## License

[MIT](LICENSE)
