#!/usr/bin/env bash
# install.sh が作った symlink を消し、置き換えたファイルがあれば戻す。
# パッケージと稼働中のセッションは残す。
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
target="${DEV_BIN_DIR:-$HOME/.local/bin}/dev"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/ai-dev-environment"
dry_run=""
case ${1:-} in
  --dry-run) dry_run=1 ;;
  "") ;;
  *) echo "usage: uninstall.sh [--dry-run]" >&2; exit 2 ;;
esac

run() {
  if [ -n "$dry_run" ]; then echo "[dry-run] $*"; else "$@"; fi
}

if [ -L "$target" ] && [ "$(readlink "$target")" = "$repo/bin/dev" ]; then
  run rm "$target"
  echo "${dry_run:+[予定] }削除: $target"
  if [ -f "$state_dir/restore-dev" ]; then
    backup=$(cat "$state_dir/restore-dev")
    if [ -e "$backup" ] || [ -L "$backup" ]; then
      run mv "$backup" "$target"
      run rm "$state_dir/restore-dev"
      echo "${dry_run:+[予定] }復元: $target"
    fi
  fi
else
  echo "このリポジトリの symlink ではないため何もしません: $target"
fi

echo "パッケージは残しています。不要なら brew uninstall で削除してください。"
echo "状態とバックアップ: $state_dir"
