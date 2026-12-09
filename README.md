# dotfiles

Shell, vim and tmux config shared by my Mac and Linux machines. This repo is
public: nothing private goes in it.

## Set up or update a machine

```sh
git clone https://github.com/thomashigdon/dotfiles ~/dotfiles
~/dotfiles/install.sh                    # detects the machine from machines/hosts
~/dotfiles/install.sh --machine <name>   # new machine: name it once, commit machines/hosts
~/dotfiles/install.sh --pull             # later: pull and relink
```

`install.sh` links missing files and swaps identical copies for links. A file
that differs is left alone and reported; `--adopt` backs it up to
`~/.config/dotfiles/backup/` and links the repo copy instead. `--dry-run`
shows what it would do.

## Where changes go

Each config loads three layers, last one wins:

1. **Shared:** the files in this repo.
2. **Per machine, tracked:** `machines/<name>/` in this repo, loaded through
   `~/.config/dotfiles/machine-dir`. Files: `bash`, `zsh`, `vimrc`,
   `tmux.conf`. Commit these like anything else, so keep them free of secrets.
   `machines/hosts` maps a hash of each hostname to its name, so a fresh
   clone detects its machine; `install.sh --machine NAME` adds an entry.
3. **Private, untracked:** `~/.config/dotfiles/local.sh` (sourced by bash and
   zsh). Tokens, gist IDs, internal hostnames and IPs go here.

Machine names are public, so use generic ones (`mac`, `vps`, `homebox`), not
real hostnames.
