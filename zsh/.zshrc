eval "$(starship init zsh)"

autoload -Uz compinit && compinit -u

export EDITOR=nvim
export SN_USE_SESSION=true
export PATH=/opt/homebrew/bin:$PATH
export PATH="$HOME/.rd/bin:$PATH"
export PATH="$HOME/.config/emacs/bin:$PATH"

export XDG_CONFIG_HOME="$HOME/.config"

# dotfiles

alias dotfiles="cd ~/Repos/codeberg.org/kltrst/dotfiles/ && nvim"

# fzf
source <(fzf --zsh)

# Taskwarrior & Timewarrior

alias t=task
alias tw=timew
alias e="$HOME/.config/scripts/obtf.sh"
alias e="$HOME/.config/scripts/trialReset_TP.sh"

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
export PATH="$HOME/.local/bin:$PATH"
export PATH="/opt/homebrew/opt/node@24/bin:$PATH"

# Mammouth Code
export PATH="$HOME/.mammouth/bin:$PATH"
