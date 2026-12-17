# アーキテクチャ

```
Ghostty
 └─ tmux -L dev（専用サーバー。config/tmux/dev.conf）
     ├─ session app-93a8bf   @dev_root=/path/to/app
     │   └─ panes: tree / claude / git / shell（@dev_role）
     └─ session other-1a2b3c
```

| 場所 | 役割 |
|---|---|
| `bin/dev` | CLI。引数解析とサブコマンド |
| `lib/common.sh` | ルート判定、命名、セッション解決、接続 |
| `lib/layout.sh` / `layouts/*.sh` | 分割ヘルパーとレイアウト定義 |
| `lib/pane.sh` | 役割ごとのツール起動。終了後はシェルに戻る |
| `lib/toggle-tree.sh` | ツリーの非表示と復元 |
| `config/` | dev からだけ使うツール設定 |
| `scripts/` | install / uninstall / doctor |

## セッション

- プロジェクトルートは `git rev-parse --show-toplevel`。Git 管理外ならディレクトリ自体。worktree は別ルートなので別セッション。
- 名前は `<ディレクトリ名>-<パスの SHA-1 先頭6桁>`。同名ディレクトリは衝突しない。
- 再接続の判定は名前ではなく `@dev_root` の一致。
- tmux 内からは、dev サーバー内なら `switch-client`、別サーバー内なら `detach-client -E` で接続し直す（ネストしない）。

## レイアウトの追加

`layouts/<name>.sh` に `# description:` と `layout_create <session> <root> <width> <height>` を書き、`dev --layout <name>` で使う。
ペインの役割を増やす場合は `lib/pane.sh` に追加する。
