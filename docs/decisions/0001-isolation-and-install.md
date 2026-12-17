# ADR 0001: 専用 tmux サーバーと最小限のインストール

状態: 採用（2026-12-17）

## 背景

利用者は `~/.tmux.conf`、Ghostty、nvim などを、別の dotfiles リポジトリから symlink で管理している場合がある。

## 決定

- dev は `tmux -L dev` を使い、ユーザーの tmux 設定を読み込んだ上に差分を足す。
- ツール設定はリポジトリ内のファイルを起動時の引数で指定し、ホームへ配置しない。
- リポジトリ外に作るのは `~/.local/bin/dev` の symlink だけ。chezmoi は導入しない。
- パッケージの管理は利用者の dotfiles などを優先する。このリポジトリの Brewfile は依存の一覧で、`make install BREW=1` を指定した場合だけ使う。アップグレードは行わない。

## 理由と影響

- 既存のセッションと設定に干渉せず、アンインストールは symlink の削除で済む。
- 既存の台帳と二重に運用しない。dotfiles が無い Mac でも README の手順で再構築できる。
- dotfiles で管理している利用者は、依存が増えたら自分の台帳にも反映する。
- 配置するファイルが1つなので、テンプレート機能を持つ管理ツールは不要。
- zsh / git / Ghostty の設定は管理対象外。既存の dotfiles に任せる。新しい Mac では見た目や prefix は dotfiles の有無で変わる。
- 通常の tmux の `tmux ls` に dev のセッションは出ない（`dev ls` を使う）。
