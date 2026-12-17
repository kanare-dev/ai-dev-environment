# shellcheck shell=bash
# description: File Tree (15%) / Agent (55%) / lazygit + Shell (30%)

# layout_create <session> <root> <width> <height>
layout_create() {
  local session="$1" root="$2" tree agent git shell
  tree=$(new_session "$session" "$root" "$3" "$4" tree) || return 1
  agent=$(split "$tree" -h 85 "$root" agent) || return 1
  git=$(split "$agent" -h 35 "$root" git) || return 1 # 85% の 35% ≒ 30%
  shell=$(split "$git" -v 50 "$root" shell) || return 1

  set_role "$tree" tree
  set_role "$agent" agent
  dtmux set-option -p -t "$agent" @dev_label "$DEV_AGENT"
  set_role "$git" git
  set_role "$shell" shell
  dtmux select-pane -t "$agent"
}
