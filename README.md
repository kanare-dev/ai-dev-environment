# ai-dev-environment

Claude Code を中心にした、ターミナルファーストな開発環境（macOS / Apple Silicon）。
Claude Code の代わりに Codex CLI も選べます。
`dev` コマンド1つで、プロジェクトごとに独立した tmux セッションを起動・再接続します。

```
┌─────────────┬──────────────────────┬──────────────┐
│             │                      │   lazygit    │
│  File Tree  │     Claude Code      ├──────────────┤
│  (broot)    │                      │    Shell     │
└─────────────┴──────────────────────┴──────────────┘
     20%               55%                 25%
```

## 特徴

- **既存の環境を壊さない:** 専用の tmux サーバーを使い、手元の設定ファイルは書き換えません。
- **ネストしない:** tmux の中から実行しても、セッションを切り替えます。
- **衝突しない:** 同名ディレクトリや Git worktree は別のセッションになります。
- **依存が少ない:** CLI は bash（3.2 以上）と tmux で書いています。
- **テスト:** 専用ソケットと一時 HOME を使う結合テストがあります。

設計の比較と理由は [docs/decisions/](docs/decisions/) に記録しています。

## セットアップ

1. [Homebrew](https://brew.sh) を入れる。
2. [Claude Code](https://code.claude.com/docs/en/setup) を入れてログインする。
3. このリポジトリを clone して、変更内容を確認してから入れる。

```sh
make install DRY_RUN=1      # 変更予定の確認
make install                # ~/.local/bin/dev を作り、依存を診断する
make doctor                 # 診断だけ
```

`make install` はパッケージをインストールしません（dotfiles などで管理している環境と競合しないため）。
不足している依存は、次のようにこのリポジトリの Brewfile から入れられます。

```sh
make install BREW=1              # Brewfile の未導入分
make install BREW=1 OPTIONAL=1   # Brewfile.optional も
```

リポジトリの外で変更するのは `~/.local/bin/dev`（symlink）だけです（`BREW=1` を除く）。
`~/.tmux.conf`、Ghostty、Neovim、lazygit、broot の既存設定は書き換えません。
`~/.local/bin` が `PATH` に無い場合は追加してください。

dev の起動後は、broot の状態を `~/.local/state/ai-dev-environment/` に書きます。

## 使い方

```sh
cd ~/repos/my-project
dev                  # 起動。2回目以降は再接続
dev ~/repos/other    # 別プロジェクト
dev --agent codex    # 中央のペインを Codex にする
dev ls
dev attach other
dev stop other       # 確認してから終了
```

離脱は `prefix d`（prefix は自分の tmux 設定に従う。既定は `Ctrl-b`）。
初めて使うときは [はじめての使い方](docs/usage.md#はじめての使い方) を読んでください。
コマンドとキーの一覧は [docs/usage.md](docs/usage.md) と [docs/keybindings.md](docs/keybindings.md)。

## 開発

```sh
make test     # 専用ソケットと一時 HOME で実行。既存の tmux セッションに触れない
make lint     # shellcheck（shfmt があれば整形チェックも）
make uninstall
```

## ライセンス

[MIT](LICENSE)

## ドキュメント

- [アーキテクチャ](docs/architecture.md)
- [設計判断](docs/decisions/)
- [ロードマップ](docs/roadmap.md)
