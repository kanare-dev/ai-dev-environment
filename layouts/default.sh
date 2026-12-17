# shellcheck shell=bash
# description: File Tree (20%) / Claude Code (55%) / lazygit + Shell (25%)

# layout_create <session> <root> <width> <height>
layout_create() {
  local session="$1" root="$2" tree claude git shell
  tree=$(new_session "$session" "$root" "$3" "$4" tree) || return 1
  claude=$(split "$tree" -h 80 "$root" claude) || return 1
  git=$(split "$claude" -h 31 "$root" git) || return 1 # 80% の 31% ≒ 25%
  shell=$(split "$git" -v 50 "$root" shell) || return 1

  set_role "$tree" tree
  set_role "$claude" claude
  set_role "$git" git
  set_role "$shell" shell
  dtmux select-pane -t "$claude"
}
