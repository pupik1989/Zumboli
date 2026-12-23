#!/bin/bash
# Makes the Xcode project for iPad and iPhone in build/ios/ (preset "iOS" in export_presets.cfg).
# Xcode then signs it and puts it on the device. Needs Godot's iOS export template and the Apple
# Team ID in the preset (application/app_store_team_id).
#   tools/build_ios.sh
set -eu
GODOT="${GODOT:-/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot}"
cd "$(dirname "$0")/.."
OUT=build/ios
mkdir -p "$OUT"
"$GODOT" --headless --path . --export-debug iOS
# Godot writes the "&" of the app's name as "&amp;" here, and iOS would show it like that.
find "$OUT/play-and-think" -name InfoPlist.strings -exec sed -i '' 's/&amp;/\&/g' {} +
echo "Ready: $OUT/play-and-think.xcodeproj"
