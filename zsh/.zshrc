eval "$(starship init zsh)"

autoload -Uz compinit && compinit -u

export EDITOR=nvim
export SN_USE_SESSION=true
export XDG_CONFIG_HOME="$HOME/.config"

# PATH

if command -v brew >/dev/null 2>&1; then
  export PATH="$(brew --prefix)/opt/node@24/bin:$PATH"
fi
export PATH="$HOME/.rd/bin:$PATH"
export PATH="$HOME/.config/emacs/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.mammouth/bin:$PATH"

# dotfiles

alias dotfiles="cd ~/Repos/codeberg.org/kltrst/dotfiles/ && nvim"

# fzf
source <(fzf --zsh)

# Taskwarrior & Timewarrior

alias t=task
alias tw=timew
alias e="$HOME/.config/scripts/obtf.sh"

# kubectl

# alias k='kubectl'
#
# source <(kubectl completion zsh)
# compdef __start_kubectl k

# History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory

umask 0002
