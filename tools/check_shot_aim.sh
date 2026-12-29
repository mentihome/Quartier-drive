#!/usr/bin/env bash
# Vary render cadence alone. One empty fixture per shot and per frame rate.
set -euo pipefail
driver="$(cd "$(dirname "$0")" && pwd)/check_shot_aim.gd"
out=$(mktemp -d)
echo "Test logs in $out"
for fps in 15 30 60; do
    for result in parry goal wide; do
        export XDG_DATA_HOME="$out/$fps-$result"
        profile="$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS"
        mkdir -p "$profile"
        touch "$profile/aim-test"
        log="$out/$fps-$result.log"
        AIM=$result timeout 120 "${GODOT:-godot}" --headless --path game --fixed-fps "$fps" \
            -s "$driver" --quit-after 840 > "$log" 2>&1
        if grep -E 'ERROR:|leaked at exit|Assertion failed' "$log"; then exit 1; fi
        grep -F "AIM PASS $result" "$log"
        grep '^AIM .*outcome ' "$log" >> "$out/$fps.txt"
    done
done
diff "$out/15.txt" "$out/30.txt"
diff "$out/30.txt" "$out/60.txt"
echo "SHOT CADENCE PASS"
