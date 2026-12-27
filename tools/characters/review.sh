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
for version in before after; do
    export XDG_DATA_HOME="$work/$version"
    atelier="$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS/atelier"
    dir="$PWD/review/$version"
    mkdir -p "$dir/frames"
    generator=tools/characters/fixture_cast.py
    if [[ "$version" == before ]]; then generator="$work/$generator"; fi
    python3 "$generator" "$work/mh" "$atelier" > "$work/build.log" 2>&1 || { tail -40 "$work/build.log"; exit 1; }
    if [[ "$version" == after ]]; then
        testhome="$work/test/godot/app_userdata/NEIGHBORS"
        mkdir -p "$testhome"
        ln -s "$atelier" "$testhome/atelier"
        XDG_DATA_HOME="$work/test" godot --headless --path game --fixed-fps 60 -s res://tests/cast_quality.gd --quit-after 600 -- --fixtures | tee "$work/qa"
        grep -q "CAST QUALITY PASS" "$work/qa"
    fi
    timeout 650 godot --path game --resolution 960x540 --audio-driver Dummy --disable-vsync --fixed-fps 20 --quit-after 500 -s "$PWD/tools/characters/character_review.gd" -- "$dir" "$work/old.gdshader" "$version" 2>&1 | tee "$work/run"
    # Small JPEG proof sheet for non-desktop CI review. Only synthetic frames.
    if [[ -f "$dir/c-face.png" ]]; then
        ffmpeg -loglevel error -pattern_type glob -i "$dir/?-face.png" -vf 'scale=384:216,tile=1x3' -frames:v 1 -q:v 4 "$work/proof-$version.jpg"
        echo "Preview-$version $(base64 -w0 "$work/proof-$version.jpg")"
    fi
    grep -q 'REVIEW PASS' "$work/run"
    if grep -E 'SCRIPT ERROR|SHADER ERROR|^ERROR:' "$work/run"; then exit 1; fi
    ffmpeg -loglevel error -framerate 20 -i "$dir/frames/%04d.png" -an -pix_fmt yuv420p -c:v libx264 -crf 18 -movflags +faststart "review/$version-walk.mp4"
    ffprobe -v error -show_entries stream=nb_frames,duration "review/$version-walk.mp4"
done
