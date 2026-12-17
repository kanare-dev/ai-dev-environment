# キーバインド

prefix や移動キーは `~/.tmux.conf` をそのまま引き継ぎます。

## dev が追加するキー

| キー | 動作 |
|---|---|
| `prefix b` | ファイルツリーを隠す／戻す |
| `prefix =` | ツリー 20% / lazygit・Shell 25% に戻す |
| `prefix S` | dev セッションの一覧から切り替え |

`prefix =` は tmux 既定の「貼り付けバッファ選択」を dev 内だけ置き換えます。

## よく使う標準キー

| キー | 動作 |
|---|---|
| `prefix d` | 離脱（セッションは残る） |
| `prefix z` | ペインの最大化／解除 |
| マウス | ペインの選択・サイズ変更・スクロール |

## Ghostty との衝突

Ghostty の `keybind` に割り当てたキーは tmux 内のアプリに届きません。
たとえば `ctrl+h/j/k/l` や `ctrl+x` を割り当てていると、Claude Code の改行（`Ctrl+J`）や行削除（`Ctrl+K`）などが使えません。
`make doctor` が該当キーを表示します。外すかどうかは Ghostty 側の設定（dotfiles）で決めてください。
