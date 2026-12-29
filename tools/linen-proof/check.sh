#!/usr/bin/env bash
# Optional long test. Work entirely in new XDG test profiles. No saved game arguments.
set -euo pipefail
dir="$(cd "$(dirname "$0")" && pwd)"
test -f game/project.godot
test ! -f game/world/private_profiles.json
out=$(mktemp -d)
echo "Test logs in $out"
export XDG_DATA_HOME="$out/walk"
profile=godot/app_userdata/NEIGHBORS
fresh() {
    mkdir -p "$XDG_DATA_HOME/$profile"
    touch "$XDG_DATA_HOME/$profile/ice-test" "$XDG_DATA_HOME/$profile/linen-campaign"
}
check() {
    local name=$1 marker=$2 driver=$3
    shift 3
    local log="$out/$name.log"
    timeout 450 "${GODOT:-godot}" --path game --fixed-fps 15 -s "$driver" --quit-after 40000 "$@" > "$log" 2>&1 || { tail -n 25 "$log"; exit 1; }
    if grep -E 'ERROR:|leaked at exit|Assertion failed' "$log"; then exit 1; fi
    grep -F "$marker" "$log"
}
fresh
for phase in accept hang dry return; do
    export LINEN_STAGE=$phase
    check "$phase" "LINEN PASS $phase" tests/linen_round.gd --headless
    if [[ $phase == hang || $phase == return ]]; then
        (export XDG_DATA_HOME="$out/$phase"; fresh)
        cp "$out/walk/$profile/summer_v2.json" "$out/$phase/$profile/"
    fi
done
for phase in hang return; do
    export LOAD_POINT=$phase XDG_DATA_HOME="$out/$phase"
    path=()
    if [[ $phase == return ]]; then path=(-- --placement); fi
    check "$phase-story" "LINEN CAMPAIGN PASS" "$dir/campaign.gd" --headless "${path[@]}"
    grep 'M01-M27 PLAYTHROUGH PASS' "$out/$phase-story.log"
    grep 'N03 PASS' "$out/$phase-story.log"
done
export XDG_DATA_HOME="$out/hang"
check resume "AFTER FINALE PASS" "$dir/resume.gd" --headless
if [[ ${1:-} == --touch ]]; then
    for size in 1280x720 1024x768 1560x720; do
        export XDG_DATA_HOME="$out/$size"
        fresh
        check "$size" "MOBILE BUTTONS PASS" "$dir/buttons.gd" --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility --disable-vsync --resolution "$size"
    done
fi
echo 'LINEN INTEGRATION PASS'
