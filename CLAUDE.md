# CLAUDE.md

Claude Code 中心のターミナル開発環境を管理するリポジトリ。主役は `bin/dev`（tmux セッション管理）。

## コマンド

```sh
make test                                  # 結合テスト（専用ソケット・一時 HOME）
DEV_TEST_BASH=/bin/bash ./tests/run.sh     # macOS 標準の bash 3.2 で確認
make lint
```

## 守ること

- スクリプトは bash 3.2 で動くように書く（連想配列や `${var,,}` を使わない）。
- dev は専用ソケット `tmux -L dev` だけを操作する。手で試すときは `DEV_TMUX_SOCKET=<別名>` を指定し、稼働中のサーバーを kill しない。
- リポジトリ外の設定（`~/.tmux.conf`、Ghostty、nvim など）は利用者のもの。書き換えない。
- パスは空白・日本語・`#`・引用符を含みうる。tmux の書式展開される引数は `tmux_escape` を通す。
- TUI の設定を変えたら、テスト（スタブ）だけでなく実ツールを tmux 内で起動して画面を確認する。
- パッケージは利用者側の管理を優先する。`make install` は既定で何もインストールしない。
- 新しい依存を足すときは `Brewfile`（コア）か `Brewfile.optional` と `scripts/doctor.sh` を揃える。
- コミットは Conventional Commits。
