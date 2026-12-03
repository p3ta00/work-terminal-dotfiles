#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bash -n "$ROOT/install.sh"
zsh -n "$ROOT/dotfiles/.zshrc"
zsh -dfc "source '$ROOT/dotfiles/.zshrc'; _p3ta_prompt_update; [[ \$PROMPT == *P3TA* || \$PROMPT == *$'\\e[38;2;255;106;213m'* ]]" 2>/dev/null
tmux -L work-dotfiles-test -f "$ROOT/dotfiles/.tmux.conf" new-session -d -s verify
test "$(tmux -L work-dotfiles-test show-options -gv prefix)" = C-a
test "$(tmux -L work-dotfiles-test show-options -gv default-shell)" = /usr/bin/zsh
test "$(tmux -L work-dotfiles-test show-options -gv default-command)" = '/usr/bin/zsh -l'
tmux -L work-dotfiles-test list-keys | grep -q 'N.*split-window -h'
tmux -L work-dotfiles-test show-options -gv set-clipboard | grep -qx on
tmux -L work-dotfiles-test list-keys -T copy-mode-vi | grep -q 'copy-.*-and-cancel'
tmux -L work-dotfiles-test kill-server
if grep -Eq 'apt-get|apt |dnf |yum |pacman |pip |cargo |npm |curl|wget|git clone|sudo|chsh|herdr|zellij|nvim' "$ROOT/install.sh" "$ROOT/dotfiles/.zshrc" "$ROOT/dotfiles/.tmux.conf"; then
  echo 'Forbidden install/network/unrelated-tool reference found' >&2; exit 1
fi
grep -q 'up-line-or-beginning-search' "$ROOT/dotfiles/.zshrc"
grep -q 'add-zsh-hook precmd _p3ta_prompt_update' "$ROOT/dotfiles/.zshrc"
! grep -qi 'starship init' "$ROOT/dotfiles/.zshrc"
sandbox="$(mktemp -d)"; trap 'rm -rf "$sandbox"' EXIT
HOME="$sandbox" "$ROOT/install.sh"
test -f "$sandbox/.zshrc"
test -f "$sandbox/.tmux.conf"
test -f "$sandbox/.config/terminator/config"
HOME="$sandbox" "$ROOT/install.sh"
compgen -G "$sandbox/.zshrc.p3ta-work-*.bak" >/dev/null
printf 'ALL_TESTS_PASSED\n'
