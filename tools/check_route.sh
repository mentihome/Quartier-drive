#!/usr/bin/env bash
# A corrupted save is a sentinel. Normal saving would replace or archive it.
set -euo pipefail
export XDG_DATA_HOME=$(mktemp -d)
profile="$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS"
mkdir -p "$profile/atelier"
for file in summer_v2.json summer_v2.json.bak neighbors_story_v1.json dot.json atelier/bindings.json; do
    echo sentinel > "$profile/$file"
done
timeout 240 "${1:-${GODOT:-godot}}" --headless --path game -- --benchmark 2>&1 | tee "$XDG_DATA_HOME/route.log"
grep -q 'ROUTE PASS' "$XDG_DATA_HOME/route.log"
if grep -E 'ERROR:|Lokale Story verworfen' "$XDG_DATA_HOME/route.log"; then exit 1; fi
for file in summer_v2.json summer_v2.json.bak neighbors_story_v1.json dot.json atelier/bindings.json; do
    grep -qx sentinel "$profile/$file"
done
test "$(find "$profile" -name 'summer_v2*' | wc -l)" -eq 2
