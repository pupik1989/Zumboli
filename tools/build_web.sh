#!/bin/bash
# Makes the web version in build/web/ (preset "Web" in export_presets.cfg): a folder of plain files
# for any web host. Needs Godot's Web export templates. Browsers don't run it from a double-clicked
# file, only from a web address.
#   tools/build_web.sh          build
#   tools/build_web.sh serve    build, then play it at http://localhost:8060
set -eu
GODOT="${GODOT:-/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot}"
cd "$(dirname "$0")/.."
OUT=build/web
mkdir -p "$OUT"
touch build/.gdignore  # or Godot takes the finished build for part of the project
rm -f "$OUT"/*.import
"$GODOT" --headless --path . --export-release Web
echo "Ready: $OUT ($(du -sh "$OUT" | cut -f1 | tr -d ' '))"
if [ "${1:-}" = serve ]; then
	echo "Play at http://localhost:8060 (Ctrl+C stops it)"
	python3 -m http.server 8060 --bind 127.0.0.1 --directory "$OUT"
fi
