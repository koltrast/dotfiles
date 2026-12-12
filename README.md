# Koltrast's Dotfiles

These dotfiles are managed with GNU Stow. The repository root is the common
package, and `.stowrc` targets `~/.config`, so paths mirror paths below that
directory. `karabiner-ansi` and `karabiner-iso` are separate optional packages.

## Install

On a new Mac, first ensure `~/.zshenv` sets `ZDOTDIR` before zsh reads the
configuration:

```sh
printf '%s\n' 'export ZDOTDIR="$HOME/.config/zsh"' > ~/.zshenv
```

Preview the common package before creating symlinks. `.stowrc` excludes both
Karabiner variant directories from the root package:

```sh
stow --simulate --verbose .
```

After reviewing the preview, install the common configuration with `stow .`.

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

Stow only the chosen variant, for example `stow --simulate --verbose karabiner-iso`
(or `karabiner-ansi` on the ANSI Mac), then run the same command without
`--simulate` after reviewing it. When switching variants, unstow the active one
before stowing the other.
