#!/usr/bin/env bash
# dusk installer for Fedora Linux and macOS. Safe to run again: it updates
# what it set up before and changes nothing else.
#
#   ./install.sh               prompt + terminal colors (+ zsh/git if missing)
#   ./install.sh --no-colors   prompt only
#   ./install.sh --no-packages don't install zsh/git
#
# What it does:
#   1. installs zsh and git if missing (dnf on Fedora, Homebrew on macOS)
#   2. adds one marked block to ~/.zshrc that loads dusk.zsh-theme from this folder
#   3. installs the dusk colors: Ptyxis on Linux (and selects it), iTerm2 on macOS
# Works with the bash 3.2 that ships with macOS.
set -eu

DUSK_DIR=$(cd "$(dirname "$0")" && pwd -P)
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dusk"
OS=$(uname -s)

do_colors=1
do_packages=1
for arg in "$@"; do
  case $arg in
    --no-colors) do_colors=0 ;;
    --no-packages) do_packages=0 ;;
    -h|--help) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $arg (see --help)" >&2; exit 2 ;;
  esac
done

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*" >&2; }
has()  { command -v "$1" >/dev/null 2>&1; }

# ---------- 1. packages ----------
install_packages() {
  local missing=""
  has zsh || missing="$missing zsh"
  has git || missing="$missing git"
  if [ -z "$missing" ]; then
    say "zsh and git are installed"
    return
  fi
  say "installing:$missing"
  if [ "$OS" = Darwin ]; then
    if has brew; then
      brew install $missing
    else
      warn "Homebrew not found. Install it from https://brew.sh, or for git run: xcode-select --install"
    fi
  elif has dnf; then
    sudo dnf install -y $missing
  else
    warn "no dnf found: install$missing with your package manager, then run this again"
  fi
}

# ---------- 2. ~/.zshrc ----------
BEGIN_MARK='# >>> dusk >>>'
END_MARK='# <<< dusk <<<'

# Prints the file without the dusk block and the blank lines right before it.
strip_block() {
  awk -v b="$BEGIN_MARK" -v e="$END_MARK" '
    skip { if (index($0, e) == 1) skip = 0; next }
    index($0, b) == 1 { skip = 1; blank = 0; next }
    $0 == "" { blank++; next }
    { while (blank > 0) { print ""; blank-- } print }
    END { while (blank > 0) { print ""; blank-- } }
  ' "$1"
}

