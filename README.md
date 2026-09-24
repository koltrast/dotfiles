# Koltrast's Dotfiles

All packages stow to `~/.config`.

### Install with stow:

```bash
# one-time bootstrap: zsh must know ZDOTDIR before it can read ~/.config/zsh
echo 'export ZDOTDIR="$HOME/.config/zsh"' > ~/.zshenv

stow .
```
