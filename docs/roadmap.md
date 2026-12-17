# ロードマップ

## Phase 1（完了）

dev CLI、default レイアウト、install / uninstall / doctor、テスト、ドキュメント。

## Phase 2

- レイアウト追加（frontend / infrastructure / multi-agent）と稼働中の切り替え
- プロジェクトごとの設定
- fzf でのプロジェクト選択
- ツリーの neo-tree 版を単体で動く設定にする
- shfmt での整形チェックを CI に追加

## Phase 3: 複数エージェント（方針のみ）

- worktree の作成と後片付けは Claude Code の `claude --worktree <name>`（`.claude/worktrees/<name>/`）に任せ、独自実装しない。
- dev は「作業ツリー1つ = セッション1つ」を保つ。`dev <repo>/.claude/worktrees/<name>` で、その worktree 用の環境が開く。
- サブエージェントの worktree 分離、バックグラウンドセッション、agent teams などのネイティブ機能を先に使う。
- `claude --worktree --tmux` は Claude 側が tmux セッションを作るため、dev との併用方法は未検証。
- `.env` など Git 管理外のファイルは `.worktreeinclude` で複製する。worktree 削除時に失われる点に注意。
- 開発サーバーのポートは worktree ごとに環境変数（`PORT` など）で分ける。DB やクラウドの共有リソースは自動で分離されない。
- 差分は各セッションの lazygit で確認し、マージは人が行う。

参照: https://code.claude.com/docs/en/worktrees
