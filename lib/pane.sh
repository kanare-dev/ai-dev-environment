#!/usr/bin/env bash
# ペインで役割ごとのツールを起動する。終了後はシェルに落ちるのでペインは消えない。
set -u

role="${1:-shell}"
DEV_HOME="${DEV_HOME:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)}"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/ai-dev-environment"
shell="${SHELL:-/bin/zsh}"

missing() {
  printf '%s が見つかりません。make doctor で確認してください。\n' "$1"
}

run_tree() {
  if [ "${DEV_TREE:-broot}" = neotree ]; then
    command -v nvim >/dev/null 2>&1 || { missing nvim; return; }
    nvim +'Neotree position=current'
    return
  fi
  command -v broot >/dev/null 2>&1 || { missing broot; return; }
  # 専用の設定ディレクトリを使う。refused を置くと broot はシェル関数の
  # インストール確認を出さない（ユーザーのシェル設定を書き換えさせない）。
  mkdir -p "$state_dir/broot/launcher"
  : >"$state_dir/broot/launcher/refused"
  BROOT_CONFIG_DIR="$state_dir/broot" broot --conf "$DEV_HOME/config/broot/conf.hjson" \
    -ghT -c ':toggle_watch'
}

run_git() {
  command -v lazygit >/dev/null 2>&1 || { missing lazygit; return; }
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo 'Git リポジトリではないため lazygit は起動しません。git init 後に lazygit を実行してください。'
    return
  fi
  if command -v delta >/dev/null 2>&1; then
    lazygit --use-config-file="$DEV_HOME/config/lazygit/config.yml"
  else
    lazygit
  fi
}

case $role in
  tree) run_tree ;;
  git) run_git ;;
  agent)
    agent=${DEV_AGENT:-claude}
    if command -v "$agent" >/dev/null 2>&1; then "$agent"; else missing "$agent"; fi
    ;;
  shell) ;;
  *) echo "不明なペインの役割です: $role" ;;
esac

exec "$shell" -l
