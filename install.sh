#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DRY=0
[[ "${1:-}" == --dry-run ]] && DRY=1
[[ $# -le 1 ]] || { echo "Usage: ./install.sh [--dry-run]" >&2; exit 2; }
run() { printf '+ '; printf '%q ' "$@"; printf '\n'; (( DRY )) || "$@"; }
stamp="$(date +%Y%m%d-%H%M%S)"
for rel in .zshrc .tmux.conf .config/terminator; do
  src="$ROOT/dotfiles/$rel"; dst="$HOME/$rel"
  [[ -e "$src" ]] || { echo "Missing $src" >&2; exit 1; }
  run mkdir -p "$(dirname "$dst")"
  [[ ! -e "$dst" && ! -L "$dst" ]] || run mv "$dst" "$dst.p3ta-work-$stamp.bak"
  run cp -a "$src" "$dst"
done
printf '\nApplied Zsh, tmux, and Terminator dotfiles only. No software was installed.\n'
printf 'Start a new Zsh or run: exec zsh -l\n'
