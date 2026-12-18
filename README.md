# dusk

A minimal zsh prompt and a matching red-and-blue terminal color scheme, for Fedora Linux and macOS.
There's no framework or plugin manager, and it needs no Nerd Font. The prompt uses only characters every font has.

```
you@fedora ~/Code/project (main*+) $ npm test
you@fedora ~/Code/project (main*+) [1] $
you@fedora .../project/src/lib (main) $
```

- **user@host** in red
- **folder** in blue, with `~` for home. Five or more levels deep, it shows only the last 3 parts.
- **git branch** in violet. `*` means unstaged changes and `+` means staged changes. During a rebase or merge, it shows the action too, as in `(main|rebase*)`.
- **`[1]`** is the last command's exit code, shown only when that command failed.

The colors are red and blue on a dark blue-black background. A cool green and a gold keep diffs, test output and warnings easy to read.

## Install

```sh
git clone https://github.com/soewaiyanag/dusk ~/Code/dusk
~/Code/dusk/install.sh
```

Then open a new terminal. Running `install.sh` again is safe, and it's also how you apply updates after a `git pull`.

`install.sh` does the following:

1. Installs `zsh` and `git` if they're missing, with `dnf` on Fedora or Homebrew on macOS.
2. Adds a short, marked block at the end of `~/.zshrc` that loads `dusk.zsh-theme` from the cloned folder. It backs up `~/.zshrc` first to `~/.zshrc.dusk-backup`.
3. Installs the colors:
   - **Fedora (Ptyxis):** adds the `dusk` palette and selects it in your default profile.
   - **macOS (iTerm2):** adds a `dusk` profile. To use it by default, go to *Settings > Profiles > dusk > Other Actions... > Set as Default*.

| Option | Effect |
|---|---|
| `--no-colors` | Installs the prompt only and leaves your terminal colors alone. |
| `--no-packages` | Doesn't install zsh or git. |

To preview the colors without installing anything, run `tools/preview.sh` in your terminal.

## Uninstall

```sh
~/Code/dusk/uninstall.sh
```

This removes the block from `~/.zshrc`, restores the Ptyxis palette you had before, and removes the iTerm2 profile.

## Customize

To change prompt colors, set them in `~/.zshrc` above the dusk block. The values are terminal palette numbers from 0 to 15:

```zsh
typeset -gA DUSK_COLORS=(user 1 dir 12 git 13 err 9)
```

To change the color scheme itself, edit `colors/dusk.palette`, the single source of truth. Then run `tools/build-iterm2.sh` to regenerate the iTerm2 files, and run `./install.sh` again.

## Other terminals

The files in `colors/` can be imported by hand:

| File | Terminal | How to import |
|---|---|---|
| `dusk.palette` | Ptyxis | `ptyxis --import-palette colors/dusk.palette` |
| `iterm2/dusk.itermcolors` | iTerm2 | *Settings > Profiles > Colors > Color Presets > Import* |
| `iterm2/dusk.json` | iTerm2 | Dynamic Profile; `install.sh` copies it into place |

## Palette

| | Normal | Bright |
|---|---|---|
| black | `#22252C` | `#5A6070` |
| red | `#E0313B` | `#FF4D57` |
| green | `#4FBF8F` | `#7FD9AD` |
| yellow | `#E8B45A` | `#F5CC7A` |
| blue | `#3A5BFF` | `#5C7CFF` |
| magenta | `#C2408F` | `#8F7BFF` |
| cyan | `#4FB3D9` | `#7FCFE8` |
| white | `#D9D7D2` | `#F7F5F0` |

The background is `#16181D`, the text is `#E6E4DF`, and the cursor is `#5C7CFF`.

## License

MIT
