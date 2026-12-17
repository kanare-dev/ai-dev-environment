#!/usr/bin/env bash
# 冪等なインストール。既定でリポジトリ外に作るのは symlink ${DEV_BIN_DIR:-~/.local/bin}/dev だけ。
# パッケージは dotfiles などで管理する前提で、--brew を付けた場合だけ Brewfile の未導入分を入れる。
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
bin_dir="${DEV_BIN_DIR:-$HOME/.local/bin}"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/ai-dev-environment"
target="$bin_dir/dev"
dry_run="" optional="" brew_step="" force=""

usage() {
  echo "usage: install.sh [--dry-run] [--brew [--optional]] [--force]"
}

for arg in "$@"; do
  case $arg in
    --dry-run) dry_run=1 ;;
    --brew) brew_step=1 ;;
    --optional) optional=1 ;;
    --force) force=1 ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done

run() {
  if [ -n "$dry_run" ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

if [ -n "$optional" ] && [ -z "$brew_step" ]; then
  echo "--optional は --brew と一緒に指定してください。" >&2
  exit 2
fi

# 競合の検出はパッケージ導入より先に行い、途中で止まらないようにする
link_state=create
if [ -L "$target" ] && [ "$(readlink "$target")" = "$repo/bin/dev" ]; then
  link_state=ok
elif [ -e "$target" ] || [ -L "$target" ]; then
  if [ -z "$force" ]; then
    echo "競合: $target は既に存在します。上書きしません。" >&2
    echo "  --force を付けるとバックアップしてから置き換えます。" >&2
    exit 1
  fi
  link_state=replace
fi

if [ -n "$brew_step" ]; then
  command -v brew >/dev/null 2>&1 || { echo "Homebrew がありません: https://brew.sh" >&2; exit 1; }
  files="$repo/Brewfile"
  [ -z "$optional" ] || files="$files
$repo/Brewfile.optional"
  while IFS= read -r file; do
    if [ -n "$dry_run" ]; then
      echo "[dry-run] $(basename "$file") の未導入分:"
      brew bundle check --verbose --no-upgrade --file="$file" || true
    else
      brew bundle install --no-upgrade --file="$file"
    fi
  done <<LIST
$files
LIST
fi

case $link_state in
  ok) echo "設定済み: $target" ;;
  replace)
    backup="$state_dir/backup/dev.$(date +%Y%m%d%H%M%S).$$"
    run mkdir -p "$state_dir/backup"
    run mv "$target" "$backup"
    # uninstall.sh が復元できるように記録する
    [ -n "$dry_run" ] || printf '%s\n' "$backup" >"$state_dir/restore-dev"
    run ln -s "$repo/bin/dev" "$target"
    echo "${dry_run:+[予定] }置き換え: $target（バックアップ: $backup）"
    ;;
  create)
    run mkdir -p "$bin_dir"
    run ln -s "$repo/bin/dev" "$target"
    echo "${dry_run:+[予定] }作成: $target -> $repo/bin/dev"
    ;;
esac

case ":$PATH:" in
  *":$bin_dir:"*) ;;
  *) echo "注意: $bin_dir が PATH にありません。シェル設定に追加してください。" ;;
esac

if [ -z "$dry_run" ]; then
  echo
  "$repo/scripts/doctor.sh" || echo "注意: 不足があります。dotfiles で入れるか、make install BREW=1 を使ってください。"
fi
