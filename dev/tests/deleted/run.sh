#!/bin/bash
# bash dev/tests/deleted/run.sh <Godot 4.7.1 editor> <Godot 4.7.1 Linux release template>
# twin.gd with things that were deleted. Only a release build shows whether that goes wrong. All 19 lines have to say ok.
set -eu
here=$(cd "$(dirname "$0")" && pwd); editor=$(realpath "$1"); template=$(realpath "$2")
dir=$(mktemp -d); trap 'rm -rf "$dir"' EXIT
mkdir "$dir/project" "$dir/home"; export HOME="$dir/home"
cp "$here"/*.gd "$here"/*.tscn "$here"/*.godot "$here"/*.cfg "$dir/project/"
cp "${TWIN:-$here/../../../smoothbore/twin.gd}" "$dir/project/twin.gd"
"$editor" --headless --path "$dir/project" --import > "$dir/log" 2>&1
"$editor" --headless --path "$dir/project" --export-pack Linux "$dir/game.pck" >> "$dir/log" 2>&1
[ -s "$dir/game.pck" ] || { cat "$dir/log"; exit 1; }
cp "$template" "$dir/game"; chmod +x "$dir/game"
timeout 60 "$dir/game" --headless > "$dir/said" 2>&1 || true
cat "$dir/said"
[ "$(grep -c '^ok' "$dir/said")" = 19 ] && grep -q '^done' "$dir/said" || { echo "FAIL twin.gd with deleted objects"; exit 1; }
