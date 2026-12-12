# Koltrast's Dotfiles

These dotfiles are organized as GNU Stow packages. The repository's `.stowrc`
targets `~/.config`, so package paths mirror paths below that directory.

## Install

On a new Mac, first ensure `~/.zshenv` sets `ZDOTDIR` before zsh reads the
configuration:

```sh
printf '%s\n' 'export ZDOTDIR="$HOME/.config/zsh"' > ~/.zshenv
```

Preview the packages you want before creating symlinks. Do **not** run `stow .`:
the two Karabiner variants target the same destination and only one should be
installed at a time.

```sh
stow --simulate --verbose aerc aerospace arsenik beets doom ghostty git newsboat nvim task timewarrior tmux zsh
```

After reviewing the preview, install the common packages with `stow` and the
same package list.

## Karabiner: ISO and ANSI

There are two packages, each providing `~/.config/karabiner/karabiner.json`:

- `karabiner-iso` — ISO configuration, including both profiles from the former
  ISO setup.
- `karabiner-ansi` — ANSI configuration.

Install **only one** variant. To switch, first unstow the currently active
variant, then stow the other. Preview both operations first; Karabiner may
rewrite its JSON through the UI, so review changes before committing them.

```sh
stow --simulate --verbose karabiner-iso
# After confirming the correct variant, replace --simulate with the real stow command.
```

Avoid `stow .`; select the common packages and exactly one Karabiner package.
