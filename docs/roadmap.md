# Roadmap

## Phase 1 (done)

The dev CLI, the default layout, install / uninstall / doctor, tests and documentation.

## Phase 2

- More layouts (frontend / infrastructure / multi-agent) and switching while running
- Per-project settings
- Project picker with fzf
- A self-contained configuration for the neo-tree option
- shfmt formatting check in CI
- English CLI messages and code comments

## Phase 3: multiple agents (policy only)

- Leave worktree creation and cleanup to Claude Code's `claude --worktree <name>` (`.claude/worktrees/<name>/`) instead of reimplementing it.
- Keep "one working tree = one session". `dev <repo>/.claude/worktrees/<name>` opens an environment for that worktree.
- Prefer native features first: subagent worktree isolation, background sessions, agent teams.
- `claude --worktree --tmux` creates its own tmux session; using it together with dev is untested.
- Copy untracked files such as `.env` with `.worktreeinclude`. Note that they are lost when the worktree is removed.
- Separate dev server ports per worktree with environment variables such as `PORT`. Shared resources such as databases and cloud services are not isolated automatically.
- Review each session's changes in lazygit; merging is done by a person.

Reference: https://code.claude.com/docs/en/worktrees
