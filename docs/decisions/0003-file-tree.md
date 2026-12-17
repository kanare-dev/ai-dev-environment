# ADR 0003: ファイルツリーは broot を既定にする

状態: 採用（2026-12-17）。使ってみて見直す。

broot 1.62.0 と neo-tree は狭いペインで表示を確認した。yazi は機能からの判断。

| 観点 | broot | neo-tree | yazi |
|---|---|---|---|
| 常設ツリー | 可（画面に収まるよう省略表示） | 可 | ツリーではなく列表示 |
| 開閉 | 不可（移動と絞り込み） | 可 | - |
| Git 状態 | 可（`-g`） | 可 | プラグイン |
| 外部変更の追従 | `:toggle_watch`（確認済み） | libuv watcher（設定上の機能。未確認） | 可 |
| 追加設定 | 不要 | Neovim プラグインが必要 | - |

開閉操作を重視するなら neo-tree が適している。既定は単体で動く broot とし、`DEV_TREE=neotree` で切り替えられる。

## broot の注意点

- tmux 内ではキーボード拡張の問い合わせが失敗して起動しないことがあるため `enable_kitty_keyboard: false`。
- シェル関数の導入確認を避けるため、専用の `BROOT_CONFIG_DIR` に `launcher/refused` を置く。
