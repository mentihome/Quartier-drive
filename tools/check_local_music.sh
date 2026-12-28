#!/usr/bin/env bash
# Synthetic silence in an isolated temporary Godot data directory.
set -euo pipefail
export XDG_DATA_HOME=$(mktemp -d)
p=$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS
mkdir -p "$p/frescoflow"
touch "$p/silent-test" "$p/frescoflow/empty.mp3"
ffmpeg -nostdin -v error -f lavfi -i anullsrc=r=22050:cl=mono -t 8 -c:a libvorbis "$p/frescoflow/silent2.ogg"
ffmpeg -nostdin -v error -f lavfi -i anullsrc=r=22050:cl=mono -t 8 -c:a libmp3lame "$p/frescoflow/silent1.mp3"
cp "$p/frescoflow/silent2.ogg" "$p/neighbors.ogg"
log="$XDG_DATA_HOME/check.log"
timeout 75 "${GODOT:-godot}" --headless --path game -s tests/song_library.gd --quit-after 3200 2>&1 | tee "$log"
grep -q 'MARKERS PASS' "$log"
if grep -q 'ERROR:' "$log";then exit 1;fi
