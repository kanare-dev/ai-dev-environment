#!/usr/bin/env bash
# shellcheck disable=SC2016
# 専用の tmux ソケットと一時 HOME を使う結合テスト。既存のセッションには触れない。
# DEV_TEST_BASH=/bin/bash で dev を実行する bash を指定できる。
set -u

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/dev-test.XXXXXX")
# bash -c の $0 などは子シェルで展開させる
tmp=$(cd "$tmp" && pwd -P)
sock="devtest-$$"
outer="devtest-outer-$$"
harness="devtest-harness-$$"
tmux_bin=$(command -v tmux) || { echo "tmux がありません"; exit 1; }
test_bash=${DEV_TEST_BASH:-bash}

mkdir -p "$tmp/home" "$tmp/stub"
# 実際の Claude Code や TUI を起動しないためのスタブ
for cmd in claude codex broot lazygit nvim; do
  printf '#!/bin/sh\nexec sleep 600\n' >"$tmp/stub/$cmd"
  chmod +x "$tmp/stub/$cmd"
done

export HOME="$tmp/home" XDG_STATE_HOME="$tmp/state" SHELL=/bin/sh
export DEV_TMUX_SOCKET="$sock" DEV_SKIP_USER_CONF=1
export PATH="$tmp/stub:$PATH"
unset TMUX TMUX_PANE

cleanup() {
  for s in "$sock" "$outer" "$harness"; do "$tmux_bin" -L "$s" kill-server 2>/dev/null; done
  rm -rf "$tmp"
}
trap cleanup EXIT

fails=0
check() { # check <説明> <コマンド...>
  local desc=$1
  shift
  if "$@" >/dev/null 2>&1; then
    echo "ok   $desc"
  else
    echo "FAIL $desc"
    fails=$((fails + 1))
  fi
}
eq() { [ "$1" = "$2" ] || { echo "  expected: $2 / actual: $1" >&2; return 1; }; }
dev() { DEV_NO_ATTACH=1 "$test_bash" "$repo/bin/dev" "$@"; }
t() { "$tmux_bin" -u -L "$sock" "$@"; }
count() { t list-sessions 2>/dev/null | wc -l | tr -d ' '; }
opt() { t show-option -qv -t "=$1:" "$2"; }
wait_for() { # wait_for <コマンド...>（最大5秒）
  local i=0
  until "$@" >/dev/null 2>&1; do
    i=$((i + 1))
    [ $i -lt 50 ] || return 1
    sleep 0.1
  done
}

repo1="$tmp/a/app"
repo2="$tmp/b/app"
spaced="$tmp/空白 と 日本語 #{x}'q"
plain="$tmp/plain.dir"
mkdir -p "$repo1/src" "$repo2" "$spaced" "$plain"
git -C "$repo1" init -q
git -C "$repo1" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false commit -q --allow-empty -m init
git -C "$repo2" init -q

s1=$(dev "$repo1")
check "新規起動: 4ペイン" eq "$(t list-panes -s -t "=$s1" | wc -l | tr -d ' ')" 4
check "全ペインがプロジェクトルート" eq "$(t list-panes -s -t "=$s1" -F '#{pane_current_path}' | sort -u)" "$repo1"
check "役割が揃っている" eq "$(t list-panes -s -t "=$s1" -F '#{@dev_role}' | tr '\n' ' ')" "tree agent git shell "
check "エージェントのペインにフォーカス" eq "$(t display-message -p -t "=$s1:" '#{@dev_role}')" agent
widths=$(t list-panes -t "=$s1:" -F '#{@dev_role} #{pane_width}')
check "幅の比率 約15/55/30" awk -v W=200 '
  $1=="tree"   { if ($2<W*0.13 || $2>W*0.17) bad=1 }
  $1=="agent"  { if ($2<W*0.52 || $2>W*0.58) bad=1 }
  $1=="git"    { if ($2<W*0.27 || $2>W*0.33) bad=1 }
  END { exit bad }' <<<"$widths"

