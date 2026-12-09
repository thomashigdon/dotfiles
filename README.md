# dotfiles

Shell, vim and tmux config shared by my Mac and Linux machines. This repo is
public: nothing private goes in it.

## Set up or update a machine

```sh
git clone https://github.com/thomashigdon/dotfiles ~/dotfiles
~/dotfiles/install.sh --machine <name>   # first time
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
3. **Private, untracked:** `~/.config/dotfiles/local.sh` (sourced by bash and
   zsh). Tokens, gist IDs, internal hostnames and IPs go here.

Machine names are public, so use generic ones (`mac`, `vps`, `homebox`), not
real hostnames.
