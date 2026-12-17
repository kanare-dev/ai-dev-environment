#!/usr/bin/env bash
# 依存コマンドと競合の確認（読み取り専用）。コアツールが欠けると終了コード 1。
set -u

status=0
ok() { printf '  ok    %s\n' "$*"; }
warn() { printf '  warn  %s\n' "$*"; }
fail() { printf '  NG    %s\n' "$*"; status=1; }

echo "コアツール:"
for cmd in tmux git broot lazygit nvim claude; do
  if command -v "$cmd" >/dev/null 2>&1; then ok "$cmd"; else fail "$cmd がありません"; fi
done

if command -v tmux >/dev/null 2>&1; then
  version=$(tmux -V | sed 's/[^0-9.]//g')
  if awk -v v="$version" 'BEGIN { exit !(v + 0 >= 3.3) }'; then
    ok "tmux $version"
  else
    fail "tmux 3.3 以上が必要です（現在 $version）"
  fi
fi

echo "補助ツール:"
for cmd in codex delta fzf rg fd bat eza zoxide starship gh jq yq lazydocker k9s; do
  if command -v "$cmd" >/dev/null 2>&1; then ok "$cmd"; else warn "$cmd がありません（任意）"; fi
done

echo "既存の設定（dev は変更しません）:"
for file in "$HOME/.tmux.conf" "$HOME/.config/tmux/tmux.conf" "$HOME/.config/ghostty/config" \
  "$HOME/Library/Application Support/com.mitchellh.ghostty/config"; do
  if [ -L "$file" ]; then
    ok "$file -> $(readlink "$file")（別の dotfiles 管理）"
  elif [ -e "$file" ]; then
    ok "$file"
  fi
done

ghostty_conf="$HOME/.config/ghostty/config"
if [ -f "$ghostty_conf" ]; then
  keys=$(sed -nE 's/^keybind *= *(ctrl\+[a-z])=.*/\1/p' "$ghostty_conf" | tr '\n' ' ')
  [ -z "$keys" ] || warn "Ghostty が次のキーを先に処理するため tmux 内に届きません: $keys"
fi

exit $status
