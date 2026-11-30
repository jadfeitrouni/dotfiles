# Shared zsh config for macOS and Linux; ~/.zshrc symlinks here (see ../setup.sh).
# OS differences live in darwin.zsh / linux.zsh, per-machine bits in ~/.zshrc.local.
ZSHRC_DIR=${${(%):-%x}:A:h}  # this file's real directory, through the symlink

# Sets HOMEBREW_PREFIX (hardcoded: `brew --prefix` costs ~15ms a call) and fpath,
# so it must run before compinit
case $OSTYPE in
  darwin*) source $ZSHRC_DIR/darwin.zsh ;;
  linux*) source $ZSHRC_DIR/linux.zsh ;;
esac

setopt prompt_subst
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Rebuild the completion cache at most once a day; otherwise trust it (-C skips
# the ~30ms rescan). New completions show up after a day or `rm ~/.zcompdump`.
autoload -Uz compinit
_zcompdump=(${ZDOTDIR:-$HOME}/.zcompdump(N.mh+24))
if (( $#_zcompdump )); then compinit; else compinit -C; fi
unset _zcompdump

# Source a tool's generated shell code from ~/.cache/zsh instead of running the
# generator in every new shell. Regenerates when the binary is upgraded.
# Usage: _cached_source NAME BINARY COMMAND...
_cached_source() {
  local name=$1 bin=${2:A}; shift 2
  local cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/$name.zsh stamp
  [[ -s $cache ]] && read -r stamp < $cache
  if [[ $stamp != "# $bin" || $bin -nt $cache ]]; then
    mkdir -p ${cache:h}
    { print -r -- "# $bin"; "$@" } >| $cache || { rm -f $cache; return 1 }
  fi
  source $cache
}

source <(fzf --zsh)
source $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Emacs keymap, set explicitly (otherwise zsh picks vi when $EDITOR contains "vi")
bindkey -e

# Ctrl+G: edit the current command line in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^g' edit-command-line

source $HOMEBREW_PREFIX/share/zsh-history-substring-search/zsh-history-substring-search.zsh
# Up/Down: walk history; with text typed, only entries containing that text
# (Ctrl+K/J are taken by herdr pane navigation)
bindkey '^[[A' history-substring-search-up
bindkey '^[OA' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[OB' history-substring-search-down

# Atuin: SQLite-backed shell history with directory and exit code; takes Ctrl-R from fzf
(( $+commands[atuin] )) && _cached_source atuin $commands[atuin] atuin init zsh --disable-up-arrow

source $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Starship config
if [[ "${widgets[zle-keymap-select]#user:}" == "starship_zle-keymap-select" || \
      "${widgets[zle-keymap-select]#user:}" == "starship_zle-keymap-select-wrapped" ]]; then
    zle -N zle-keymap-select "";
fi
eval "$(starship init zsh)"
export STARSHIP_CONFIG=~/.config/starship/starship.toml

export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8

# Aliases
alias ls='eza -la --icons=auto $eza_params'
alias lt="eza --tree --level=2 --long --icons --git"

# hunk diff of everything not pushed yet: unpushed commits + uncommitted changes
# (against the merge-base, so commits others pushed upstream don't show reversed)
hdu() {
  local base
  base=$(git merge-base HEAD @{upstream} 2>/dev/null) ||
    base=$(git merge-base HEAD origin/HEAD 2>/dev/null) ||
    { echo "hdu: no upstream or origin/HEAD" >&2; return 1; }
  hunk diff "$base" "$@"
}

# Dirs
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."
alias ......="cd ../../../../.."

export EDITOR=nvim

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow'

# Per-machine additions, not synced (toolchains, PATH tweaks, ...)
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local

