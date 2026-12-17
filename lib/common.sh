# shellcheck shell=bash
# dev CLI の共通処理。macOS 標準の bash 3.2 でも動くように書く。

DEV_SOCKET="${DEV_TMUX_SOCKET:-dev}"

die() {
  printf 'dev: %s\n' "$*" >&2
  exit 1
}

have() { command -v "$1" >/dev/null 2>&1; }

# dev 専用ソケットの tmux。ユーザーが別用途で使うサーバーには触れない。
dtmux() { tmux -u -L "$DEV_SOCKET" -f "$DEV_HOME/config/tmux/dev.conf" "$@"; }

# tmux が書式として展開する引数で、'#' をそのまま扱う
tmux_escape() { printf '%s' "${1//\#/##}"; }

# 対象ディレクトリからプロジェクトルートを決める。
# Git 管理下ならその作業ツリー（worktree ごとに別）、それ以外はディレクトリ自体。
project_root() {
  local dir="$1" top
  [ -d "$dir" ] || die "ディレクトリがありません: $dir"
  dir=$(cd -- "$dir" && pwd -P) || die "ディレクトリに入れません: $1"
  if top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) && [ -n "$top" ]; then
    printf '%s\n' "$top"
  else
    printf '%s\n' "$dir"
  fi
}

# セッション名: <ディレクトリ名>-<パスのハッシュ6桁>
session_name() {
  local root="$1" base hash
  base=${root##*/}
  [ -n "$base" ] || base=root
  # '.' と ':' は tmux のターゲット指定と衝突する。'#' は書式展開される。
  base=${base//[.:#\$=]/_}
  base=${base//[[:space:]]/_}
  hash=$(printf '%s' "$root" | shasum | cut -c1-6)
  printf '%s-%s\n' "$base" "$hash"
}

# 全 dev セッションを "名前<TAB>ルート" で出力する
list_sessions() {
  dtmux list-sessions -F "#{session_name}	#{@dev_root}" 2>/dev/null || true
}

# ルートが一致するセッション名（なければ空）
session_for_root() {
  local name root
  list_sessions | while IFS='	' read -r name root; do
    if [ "$root" = "$1" ]; then
      printf '%s\n' "$name"
      break
    fi
  done
}

# 利用者が指定した文字列（セッション名かディレクトリ名）をセッション名に解決する
resolve_session() {
  local query="$1" name root matches="" count=0
  while IFS='	' read -r name root; do
    [ -n "$name" ] || continue
    if [ "$name" = "$query" ]; then
      printf '%s\n' "$name"
      return 0
    fi
    if [ "${root##*/}" = "$query" ]; then
      matches="$matches  $name  $root
"
      count=$((count + 1))
    fi
  done <<LIST
$(list_sessions)
LIST
  case $count in
    0) die "セッションがありません: $query（dev ls で確認できます）" ;;
    1) printf '%s\n' "$matches" | awk 'NR==1 {print $1}' ;;
    *) die "同名のプロジェクトが複数あります。セッション名で指定してください:
$matches" ;;
  esac
}

# 現在の tmux クライアントが dev ソケット上にいるか
inside_dev_server() {
  [ -n "${TMUX:-}" ] || return 1
  local socket=${TMUX%%,*}
  [ "${socket##*/}" = "$DEV_SOCKET" ]
}

# セッションを画面に出す。tmux の中からでもネストしない。
goto_session() {
  local name="$1" tmux_bin
  if [ -n "${DEV_NO_ATTACH:-}" ]; then
    printf '%s\n' "$name"
  elif inside_dev_server; then
    tmux switch-client -t "=$name"
  elif [ -n "${TMUX:-}" ]; then
    # 別の tmux サーバー内: そのクライアントを dev サーバーへの接続に置き換える。
    # 元のセッションは残るので、tmux attach で戻れる。
    tmux_bin=$(command -v tmux)
    tmux detach-client -E "$(printf '%q -u -L %q attach-session -t %q' "$tmux_bin" "$DEV_SOCKET" "=$name")"
  elif [ -t 0 ] && [ -t 1 ]; then
    dtmux attach-session -t "=$name"
  else
    printf '端末ではないため接続しません。セッション: %s\n' "$name" >&2
    printf '%s\n' "$name"
  fi
}
