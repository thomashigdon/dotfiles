#!/bin/sh
# Sync this machine with the dotfiles repo. Safe to run any time, e.g. from cron.
#
#   ./install.sh                 link missing files; report ones that differ
#   ./install.sh --pull          git pull --ff-only first
#   ./install.sh --adopt         also replace differing files with links,
#                                after backing them up
#   ./install.sh --machine NAME  name this machine and record it in machines/hosts
#                                (otherwise detected from that file)
#   ./install.sh --dry-run       show what would happen
#
# Nothing is lost. A file identical to the repo copy is swapped for a link (a
# copy goes to the backup folder first). With --adopt, a differing file is
# copied to ~/.config/dotfiles/backup/<time>/ and the link put in its place;
# move anything you want to keep into machines/<name>/ (tracked) or
# ~/.config/dotfiles/local.sh (private, untracked).
set -eu

repo=$(cd "$(dirname "$0")" && pwd)
conf="$HOME/.config/dotfiles"
files=".bash_profile .bashrc-custom .bin .dircolors .inputrc .tmux.conf .vimrc"

pull=0 adopt=0 dry=0 machine=
while [ $# -gt 0 ]; do
  case "$1" in
    --pull) pull=1 ;;
    --adopt) adopt=1 ;;
    --dry-run|-n) dry=1 ;;
    --machine) machine="$2"; shift ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

run() { if [ "$dry" = 1 ]; then echo "  would: $*"; else "$@"; fi; }

if [ "$pull" = 1 ]; then
  git -C "$repo" pull --ff-only -q || { echo "git pull failed; fix the repo and rerun" >&2; exit 1; }
fi

run mkdir -p "$conf"

# Machine name: picks machines/<name>/ for tracked per-machine overrides.
# machines/hosts maps a hash of each hostname to its name, so a fresh clone
# finds its name on its own without the public repo showing real hostnames.
hosthash() {
  h=$(hostname -s 2>/dev/null || hostname)
  if command -v sha256sum >/dev/null 2>&1; then printf 'dotfiles:%s' "$h" | sha256sum
  else printf 'dotfiles:%s' "$h" | shasum -a 256; fi | cut -c1-16
}
hosts="$repo/machines/hosts"
hh=$(hosthash)
if [ -n "$machine" ]; then
  if [ "$dry" != 1 ]; then
    echo "$machine" > "$conf/machine"
    touch "$hosts"
    grep -v "^$hh " "$hosts" > "$hosts.tmp" || true
    echo "$hh $machine" >> "$hosts.tmp" && mv "$hosts.tmp" "$hosts"
    echo "recorded this host as '$machine' in machines/hosts (commit it)"
  fi
elif [ -s "$conf/machine" ]; then
  machine=$(cat "$conf/machine")
elif [ -f "$hosts" ] && machine=$(awk -v h="$hh" '$1==h {print $2; exit}' "$hosts") && [ -n "$machine" ]; then
  [ "$dry" = 1 ] || echo "$machine" > "$conf/machine"
else
  machine=$(hostname -s 2>/dev/null || hostname)
  echo "unknown host; using '$machine'. Set a generic name with --machine NAME"
  [ "$dry" = 1 ] || echo "$machine" > "$conf/machine"
fi
case "$machine" in */*|.*|'') echo "bad machine name: '$machine'" >&2; exit 2 ;; esac
echo "machine: $machine"

# ~/.config/dotfiles/machine-dir -> machines/<name>; every config loads its
# override from there if the file exists.
run mkdir -p "$repo/machines/$machine"
if [ "$(readlink "$conf/machine-dir" 2>/dev/null)" != "$repo/machines/$machine" ]; then
  run rm -f "$conf/machine-dir"
  run ln -s "$repo/machines/$machine" "$conf/machine-dir"
fi

backup="$conf/backup/$(date +%Y%m%d-%H%M%S)"
stash() {  # copy $1 into the backup folder before it is replaced
  run mkdir -p "$backup"
  run cp -pR "$1" "$backup/"
}

for f in $files; do
  src="$repo/$f" dst="$HOME/$f"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ok       ~/$f"
  elif [ ! -e "$dst" ] && [ ! -L "$dst" ]; then
    run ln -s "$src" "$dst"; echo "linked   ~/$f"
  elif [ -f "$dst" ] && [ ! -L "$dst" ] && [ -f "$src" ] && cmp -s "$dst" "$src"; then
    stash "$dst"; run rm "$dst"; run ln -s "$src" "$dst"
    echo "linked   ~/$f (was an identical copy)"
  elif [ "$adopt" = 1 ]; then
    stash "$dst"; run rm -rf "$dst"; run ln -s "$src" "$dst"
    echo "adopted  ~/$f (old one saved in $backup)"
  else
    echo "differs  ~/$f (kept; see: diff -ru ~/$f $src, or rerun with --adopt)"
  fi
done

# Remove our own links whose target was deleted from the repo.
for l in "$HOME"/.[!.]* ; do
  [ -L "$l" ] || continue
  case "$(readlink "$l")" in "$repo"/*) ;; *) continue ;; esac
  [ -e "$l" ] && continue
  run rm "$l"; echo "removed  ~/${l##*/} (no longer in the repo)"
done

# Hook ~/.bashrc so non-login shells (su user, new tabs) load ~/.bashrc-custom.
# Appends one line; the file is otherwise left as it is.
hook='case $- in *i*) [ -f ~/.bashrc-custom ] && . ~/.bashrc-custom ;; esac  # dotfiles'
if [ -f "$HOME/.bashrc" ] && grep -qF '.bashrc-custom' "$HOME/.bashrc"; then
  echo "ok       ~/.bashrc hook"
else
  [ -f "$HOME/.bashrc" ] && stash "$HOME/.bashrc"
  if [ "$dry" = 1 ]; then echo "  would: append hook to ~/.bashrc"
  else printf '\n%s\n' "$hook" >> "$HOME/.bashrc"; fi
  echo "hooked   ~/.bashrc (appended one line to load ~/.bashrc-custom)"
fi

[ -f "$conf/local.sh" ] || echo "tip: private settings go in $conf/local.sh (never committed)"
