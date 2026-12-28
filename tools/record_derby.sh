#!/usr/bin/env bash
# Run from the repository root with a working X11 display (xvfb-run in CI).
set -euo pipefail
out=${1:?Pass a new output directory}
if compgen -G 'game/world/private_*' > /dev/null || [[ -d game/private ]] || compgen -G 'game/audio/neighbors.*' > /dev/null; then
    echo "Use a public checkout without local content for recordings." >&2
    exit 2
fi
sha256sum --check tools/characters/cast.sha256
mkdir "$out"
out=$(realpath "$out")
git rev-parse HEAD > "$out/revision.txt"
frames=$(mktemp -d)
record_reel() {
    local driver=$1 fps=$2 size=$3 location=$4
    XDG_DATA_HOME=$(mktemp -d) NEIGHBORS_FRAMES="$location" timeout 1350 "${GODOT:-godot}" \
        --path game --rendering-method gl_compatibility --display-driver x11 --audio-driver Dummy \
        --fixed-fps "$fps" --disable-vsync --resolution "$size" -s "tests/$driver.gd" 2>&1 | tee "$out/$driver.log"
    if grep -E 'ERROR:|SCRIPT ERROR|Assertion failed' "$out/$driver.log"; then exit 1; fi
}
if [[ ${2:-} == Festival ]]; then
    for driver in cup_reel stage_reel grill_reel; do
        size=960x540
        if [[ $driver == stage_reel ]]; then size=768x432; fi
        location=$(mktemp -d)
        record_reel "$driver" 15 "$size" "$location"
        grep -Eq '^(CUP|STAGE|GRILL) REEL PASS [1-9][0-9]*$' "$out/$driver.log"
        ffmpeg -v error -framerate 15 -i "$location/%04d.jpg" -c:v libx264 -pix_fmt yuv420p -crf 18 -movflags +faststart "$out/$driver.mp4"
    done
    exit 0
fi
record_reel derby_reel 15 960x540 "$frames"
grep -q 'DERBY REEL PASS' "$out/derby_reel.log"
ffmpeg -v error -framerate 15 -i "$frames/%04d.jpg" -c:v libx264 -pix_fmt yuv420p -crf 18 -movflags +faststart "$out/derby.mp4"
record_reel field_views 30 1280x720 "$out"
grep -q 'FIELD VIEWS PASS' "$out/field_views.log"
test "$(find "$out" -name '*.jpg' | wc -l)" -eq 11
entry=$(mktemp -d)
record_reel entry_reel 15 960x540 "$entry"
grep -q 'ENTRY PASS' "$out/entry_reel.log"
ffmpeg -v error -framerate 15 -i "$entry/%04d.jpg" -c:v libx264 -pix_fmt yuv420p -crf 20 -movflags +faststart "$out/entry.mp4"