check "DEV_TREE はセッションごとに渡る" eq "$(t show-environment -t "=$s1" DEV_TREE)" DEV_TREE=broot
check "再実行で同じセッション" eq "$(dev "$repo1")" "$s1"
check "サブディレクトリはリポジトリルート扱い" eq "$(dev "$repo1/src")" "$s1"
check "セッションは増えない" eq "$(count)" 1

s2=$(dev "$repo2")
check "同名ディレクトリは別セッション" test "$s1" != "$s2"
check "同名指定の attach は曖昧エラー" bash -c '! DEV_NO_ATTACH=1 "$0" "$1" attach app' "$test_bash" "$repo/bin/dev"
check "セッション名で attach" eq "$(dev attach "$s2")" "$s2"

s3=$(dev "$spaced")
check "空白・日本語・記号を含むパス" eq "$(opt "$s3" @dev_root)" "$spaced"
check "そのペインの作業ディレクトリ" eq "$(t list-panes -s -t "=$s3" -F '#{pane_current_path}' | sort -u)" "$spaced"
check "そのパスへの再接続" eq "$(dev "$spaced")" "$s3"

s4=$(dev "$plain")
check "Git 管理外のディレクトリ" eq "$(opt "$s4" @dev_root)" "$plain"

git -C "$repo1" worktree add -q "$tmp/wt" -b feature
s5=$(dev "$tmp/wt")
check "worktree は別セッション" test "$s5" != "$s1"
check "worktree のルート" eq "$(opt "$s5" @dev_root)" "$tmp/wt"

check "ls に一覧が出る" bash -c 'DEV_NO_ATTACH=1 "$0" "$1" ls | grep -q "$2"' "$test_bash" "$repo/bin/dev" "$s4"
check "存在しないディレクトリは失敗" bash -c '! "$0" "$1" /no/such/dir' "$test_bash" "$repo/bin/dev"
check "存在しないレイアウトは失敗" bash -c 'mkdir "$2/nl" && ! "$0" "$1" --layout nope "$2/nl"' "$test_bash" "$repo/bin/dev" "$tmp"
check "非対話の stop は -y なしで中止" bash -c '! "$0" "$1" stop "$2" </dev/null' "$test_bash" "$repo/bin/dev" "$s4"
check "中止後もセッションは残る" t has-session -t "=$s4"
dev stop -y "$s4" >/dev/null
check "stop -y で終了" bash -c '! "$0" -L "$1" has-session -t "=$2"' "$tmux_bin" "$sock" "$s4"

# エージェントの選択
mkdir -p "$tmp/cx" "$tmp/cx2"
c1=$(dev --agent codex "$tmp/cx")
check "--agent codex で codex を選ぶ" eq "$(opt "$c1" @dev_agent) $(t show-environment -t "=$c1" DEV_AGENT)" "codex DEV_AGENT=codex"
check "既定は claude" eq "$(opt "$s1" @dev_agent)" claude
c2=$(DEV_AGENT=codex dev "$tmp/cx2")
check "DEV_AGENT でも指定できる" eq "$(opt "$c2" @dev_agent)" codex
check "既存セッションは作り直さない" eq "$(dev --agent codex "$repo1" 2>/dev/null)" "$s1"
check "不明なエージェントは失敗" bash -c '! "$0" "$1" --agent nope "$2"' "$test_bash" "$repo/bin/dev" "$tmp/cx"

# ツリーの表示切り替え
win=$(t display-message -p -t "=$s1:" '#{window_id}')
t run-shell -t "=$s1:" "\"$repo/lib/toggle-tree.sh\" $win"
check "ツリーを隠す" eq "$(t list-panes -t "$win" | wc -l | tr -d ' ')" 3
t run-shell -t "=$s1:" "\"$repo/lib/toggle-tree.sh\" $win"
check "ツリーを戻す" eq "$(t list-panes -t "$win" -F '#{@dev_role}' | head -n 1)" tree

