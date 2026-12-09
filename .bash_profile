# Login shell setup. Works on macOS and Linux.
# Private, machine-specific settings go in ~/.config/dotfiles/local.sh (not in this repo).

# On Linux, keep the distro's ~/.profile (it sources ~/.bashrc and adds ~/.local/bin).
# On macOS, source ~/.bashrc directly.
if [[ $OSTYPE != darwin* && -f ~/.profile ]]; then
  . ~/.profile
elif [ -f ~/.bashrc ]; then
  . ~/.bashrc
fi

export PATH=$PATH:$HOME/bin

shopt -s checkwinsize
# Interactive-only settings below are guarded so non-interactive login
# shells (cron, desktop session startup, scp) stay quiet.
case $- in *i*) interactive=1 ;; *) interactive= ;; esac
[ -n "$interactive" ] && set -o vi

if [[ $OSTYPE == darwin* ]] && command -v brew >/dev/null 2>&1; then
  [[ -s "$(brew --prefix)/etc/autojump.sh" ]] && . "$(brew --prefix)/etc/autojump.sh"
fi

# Aliases
command -v nvim >/dev/null 2>&1 && alias vi=nvim
command -v htop >/dev/null 2>&1 && alias top=htop
alias tmux="tmux -2"

## Convenience functions
function ns {
  cur_dir="$HOME/tmp/scratch/current"
  new_dir="$HOME/tmp/scratch/$(date +'%s')"

  mv "$cur_dir" "$new_dir"
  mkdir -p "$cur_dir"
  rm ~/scratch
  ln -s "$cur_dir" ~/scratch
  cd ~/scratch || exit
  echo "New scratch dir ready"
}

grep1() { awk -v pattern="${1:?pattern is empty}" 'NR==1 || $0~pattern' "${2:?filename is empty}"; }

function goto_dir()
{
  WHERETO="$1"
  shift

  # If we're already there, duh
  if echo "$PWD" | grep "$WHERETO$" &>/dev/null; then
    return 0
  fi

  # Locate base directory
  ROOTDIR="$PWD"
  while [ 1 ]; do
    if [ -d "$ROOTDIR/$WHERETO" ]; then
      break
    fi
    if [ "$ROOTDIR" = "/" ]; then
      break
    fi
    ROOTDIR="$(dirname $ROOTDIR)"
  done

  if [ ! -d "$ROOTDIR/$WHERETO" ]; then
    echo "Cannot find $WHERETO directory." >&2
    return 1
  fi

  pushd "$ROOTDIR/$WHERETO"
}

# Startup stuff
[ -f "$HOME/.keychain/$(hostname)-sh" ] && . "$HOME/.keychain/$(hostname)-sh"

if command -v dircolors >/dev/null 2>&1; then
  eval $(dircolors ~/.dircolors)
fi

[ -f $HOME/.bashrc-custom ] && . $HOME/.bashrc-custom

if [ -n "$interactive" ]; then
  bind '"\e[A": history-search-backward'
  bind '"\e[B": history-search-forward'
  stty -ixon 2>/dev/null
fi

# Enable programmable completion features.
[ -f /etc/bash_completion ] && . /etc/bash_completion

# Prompt: host date@time cwd
PS1='\[\033[1;37m\]\h \[\033[0;34m\]\D{%F}@\[\033[1;32m\]\D{%T} \[\033[1;31m\]\w\[\033[0m\]\n\$ '
PS2='> '
PS4='+ '

# Eternal bash history.
# Empty HISTFILESIZE/HISTSIZE means unlimited. A separate file, because some
# bash sessions truncate ~/.bash_history when they exit.
export HISTCONTROL=erasedups
shopt -s histappend
export HISTFILESIZE=
export HISTSIZE=
export HISTTIMEFORMAT="[%F %T] "
export HISTFILE=~/.bash_eternal_history
export PROMPT_COMMAND="history -a; history -c; history -r"

[ -n "$interactive" ] && command -v powerline-daemon >/dev/null 2>&1 && powerline-daemon -q

# Neovim remote helpers (need nvr and tmux)
nv_num=0
function rv {
  NVIM_LISTEN_ADDRESS=/tmp/nvimsocket
  cur_num=$(tmux display-message -p '#I')
  if nvr --serverlist | grep $NVIM_LISTEN_ADDRESS > /dev/null; then
    nvr --remote "$@"
    if [ "$RV_STAY" != "1" ]; then
      tmux select-window -t $nv_num
    fi
  else
    if tmux select-window -t $nv_num ; then
      tmux respawn-window -t $nv_num -k "bash -c 'export NVIM_LISTEN_ADDRESS=$NVIM_LISTEN_ADDRESS ; nvim $(realpath $*)'"
    else
      tmux new-window -t $nv_num "bash -c 'export NVIM_LISTEN_ADDRESS=$NVIM_LISTEN_ADDRESS ; nvim $(realpath $*)'"
    fi
    if [ "$RV_STAY" == "1" ]; then
      tmux select-window -t "$cur_num"
    fi
  fi
}
function rvs {
  local RV_STAY=1
  nvr --remote "$@"
}

[ -d "$HOME/.cargo/bin" ] && export PATH="$HOME/.cargo/bin:$PATH"
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# fzf key bindings (Ctrl-R history, Ctrl-T files, Alt-C cd); must come after `set -o vi`
if [ -n "$interactive" ] && command -v fzf >/dev/null 2>&1; then
  if fzf --bash >/dev/null 2>&1; then
    eval "$(fzf --bash)"                      # fzf 0.48+
  elif [ -f /usr/share/doc/fzf/examples/key-bindings.bash ]; then
    . /usr/share/doc/fzf/examples/key-bindings.bash   # older Debian/Ubuntu package
  fi
fi

# Per-machine overrides, tracked in machines/<name>/bash (see install.sh)
[ -f "$HOME/.config/dotfiles/machine-dir/bash" ] && . "$HOME/.config/dotfiles/machine-dir/bash"

# Private, machine-specific settings (not in this repo)
[ -f "$HOME/.config/dotfiles/local.sh" ] && . "$HOME/.config/dotfiles/local.sh"
