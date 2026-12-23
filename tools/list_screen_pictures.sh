#!/bin/bash
# Lists the pictures each page uses (scripts/ui/screen_pictures.gd), so a page change can load them in the
# background. Run it after adding or renaming art. It opens every page in a window for a moment, on a
# throwaway copy of the project: the real save and an open Godot editor are never touched.
#   tools/list_screen_pictures.sh             makes the list again
#   MEASURE=1 tools/list_screen_pictures.sh   changes nothing: prints how long each page takes to open,
#                                             without and then with its pictures loaded in the background
#                                             (ONLY=path_map: just the pages with that in their name)
set -u
export GODOT="${GODOT:-/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/ctg_pictures.XXXXXX")" || exit 2
trap 'rm -rf "$WORK"' EXIT
trap 'exit 130' INT TERM
cd "$ROOT" || exit 2
for entry in .[!.]* *; do
	case "$entry" in .git|build|override.cfg) continue ;; esac
	cp -cR "$entry" "$WORK/" || { echo "Could not copy $entry"; exit 2; }
done
cd "$WORK" || exit 2
printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="ctg_art_test"\n' > override.cfg
printf '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://tools/list_screen_pictures.gd" id="1"]\n[node name="Lister" type="Node"]\nscript = ExtResource("1")\n' > lister.tscn
"$GODOT" --headless --path . --import > import.txt 2>&1 || { echo "Import failed:"; tail -20 import.txt; exit 2; }
# Stops at the first script error, or after a minute.
run() {
	"$GODOT" --path . --log-file "$WORK/godot.log" res://lister.tscn > out.txt 2>&1 &
	pid=$!
	for ((i = 0; i < 300; i++)); do
		kill -0 "$pid" 2>/dev/null || break
		grep -q 'SCRIPT ERROR' out.txt && break
		sleep 0.2
	done
	kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null
	grep -E '^(PAGE|DONE)|SCRIPT ERROR|^ +at:' out.txt
	grep -q '^DONE' out.txt && ! grep -q 'SCRIPT ERROR' out.txt
}
if [ "${MEASURE:-0}" = 1 ]; then
	echo "== pictures loaded as the page opens"; AHEAD=0 run || exit 1
	echo "== pictures loaded in the background"; AHEAD=1 run || exit 1
else
	run || { tail -20 out.txt; exit 1; }
	cp scripts/ui/screen_pictures.gd "$ROOT/scripts/ui/screen_pictures.gd"
fi