# tmux 内からの実行。harness が端末の役を持ち、その中で別サーバー outer に接続する。
h() { "$tmux_bin" -L "$harness" -f /dev/null "$@"; }
o() { "$tmux_bin" -L "$outer" -f /dev/null "$@"; }
o new-session -d -s work /bin/sh
h new-session -d -x 200 -y 50 "$tmux_bin -L $outer attach -t work"
check "outer に接続" wait_for sh -c "[ -n \"\$($tmux_bin -L $outer list-clients)\" ]"
o send-keys -t work "'$test_bash' '$repo/bin/dev' '$repo1'" Enter
check "別の tmux 内: dev サーバーに付け替わる" wait_for sh -c "$tmux_bin -L $sock list-clients -F '#{client_session}' | grep -qx '$s1'"
check "別の tmux 内: ネストしない（outer のクライアントは0）" eq "$(o list-clients | wc -l | tr -d ' ')" 0
check "元のセッションは残る" o has-session -t =work
shell_pane=$(t list-panes -s -t "=$s1" -F '#{pane_id} #{@dev_role}' | awk '$2=="shell"{print $1}')
t send-keys -t "$shell_pane" "env -u DEV_NO_ATTACH '$test_bash' '$repo/bin/dev' '$repo2'" Enter
check "dev 内: switch-client で切り替え" wait_for sh -c "$tmux_bin -L $sock list-clients -F '#{client_session}' | grep -qx '$s2'"

# 依存ツールが無い場合
"$test_bash" -c 'PATH=/usr/bin:/bin "$1" "$2" "$3"' _ "$test_bash" "$repo/bin/dev" "$plain" >"$tmp/nodep" 2>&1
if PATH=/usr/bin:/bin command -v tmux >/dev/null 2>&1; then
  echo "skip tmux 不足（/usr/bin に tmux がある）"
else
  check "tmux が無ければ案内して失敗" grep -q 'tmux がありません' "$tmp/nodep"
fi

# install / uninstall（一時ディレクトリ内）
export DEV_BIN_DIR="$tmp/bin"
# brew が呼ばれたら記録するスタブ
printf '#!/bin/sh\necho "$*" >>"%s"\n' "$tmp/brew.log" >"$tmp/stub/brew"
chmod +x "$tmp/stub/brew"
"$repo/scripts/install.sh" --dry-run >/dev/null
check "dry-run は何も作らない" test ! -e "$tmp/bin"
"$repo/scripts/install.sh" >/dev/null
check "install で symlink" test -L "$tmp/bin/dev"
check "再実行しても成功" "$repo/scripts/install.sh"
check "既定では brew を呼ばない" test ! -e "$tmp/brew.log"
"$repo/scripts/install.sh" --brew >/dev/null
check "--brew は未導入分だけ入れる" grep -q 'bundle install --no-upgrade' "$tmp/brew.log"
check "--optional 単独はエラー" bash -c '! "$0" --optional' "$repo/scripts/install.sh"
check "symlink 経由で dev が動く" "$tmp/bin/dev" version
"$repo/scripts/uninstall.sh" >/dev/null
check "uninstall で削除" test ! -e "$tmp/bin/dev"
echo mine >"$tmp/bin/dev"
check "既存ファイルは上書きしない" bash -c '! "$0"' "$repo/scripts/install.sh"
check "既存ファイルは無傷" grep -qx mine "$tmp/bin/dev"
"$repo/scripts/install.sh" --force >/dev/null
"$repo/scripts/uninstall.sh" >/dev/null
check "--force 後の uninstall で復元" grep -qx mine "$tmp/bin/dev"

echo
if [ $fails -eq 0 ]; then echo "すべて成功"; else echo "$fails 件失敗"; fi
[ $fails -eq 0 ]
