# ADR 0001: A dedicated tmux server and a minimal install

Status: accepted (2026-12-17)

## Context

Users may already manage `~/.tmux.conf`, Ghostty, nvim and so on through symlinks from a separate dotfiles repository.

## Decision

- dev uses `tmux -L dev`, loading the user's tmux config and layering its own settings on top.
- Tool settings are files in this repository, passed as arguments at launch. Nothing is placed in the home directory for them.
- The only thing created outside the repository is the `~/.local/bin/dev` symlink. chezmoi is not introduced.
- The user's own package management comes first. This repository's Brewfile lists the dependencies and is used only with `make install BREW=1`. It never upgrades packages.

## Consequences

- Existing sessions and settings are not affected, and uninstalling means removing a symlink.
- No second package ledger to maintain, while a Mac without dotfiles can still be rebuilt from the README.
- Users with dotfiles should copy new dependencies into their own list.
- With a single file to place, a manager with templating is unnecessary.
- zsh, Git and Ghostty settings are out of scope. On a new Mac, the look and the prefix depend on whether dotfiles are present.
- dev sessions do not appear in a plain `tmux ls`; use `dev ls`.
