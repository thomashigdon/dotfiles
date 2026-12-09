# zsh setup. Uses oh-my-zsh only if it's installed (it's no longer bundled here).
# Private, machine-specific settings go in ~/.config/dotfiles/local.sh (not in this repo).

ZSH=$HOME/.oh-my-zsh
ZSH_THEME="dieter"
COMPLETION_WAITING_DOTS="true"
[ -f "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

source $HOME/.zshrc-custom

export PATH=$HOME/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:/opt/X11/bin:$PATH

# fzf key bindings (Ctrl-R history, Ctrl-T files, Alt-C cd); after .zshrc-custom's bindkeys
if command -v fzf >/dev/null 2>&1; then
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  elif [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh
  fi
fi
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# Per-machine overrides, tracked in machines/<name>/zsh (see install.sh)
[ -f "$HOME/.config/dotfiles/machine-dir/zsh" ] && . "$HOME/.config/dotfiles/machine-dir/zsh"

# Private, machine-specific settings (not in this repo)
[ -f "$HOME/.config/dotfiles/local.sh" ] && . "$HOME/.config/dotfiles/local.sh"
