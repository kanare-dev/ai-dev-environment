# ADR 0002: Layouts are bash files that issue tmux commands

Status: accepted (2026-12-17)

## Options

| Option | Pros | Cons |
|---|---|---|
| tmuxinator | Declarative YAML | Needs Ruby. Proportional splits require a layout string or extra commands |
| tmuxp | YAML / JSON | Needs Python. Same limitation |
| bash + tmux | No extra dependency. `split-window -l %` sets proportions directly | Not declarative |

## Decision

Write the tmux splits in `layouts/*.sh`. Do not invent a new config format.
Revisit tmuxp if more layouts lead to noticeable duplication.
