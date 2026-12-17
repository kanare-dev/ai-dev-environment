# dev の動作に必要なもの。パッケージを dotfiles で管理している場合、このファイルは一覧としてだけ使う。
# dotfiles が無い Mac では make install BREW=1 で導入する。
brew "tmux"
brew "git"
brew "broot"
brew "lazygit"
brew "neovim"
# Homebrew 以外で入れた Ghostty がある場合は重複インストールしない
cask "ghostty" unless File.exist?("/Applications/Ghostty.app")

# Claude Code はここでは管理しない（ネイティブインストーラを推奨。README を参照）
