#!/usr/bin/env bash
# Removes what install.sh set up: the dusk block in ~/.zshrc, the dusk palette
# for Ptyxis (restoring the palette you had before), and the iTerm2 profile.
# zsh and git stay installed.
set -eu

ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dusk"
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

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
has() { command -v "$1" >/dev/null 2>&1; }

if [ -f "$ZSHRC" ] && grep -qF "$BEGIN_MARK" "$ZSHRC"; then
  cp "$ZSHRC" "$ZSHRC.dusk-backup"
  strip_block "$ZSHRC.dusk-backup" > "$ZSHRC.dusk-tmp"
  cat "$ZSHRC.dusk-tmp" > "$ZSHRC"
  rm -f "$ZSHRC.dusk-tmp"
  say "removed dusk from $ZSHRC (backup: $ZSHRC.dusk-backup)"
fi

case $(uname -s) in
  Linux)
    if has gsettings && has ptyxis; then
      uuid=$(gsettings get org.gnome.Ptyxis default-profile-uuid 2>/dev/null | tr -d "'")
      if [ -n "$uuid" ]; then
        path="/org/gnome/Ptyxis/Profiles/$uuid/"
        if [ "$(gsettings get "org.gnome.Ptyxis.Profile:$path" palette | tr -d "'")" = dusk ]; then
          previous=gnome
          [ -r "$STATE_DIR/ptyxis-previous-palette" ] && previous=$(cat "$STATE_DIR/ptyxis-previous-palette")
          gsettings set "org.gnome.Ptyxis.Profile:$path" palette "$previous"
          say "Ptyxis palette set back to: $previous"
        fi
      fi
    fi
    for f in "${XDG_DATA_HOME:-$HOME/.local/share}/org.gnome.Ptyxis/palettes/dusk.palette" \
             "$HOME/.var/app/org.gnome.Ptyxis/data/org.gnome.Ptyxis/palettes/dusk.palette"; do
      [ -f "$f" ] && rm -f "$f" && say "removed $f"
    done
    ;;
  Darwin)
    f="$HOME/Library/Application Support/iTerm2/DynamicProfiles/dusk.json"
    [ -f "$f" ] && rm -f "$f" && say "removed the iTerm2 dusk profile"
    ;;
esac

rm -rf "$STATE_DIR"
say "done. Open a new terminal."