install_prompt() {
  # Write the path with $HOME so the line still works if your username differs.
  local theme="$DUSK_DIR/dusk.zsh-theme" shown
  case $theme in
    "$HOME"/*) shown="\$HOME/${theme#"$HOME"/}" ;;
    *) shown=$theme ;;
  esac
  local block
  block=$(printf '%s\n%s\n%s' \
    "$BEGIN_MARK (added by dusk/install.sh; remove with dusk/uninstall.sh)" \
    "[[ -r \"$shown\" ]] && source \"$shown\"" \
    "$END_MARK")

  if [ ! -f "$ZSHRC" ]; then
    printf '%s\n' "$block" > "$ZSHRC"
    say "prompt: created $ZSHRC with dusk"
    return
  fi
  if grep -qF "$BEGIN_MARK" "$ZSHRC" &&
     [ "$(sed -n "/^$BEGIN_MARK/,/^$END_MARK/p" "$ZSHRC")" = "$block" ]; then
    say "prompt: $ZSHRC already loads dusk"
    return
  fi
  # Remove any old dusk block, then append the new one at the end.
  cp "$ZSHRC" "$ZSHRC.dusk-backup"
  strip_block "$ZSHRC.dusk-backup" > "$ZSHRC.dusk-tmp"
  cat "$ZSHRC.dusk-tmp" > "$ZSHRC"   # cat keeps symlinks and permissions
  rm -f "$ZSHRC.dusk-tmp"
  if [ -s "$ZSHRC" ]; then printf '\n%s\n' "$block" >> "$ZSHRC"; else printf '%s\n' "$block" >> "$ZSHRC"; fi
  say "prompt: $ZSHRC now loads dusk at the end (backup: $ZSHRC.dusk-backup)"
  if grep -nE '^[[:space:]]*(export[[:space:]]+)?(PROMPT|PS1)=' "$ZSHRC" >/dev/null 2>&1; then
    note "dusk is loaded at the end, so it replaces the prompt set earlier in $ZSHRC"
  fi
}

# ---------- 3. terminal colors ----------
install_ptyxis() {
  local dir="${XDG_DATA_HOME:-$HOME/.local/share}/org.gnome.Ptyxis/palettes" flatpak=0
  if ! has ptyxis; then
    if has flatpak && flatpak info org.gnome.Ptyxis >/dev/null 2>&1; then
      flatpak=1
      dir="$HOME/.var/app/org.gnome.Ptyxis/data/org.gnome.Ptyxis/palettes"
    else
      note "Ptyxis not found: skipped terminal colors (other terminals: see colors/ in $DUSK_DIR)"
      return
    fi
  fi
  mkdir -p "$dir"
  cp "$DUSK_DIR/colors/dusk.palette" "$dir/dusk.palette"
  say "colors: installed the dusk palette for Ptyxis"

  if [ $flatpak = 1 ] || ! has gsettings; then
    note "select it in Ptyxis: Preferences > Profiles > (your profile) > Color Palette > dusk"
    return
  fi
  local uuid path current
  uuid=$(gsettings get org.gnome.Ptyxis default-profile-uuid 2>/dev/null | tr -d "'")
  if [ -z "$uuid" ]; then
    note "select it in Ptyxis: Preferences > Profiles > (your profile) > Color Palette > dusk"
    return
  fi
  path="/org/gnome/Ptyxis/Profiles/$uuid/"
  current=$(gsettings get "org.gnome.Ptyxis.Profile:$path" palette | tr -d "'")
  if [ "$current" != dusk ]; then
    mkdir -p "$STATE_DIR"
    printf '%s\n' "$current" > "$STATE_DIR/ptyxis-previous-palette"   # for uninstall.sh
    gsettings set "org.gnome.Ptyxis.Profile:$path" palette 'dusk'
    note "selected dusk in your default Ptyxis profile (was: $current)"
  else
    note "your default Ptyxis profile already uses dusk"
  fi
}

install_iterm2() {
  if [ ! -d /Applications/iTerm.app ] && [ ! -d "$HOME/Applications/iTerm.app" ]; then
    note "iTerm2 not found: skipped terminal colors (see colors/ in $DUSK_DIR for other terminals)"
    return
  fi
  local dir="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
  mkdir -p "$dir"
  cp "$DUSK_DIR/colors/iterm2/dusk.json" "$dir/dusk.json"
  say "colors: added a \"dusk\" profile to iTerm2"
  note "make it the default: iTerm2 > Settings > Profiles > dusk > Other Actions... > Set as Default"
  note "(or keep your profile and import colors/iterm2/dusk.itermcolors under Colors > Color Presets)"
}

# ---------- run ----------
[ $do_packages = 1 ] && install_packages
if ! has zsh; then
  warn "zsh is not installed: installed the theme anyway, it loads once zsh is available"
fi
install_prompt
if [ $do_colors = 1 ]; then
  case $OS in
    Darwin) install_iterm2 ;;
    Linux)  install_ptyxis ;;
    *)      note "unknown system $OS: skipped terminal colors" ;;
  esac
fi

login_shell=${SHELL:-}
case $login_shell in
  */zsh) ;;
  *) note "your login shell is ${login_shell:-unknown}; switch to zsh with: chsh -s \"\$(command -v zsh)\"" ;;
esac
say "done. Open a new terminal to see dusk."
