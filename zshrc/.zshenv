# Every zsh reads this, scripts and agents included; ~/.zshenv symlinks here (see ../setup.sh).
export XDG_CONFIG_HOME="$HOME/.config"
path=("$XDG_CONFIG_HOME/bin" $path)
