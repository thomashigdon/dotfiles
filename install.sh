#!/bin/sh
# Link dotfiles into $HOME. Never overwrites: anything that already exists is
# left alone and reported, so you can diff it against the repo copy.
# Private, machine-specific settings go in ~/.config/dotfiles/local.sh.
set -eu
repo=$(cd "$(dirname "$0")" && pwd)
files=".bash_profile .bashrc-custom .bin .dircolors .inputrc .tmux.conf .vimrc .zshrc .zshrc-custom"
for f in $files; do
  src="$repo/$f" dst="$HOME/$f"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ok       $dst"
  elif [ -e "$dst" ] || [ -L "$dst" ]; then
    echo "exists   $dst (left alone; compare with: diff $dst $src)"
  else
    ln -s "$src" "$dst" && echo "linked   $dst"
  fi
done
mkdir -p "$HOME/.config/dotfiles"
[ -f "$HOME/.config/dotfiles/local.sh" ] || echo "note: put private settings in ~/.config/dotfiles/local.sh"
