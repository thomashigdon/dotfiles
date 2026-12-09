# Login shell setup. Works on macOS and Linux.
# Everything interactive lives in ~/.bashrc-custom so non-login shells get it too.

# On Linux, keep the distro's ~/.profile (it sources ~/.bashrc and adds ~/.local/bin).
# On macOS, source ~/.bashrc directly.
if [[ $OSTYPE != darwin* && -f ~/.profile ]]; then
  . ~/.profile
elif [ -f ~/.bashrc ]; then
  . ~/.bashrc
fi

[ -f ~/.bashrc-custom ] && . ~/.bashrc-custom
