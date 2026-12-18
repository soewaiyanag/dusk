#!/usr/bin/env bash
# Shows the dusk palette and a sample prompt, git diff and ls in 24-bit color,
# without installing anything. Run it in a terminal (not through a pipe).
set -eu

src="$(cd "$(dirname "$0")/.." && pwd)/colors/dusk.palette"
get() { sed -n "s/^$1=#\([0-9A-Fa-f]\{6\}\)\$/\1/p" "$src"; }
rgb() { printf '%d;%d;%d' "0x${1:0:2}" "0x${1:2:2}" "0x${1:4:2}"; }

BG=$(get Background); FG=$(get Foreground)
c=(); for i in $(seq 0 15); do c[$i]=$(get "Color$i"); done

B="\033[48;2;$(rgb "$BG")m"
f() { printf '\033[38;2;%sm' "$(rgb "$1")"; }
N=$(f "$FG")
line() { printf "$B$N  %b\033[K\033[0m\n" "$1"; }

swatches() {
  local s="" i
  for i in "$@"; do s="$s\033[48;2;$(rgb "${c[$i]}")m  $(printf '%2d' "$i")  $B "; done
  line "$s"
}

P="$(f "${c[1]}")you@host$N $(f "${c[12]}")~/Code/project$(f "${c[13]}") (main*)$N"
line ""
swatches 0 1 2 3 4 5 6 7
swatches 8 9 10 11 12 13 14 15
line ""
line "$P \$ git diff"
line "$(f "${c[6]}")@@ -1,2 +1,2 @@$N"
line "$(f "${c[1]}")-  const port = 3000;$N"
line "$(f "${c[2]}")+  const port = Number(process.env.PORT);$N"
line "$P $(f "${c[9]}")[1]$N \$ ls"
line "$(f "${c[12]}")src$N  $(f "${c[2]}")build.sh$N  $(f "${c[3]}")package.json$N  README.md  $(f "${c[6]}")link -> src$N"
line "$(f "${c[2]}")PASS$N api.test.ts   $(f "${c[1]}")FAIL$N db.test.ts   $(f "${c[3]}")WARN$N deprecated   $(f "${c[8]}")# comment$N"
line ""
