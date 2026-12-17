# shellcheck shell=bash
# layouts/*.sh から使うヘルパー。レイアウト定義は layout_create() を実装する。

PANE_SH_NAME=lib/pane.sh

# new_session <name> <root> <width> <height> <role>  -> 最初のペイン ID
new_session() {
  dtmux new-session -d -P -F '#{pane_id}' \
    -s "$1" -c "$(tmux_escape "$2")" -x "$3" -y "$4" \
    -e "DEV_TREE=${DEV_TREE:-broot}" \
    -e "DEV_AGENT=$DEV_AGENT" \
    "$DEV_HOME/$PANE_SH_NAME" "$5"
}

# split <target-pane> <-h|-v> <percent> <root> <role>  -> 新しいペイン ID
split() {
  dtmux split-window -d -P -F '#{pane_id}' \
    -t "$1" "$2" -l "$3%" -c "$(tmux_escape "$4")" \
    "$DEV_HOME/$PANE_SH_NAME" "$5"
}

# set_role <pane> <role>
set_role() { dtmux set-option -p -t "$1" @dev_role "$2"; }
