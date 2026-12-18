#!/usr/bin/env bash
# Generates the iTerm2 files from colors/dusk.palette, the single source of truth:
#   colors/iterm2/dusk.json          Dynamic Profile (install.sh copies it)
#   colors/iterm2/dusk.itermcolors   color preset for Settings > Profiles > Colors
# Run it after changing colors/dusk.palette, then commit all three files.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
src="$root/colors/dusk.palette"
out="$root/colors/iterm2"
mkdir -p "$out"

# Fixed GUID so reinstalling updates the same iTerm2 profile.
guid="6E0F4C1A-3B7D-4D2E-9A51-D05C0DA4D05C"

get() { sed -n "s/^$1=#\{0,1\}\([0-9A-Fa-f]\{6\}\)\$/\1/p" "$src"; }

# "RRGGBB" -> "r g b" as 0..1 floats
floats() {
  printf '%d %d %d\n' "0x${1:0:2}" "0x${1:2:2}" "0x${1:4:2}" |
    awk '{ printf "%.6f %.6f %.6f\n", $1/255, $2/255, $3/255 }'
}

json_color() {   # name hex
  local r g b
  read -r r g b < <(floats "$2")
  printf '      "%s": { "Red Component": %s, "Green Component": %s, "Blue Component": %s, "Alpha Component": 1, "Color Space": "sRGB" }' "$1" "$r" "$g" "$b"
}

plist_color() {  # name hex
  local r g b
  read -r r g b < <(floats "$2")
  cat <<EOF
	<key>$1</key>
	<dict>
		<key>Alpha Component</key>
		<real>1</real>
		<key>Blue Component</key>
		<real>$b</real>
		<key>Color Space</key>
		<string>sRGB</string>
		<key>Green Component</key>
		<real>$g</real>
		<key>Red Component</key>
		<real>$r</real>
	</dict>
EOF
}

bg=$(get Background); fg=$(get Foreground); cursor=$(get Cursor)
for v in bg fg cursor; do [[ -n ${!v} ]] || { echo "missing $v in $src" >&2; exit 1; }; done

# name|hex pairs shared by both formats
pairs=()
for i in $(seq 0 15); do
  hex=$(get "Color$i"); [[ -n $hex ]] || { echo "missing Color$i in $src" >&2; exit 1; }
  pairs+=("Ansi $i Color|$hex")
done
pairs+=(
  "Background Color|$bg"
  "Foreground Color|$fg"
  "Bold Color|$(get Color15)"
  "Cursor Color|$cursor"
  "Cursor Text Color|$bg"
  "Selection Color|1D2A6B"
  "Selected Text Color|$(get Color15)"
  "Link Color|$(get Color12)"
  "Cursor Guide Color|$(get Color0)"
)

{
  printf '{\n  "Profiles": [\n    {\n'
  printf '      "Name": "dusk",\n      "Guid": "%s",\n      "Tags": ["dusk"],\n' "$guid"
  n=${#pairs[@]}
  for ((k = 0; k < n; k++)); do
    json_color "${pairs[k]%%|*}" "${pairs[k]#*|}"
    (( k < n - 1 )) && printf ',\n' || printf '\n'
  done
  printf '    }\n  ]\n}\n'
} > "$out/dusk.json"

{
  cat <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
EOF
  for p in "${pairs[@]}"; do plist_color "${p%%|*}" "${p#*|}"; done
  printf '</dict>\n</plist>\n'
} > "$out/dusk.itermcolors"

echo "wrote $out/dusk.json and $out/dusk.itermcolors"
