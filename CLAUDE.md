# CLAUDE.md

This repository manages a terminal development environment built around Claude Code. The core is `bin/dev` (tmux session management).

## Commands

```sh
make test                                  # integration tests (private socket, temporary HOME)
DEV_TEST_BASH=/bin/bash ./tests/run.sh     # verify with the bash 3.2 that ships with macOS
make lint
```

## Rules

- Scripts must run on bash 3.2 (no associative arrays, no `${var,,}`).
- dev only operates on its dedicated socket, `tmux -L dev`. When trying things by hand, set `DEV_TMUX_SOCKET=<other-name>` and do not kill a running server.
- Settings outside the repository (`~/.tmux.conf`, Ghostty, nvim, etc.) belong to the user. Do not modify them.
- Paths may contain spaces, Japanese text, `#` and quotes. Pass any argument that tmux format-expands through `tmux_escape`.
- After changing a TUI setting, do not rely on the tests (which use stubs): run the real tool inside tmux and check the screen.
- The user's own package management comes first. `make install` installs nothing by default.
- When adding a dependency, update `Brewfile` (core) or `Brewfile.optional`, and `scripts/doctor.sh`.
- Write documentation in English.
- Commits follow Conventional Commits.
