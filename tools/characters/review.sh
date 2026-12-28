#!/usr/bin/env bash
# Run from a clean, disposable checkout. No user data is read or uploaded.
set -euo pipefail
base=15ec046f8d03ea3ac2a85ef102315985fccadbe5
test -z "$(git status --porcelain)"
test ! -e game/world/private_profiles.json
work=$(mktemp -d)
export XDG_DATA_HOME="$work/home" LIBGL_ALWAYS_SOFTWARE=1 OPENBLAS_NUM_THREADS=1
mkdir review
python3 -m unittest discover -s tests -v
if [[ ${1:-} == after ]]; then bash tools/check_game.sh; fi
godot --headless --path game --editor --import --quit
godot --headless --path game --quit-after 120
curl -fsSL --retry 3 https://codeload.github.com/makehumancommunity/makehuman/tar.gz/a8bc2d54ff0ac92e78ff71431b1023eda42bf482 -o "$work/mh.tar.gz"
mkdir "$work/mh"
tar -xzf "$work/mh.tar.gz" -C "$work/mh" --strip-components=1
# Compare the same trio, harness and scene. Only the mesh generator and
# character material change. Never modify a developer's tracked files.
git archive "$base" tools/characters | tar -xC "$work"
shader=game/scripts/textile.gdshader
git show "$base:$shader" > "$work/old.gdshader"
passes=(before after)
if (( $# )); then
    [[ "$1" == before || "$1" == after ]] || exit 2
    passes=("$1")
fi
for version in "${passes[@]}"; do
    export XDG_DATA_HOME="$work/$version"
    atelier="$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS/atelier"
    dir="$PWD/review/$version"
    mkdir -p "$dir/frames"
    generator=tools/characters/fixture_cast.py
    if [[ "$version" == before ]]; then generator="$work/$generator"; fi
    python3 "$generator" "$work/mh" "$atelier" > "$work/build.log" 2>&1 || { tail -40 "$work/build.log"; exit 1; }
    if [[ "$version" == after ]]; then
        for slot in 41 42 43; do
            blender -b -t 2 --disable-autoexec --python-exit-code 1 \
                -P tools/characters/check_hands.py -- "$atelier" "$slot"
        done
    fi
    python3 - "$atelier/runtime" "$version" <<'PY'
from pathlib import Path
import json, struct, sys
runtime = Path(sys.argv[1])
for slot in ("41", "42", "43"):
    counts, actions = {}, {}
    for variant in (("", "_mid", "_lod") if sys.argv[2] == "after" else ("", "_lod")):
        model = runtime / (slot + variant + ".glb")
        with model.open("rb") as source:
            source.seek(12)
            size, kind = struct.unpack("<I4s", source.read(8))
            assert kind == b"JSON"
            data = json.loads(source.read(size))
        counts[variant] = sum(data["accessors"][p["indices"]]["count"] // 3
                              for mesh in data["meshes"] for p in mesh["primitives"])
        actions[variant] = {a["name"] for a in data["animations"]}
    if "_mid" in counts:
        assert counts[""] > counts["_mid"] > counts["_lod"]
        assert actions[""] == actions["_mid"]
    print("TRIANGLES", slot, counts)
PY
    if [[ "$version" == after ]]; then
        testhome="$work/test/godot/app_userdata/NEIGHBORS"
        mkdir -p "$testhome"
        ln -s "$atelier" "$testhome/atelier"
        XDG_DATA_HOME="$work/test" godot --headless --path game --fixed-fps 60 -s res://tests/cast_quality.gd --quit-after 600 -- --fixtures | tee "$work/qa"
        grep -q "CAST QUALITY PASS" "$work/qa"
        XDG_DATA_HOME="$work/test" godot --headless --path game --quit-after 200 \
            -s "$PWD/tools/characters/check_portraits.gd" | tee "$work/facial"
        grep -q "PORTRAITS PASS" "$work/facial"
    fi
    # The film casts adult4 opposite child0. Assign B there for this disposable
    # capture only, after the ordinary adult0/adult1 registry tests.
    python3 - "$atelier/bindings.json" <<'PY'
from pathlib import Path
import json, sys
path = Path(sys.argv[1])
bindings = json.loads(path.read_text())
bindings["adult4"] = bindings.pop("adult1")
path.write_text(json.dumps(bindings))
PY
    timeout 650 godot --verbose --path game --resolution 960x540 --audio-driver Dummy --disable-vsync --fixed-fps 20 --quit-after 580 -s "$PWD/tools/characters/character_review.gd" -- "$dir" "$work/old.gdshader" "$version" 2>&1 | tee "$work/run"
    # Small JPEG proof sheet for non-desktop CI review. Only synthetic frames.
    if [[ -f "$dir/c-face.png" ]]; then
        ffmpeg -loglevel error -pattern_type glob -i "$dir/?-face.png" -vf 'scale=384:216,tile=1x3' -frames:v 1 -q:v 4 "$work/proof-$version.jpg"
        echo "Preview-$version $(base64 -w0 "$work/proof-$version.jpg")"
        for group in front action; do
            pattern="?-front"
            if [[ "$group" == action ]]; then pattern="action-*"; fi
            ffmpeg -loglevel error -pattern_type glob -i "$dir/$pattern.png" -vf 'scale=384:216,tile=2x2' -frames:v 1 -q:v 5 "$work/$group-$version.jpg"
            echo "Preview-$group $(base64 -w0 "$work/$group-$version.jpg")"
        done
    fi
    if [[ -f "$dir/C03.png" ]]; then
        ffmpeg -loglevel error -pattern_type glob -i "$dir/C0?.png" -vf 'scale=480:270,tile=1x2' -frames:v 1 -q:v 5 "$work/camera-$version.jpg"
        echo "Preview-film $(base64 -w0 "$work/camera-$version.jpg")"
    fi
    grep -q 'REVIEW PASS' "$work/run"
    ffmpeg -loglevel error -framerate 20 -i "$dir/frames/%04d.png" -an -pix_fmt yuv420p -c:v libx264 -crf 18 -movflags +faststart "review/$version-walk.mp4"
    ffprobe -v error -show_entries stream=nb_frames,duration "review/$version-walk.mp4"
    if grep -E 'SCRIPT ERROR|SHADER ERROR|^ERROR:' "$work/run"; then exit 1; fi
done
