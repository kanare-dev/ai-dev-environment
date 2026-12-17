# 利用手順

## コマンド

| コマンド | 動作 |
|---|---|
| `dev [DIR]` | 起動または再接続 |
| `dev --layout NAME [DIR]` | レイアウト指定（新規作成時のみ） |
| `dev --agent claude\|codex [DIR]` | エージェント指定（新規作成時のみ）。既定は `DEV_AGENT`、なければ claude |
| `dev ls` | 一覧 |
| `dev attach NAME` | 接続・切り替え。NAME はセッション名か、重複のないディレクトリ名 |
| `dev stop [-y] NAME` | 終了。実行中のプロセスを表示して確認する |
| `dev layout list` / `dev doctor` / `dev version` | |

別の tmux の中で `dev` を実行すると、そのクライアントは dev サーバーに切り替わります。元のセッションは残るので、離脱後に `tmux attach` で戻れます。

## エージェント

1つのプロジェクトは1セッションです。起動後に切り替えるには、今のエージェントを終了してシェルで `codex` や `claude` を実行するか、`dev stop` してから `dev --agent` で作り直します。
Codex は別途インストールしてログインしておきます。

## ファイルツリー

- 文字を打つと絞り込み。`Enter` はディレクトリへ移動、テキストファイルはポップアップで閲覧（`:q` で閉じる）。
- `Ctrl-e` で編集用に開く。外部でのファイル変更は自動で反映（👁 表示）。
- broot は IDE のようなディレクトリの開閉はできません。開閉したい場合は neo-tree を使えます（Neovim に neo-tree プラグインが必要）:

```sh
DEV_TREE=neotree dev
```

指定はセッション作成時に効きます。

## 画面が狭いとき

`prefix z` でペインを最大化、`prefix b` でツリーを隠す／戻す、`prefix =` で左右の幅を戻す。

## 設定の変更を反映する

tmux の設定は `tmux -L dev source-file config/tmux/dev.conf`。
ペイン内のツール設定は、そのツールを起動し直せば反映されます。

## 困ったとき

- `make doctor` で依存と競合を確認する。
- ツールを終了したペインはシェルになります。`claude --continue` などで起動し直せます。
- 全 dev セッションを捨てる: `tmux -L dev kill-server`（通常の tmux には影響しません）。
