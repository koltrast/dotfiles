eval "$(starship init zsh)"

autoload -Uz compinit && compinit -u

export EDITOR=nvim
export VISUAL=nvim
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

alias dotfiles="cd ~/Repos/github.com/koltrast/dotfiles/ && nvim"

# yazi
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# fzf
source <(fzf --zsh)

# ---- Zoxide (better cd) ----
eval "$(zoxide init zsh)"

# time tracking with klog
export KLOG_DIR="$HOME/Repos/local/timetracking"

# clock in: create today's record with the right should-total if needed, then open a range
tin() {
  local f="$KLOG_DIR/$(date +%Y).klg"
  grep -q "^$(date +%F) " "$f" 2>/dev/null || {
    case $(date +%u) in
      1|2|3|4) printf '\n%s (7h45m!)\n' "$(date +%F)" >> "$f" ;;
      5)       printf '\n%s (7h30m!)\n' "$(date +%F)" >> "$f" ;;
      *)       printf '\n%s (0h!)\n'      "$(date +%F)" >> "$f" ;;
    esac
  }
  klog start "$f" "$@"
  git -C "$KLOG_DIR" add -A && git -C "$KLOG_DIR" commit -qm "clock in $(date '+%F %H:%M')"
}

# clock out
tout() {
  klog stop "$KLOG_DIR/$(date +%Y).klg" "$@"
  git -C "$KLOG_DIR" add -A && git -C "$KLOG_DIR" commit -qm "clock out $(date '+%F %H:%M')"
}

# queries
alias tday='klog today --now $KLOG_DIR/$(date +%Y).klg'
alias tgoal='klog today --diff --now $KLOG_DIR/$(date +%Y).klg'
alias tweek='klog report --this-week $KLOG_DIR/$(date +%Y).klg'
alias tmonth='klog report --this-month $KLOG_DIR/$(date +%Y).klg'
alias ttag='klog tags --this-month $KLOG_DIR/$(date +%Y).klg'
alias tyear='klog total --diff --period $(date +%Y) $KLOG_DIR/$(date +%Y).klg'
alias tsolde='klog total --diff $KLOG_DIR/*.klg'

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
