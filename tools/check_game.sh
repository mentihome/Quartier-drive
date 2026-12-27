#!/usr/bin/env bash
set -euo pipefail
logs=$(mktemp -d)
echo "Godot logs $logs"
check_game() {
    local name=$1
    shift
    XDG_DATA_HOME=$(mktemp -d) timeout 200 "${GODOT:-godot}" --headless --path game "$@" 2>&1 | tee "$logs/$name.log"
    if grep -E 'SCRIPT ERROR|ERROR:|Assertion failed' "$logs/$name.log"; then exit 1; fi
}
check_game import --editor --import --quit
check_game start --quit-after 120
for test in save_integrity recovery smoke story_registry story_film chapter_one summer route training derby characters cast_quality world_graphics world_corridor; do
    echo "Testing $test"
    check_game "$test" --fixed-fps 60 -s "tests/$test.gd"
done
