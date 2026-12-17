#!/usr/bin/env bash
# ファイルツリーのペインを隠す／戻す。プロセスは動き続ける。
# usage: toggle-tree.sh <window-id>
set -eu
window="$1"

tree=$(tmux list-panes -t "$window" -F '#{pane_id} #{@dev_role}' | awk '$2 == "tree" {print $1; exit}')
if [ -n "$tree" ]; then
  hidden=$(tmux break-pane -d -P -F '#{window_id}' -s "$tree" -n tree-hidden)
  tmux set-option -w -t "$window" @dev_hidden_tree "$tree"
  tmux set-option -w -t "$hidden" automatic-rename off
else
  tree=$(tmux show-option -wqv -t "$window" @dev_hidden_tree)
  [ -n "$tree" ] || exit 0
  first=$(tmux list-panes -t "$window" -F '#{pane_id}' | head -n 1)
  tmux join-pane -d -h -b -f -l 20% -s "$tree" -t "$first"
  tmux set-option -wu -t "$window" @dev_hidden_tree
fi
