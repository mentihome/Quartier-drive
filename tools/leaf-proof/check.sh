#!/usr/bin/env bash
# Optional local X11 touch test. Stage only the six starts at their tools.
set -euo pipefail
test -f game/project.godot
test ! -f game/world/private_profiles.json
out=$(mktemp -d)
echo "Test logs in $out"
driver="$(cd "$(dirname "$0")" && pwd)/touch.gd"
for res in 1280x720 1024x768 1560x720; do
    export XDG_DATA_HOME="$out/$res"
    profile="$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS"
    mkdir -p "$profile"
    touch "$profile/ice-test" "$profile/leaf-touch"
    log="$out/$res.log"
    timeout 350 "${GODOT:-godot}" --path game --display-driver x11 --audio-driver Dummy \
        --rendering-method gl_compatibility --disable-vsync --resolution "$res" \
        --fixed-fps 15 -s "$driver" --quit-after 2900 > "$log" 2>&1
    if grep -E 'ERROR:|leaked at exit|Assertion failed' "$log"; then exit 1; fi
    test "$(grep -c 'GARDEN PASS' "$log")" = 6
    grep -F 'SIX TOUCH PASS' "$log"
done
