#!/usr/bin/env bash
# Only a newly created, throwaway emulator on an isolated GitHub-hosted runner.
# No user device, original signing material, APK or save data leaves this job.
set -euo pipefail
[[ ${GITHUB_ACTIONS:-} == true && ${RUNNER_KIND:-} == github-hosted ]]
[[ -c /dev/kvm && -n ${RUNNER_TEMP:-} && -n ${ANDROID_HOME:-} ]]
work=$(mktemp -d "$RUNNER_TEMP/update.XXXXXX")
base=c507e7498d883fa9c84985547e60067b4f535dcd
git fetch --depth 1 origin "$base"
for label in before after; do
    rev=$base
    if [[ $label == after ]]; then rev=$(git rev-parse HEAD); fi
    mkdir "$work/$label"
    git archive "$rev" game | tar -x -C "$work/$label"
    project="$work/$label/game"
    if [[ $label == before ]]; then
        # The baseline has no icon, which Godot 4.8 reports as an export error.
        # Supply the current launcher artwork only to this temporary APK.
        cp game/icon.svg "$project/icon.svg"
        sed -i '/^config\/name=/a config/icon="res://icon.svg"' "$project/project.godot"
    fi
    # This emulator tests the update path. The downloadable APK stays ARM64.
    sed -i -e 's@architectures/arm64-v8a=true@architectures/arm64-v8a=false@' \
        -e 's@architectures/x86_64=false@architectures/x86_64=true@' "$project/export_presets.cfg"
    godot --headless --path "$project" --editor --import --quit > "$work/$label.import" 2>&1
    godot --headless --path "$project" --export-debug Android "$work/$label.apk" > "$work/$label.build" 2>&1
    if grep 'ERROR:' "$work/$label.import" "$work/$label.build"; then exit 1; fi
    echo "$label $rev"
done
bash tools/check_android.sh "$work/after.apk" "$work/before.apk"
XDG_DATA_HOME="$work/fixture" timeout 90 godot --headless --path "$work/before/game" -s "$PWD/tools/migration_fixture.gd" 2>&1 | tee "$work/generate.log"
if grep -E "ERROR:|SCRIPT ERROR" "$work/generate.log"; then exit 1; fi
seed="$work/fixture/godot/app_userdata/NEIGHBORS/summer_v2.json"
test -s "$seed"
image='system-images;android-30;default;x86_64'
sdkmanager emulator "$image" > "$work/sdk.log"
export ANDROID_AVD_HOME="$work/avd"
mkdir "$ANDROID_AVD_HOME"
echo no | avdmanager create avd --name neighbors_ci --package "$image"
if [[ ! -w /dev/kvm ]]; then
    sudo chgrp "$(id -gn)" /dev/kvm
    sudo chmod g+rw /dev/kvm
fi
[[ -w /dev/kvm ]]
adb start-server
if adb devices | grep -q '^emulator-5580'; then exit 2; fi
# The old swiftshader_indirect mode hits the GLES uniform limit with the
# Godot scene shader. Keep the same AVD, renderer and strict log checks.
# https://developer.android.com/studio/run/emulator-acceleration
if [[ -f "$ANDROID_HOME/emulator/source.properties" ]]; then
    awk '/^Pkg.Revision/{print "Android emulator", $0}' "$ANDROID_HOME/emulator/source.properties"
fi
"$ANDROID_HOME/emulator/emulator" -avd neighbors_ci -port 5580 -no-window -no-snapshot \
    -no-boot-anim -no-audio -gpu lavapipe -memory 3072 -cores 2 > "$work/avd.log" 2>&1 &
emu=$!
trap 'kill "$emu" 2>/dev/null || true' EXIT
device() { adb -s emulator-5580 "$@"; }
for attempt in {1..120}; do
    if ! kill -0 "$emu"; then tail -40 "$work/avd.log"; exit 1; fi
    if [[ $(device shell getprop sys.boot_completed 2>/dev/null | tr -d '\r') == 1 ]]; then break; fi
    sleep 2
done
[[ $(device shell getprop sys.boot_completed | tr -d '\r') == 1 ]]
device emu avd name | grep -q '^neighbors_ci'
device shell dumpsys SurfaceFlinger | awk '/GLES:/{print; found=1} END{if(!found) print "No SurfaceFlinger GLES line"}'
device shell wm size 720x1280
device shell input keyevent 82
device shell settings put secure immersive_mode_confirmations confirmed
pkg=ch.mentihome.quartierdrive
file=files/summer_v2.json
source tools/ci_install.sh
install_test_apk "$work/before.apk"
device shell run-as "$pkg" mkdir -p files
# adb exec-in can disconnect after the first dd block. Run a small,
# self-contained command and wait for its exit before verifying all bytes.
payload=$(base64 -w0 "$seed")
[[ $payload =~ ^[A-Za-z0-9+/]+=*$ && ${#payload} -lt 8000 ]]
device shell -T "run-as $pkg sh -c 'echo $payload | base64 -d > $file'"
device shell -T run-as "$pkg" cat "$file" | cmp - "$seed"
install_test_apk -r "$work/after.apk"
device shell -T run-as "$pkg" cat "$file" | cmp - "$seed"
echo 'APK update retained the original synthetic save byte for byte'
component=$(device shell cmd package resolve-activity --brief "$pkg" | tr -d '\r' | tail -1)
[[ $component == "$pkg/"* ]]
shader_failure=0
for pass in 1 2; do
    # Only this disposable AVD. A successful save can hide a broken 3D shader.
    device logcat -c
    device shell am start -W -n "$component"
    # Android can report "Status: ok" before Godot has drawn its first menu.
    # The emulator can still be in portrait orientation at the first input.
    # Use the real keyboard and touch paths and test the backup before retrying.
    menu_ready=0
    inputs=0
    for attempt in {1..40}; do
        sleep 4
        if ! device shell pidof "$pkg" >/dev/null; then
            echo "Application exited during cold start $pass"
            break
        fi
        if device shell -T run-as "$pkg" cat "$file.bak" > "$work/backup" 2>/dev/null \
                && cmp -s "$seed" "$work/backup" \
                && device logcat -d -s godot:I | grep -F "NEIGHBORS continue save true"; then break; fi
        if (( ! menu_ready )); then
            if ! device logcat -d -s godot:I | grep -F 'NEIGHBORS menu frame '; then continue; fi
            if ! target=$(device logcat -d -s godot:I | menu_target); then
                echo "Waiting for a valid Godot menu centre"
                continue
            fi
            read -r x y <<< "$target"
            echo "Godot continue centre $x $y"
            menu_ready=1
        fi
        # Always try Enter first, regardless of emulator boot time. A fixed
        # tap near the button edge could select New Game after a resize.
        inputs=$((inputs+1))
        if (( inputs % 2 )); then
            device shell input keyevent 66
        else
            device shell input tap "$x" "$y"
        fi
    done
    sleep 2
    device logcat -d -s godot:I AndroidRuntime:E libc:F > "$work/launch-$pass.log"
    if ! check_android_rendering "$work/launch-$pass.log"; then shader_failure=1; fi
    grep -F "NEIGHBORS continue save true" "$work/launch-$pass.log"
    if ! device shell -T run-as "$pkg" cat "$file.bak" > "$work/backup" \
            || ! cmp -s "$seed" "$work/backup"; then
        echo "No matching backup after cold start $pass"
        # Do not print fixture data. Keep the useful engine and crash lines,
        # which may have scrolled out of the tail due to injected input events.
        tail -60 "$work/launch-$pass.log"
        exit 1
    fi
    echo "Verified backup after cold start $pass at attempt $attempt"
    if [[ $pass == 1 ]]; then
        # Continue from the migrated M01 checkpoint. A second Back must
        # offer a choice. Only an explicit click may end this session.
        device shell input keyevent 4
        for pause_wait in {1..30}; do
            sleep 2
            if device logcat -d -s godot:I | grep -F 'NEIGHBORS pause open'; then break; fi
        done
        device logcat -d -s godot:I | grep -F 'NEIGHBORS pause open'
        device shell input keyevent 4
        target=""
        for choice_wait in {1..30}; do
            sleep 2
            if target=$(device logcat -d -s godot:I | sed -n 's/NEIGHBORS exit target /NEIGHBORS menu target /p' | menu_target); then break; fi
        done
        [[ -n $target ]]
        device shell pidof "$pkg" >/dev/null
        read -r x y <<< "$target"
        device shell input tap "$x" "$y"
        for exit_wait in {1..30}; do
            sleep 2
            if device logcat -d -s godot:I | grep -F 'EXIT PASS'; then break; fi
        done
        device logcat -d -s godot:I AndroidRuntime:E libc:F > "$work/exit.log"
        grep -F 'EXIT PASS' "$work/exit.log"
        check_android_rendering "$work/exit.log"
        device shell -T run-as "$pkg" cat "$file.bak" > "$work/exit-backup"
        python3 - "$work/exit-backup" <<'PY'
import json, sys
with open(sys.argv[1]) as fp:
    data = json.load(fp)
assert data["summer"]["step"] == 6 and data["selected"] == 2
assert data["summer"]["wallet"][2] == 137 and data["summer"]["seen"] == [0, 1]
print("ANDROID EXIT BACKUP PASS")
PY
    fi
    device shell am force-stop "$pkg"
    seed="$work/saved-$pass"
    device shell -T run-as "$pkg" cat "$file" > "$seed"
    python3 - "$seed" <<'PY'
import json
import sys
with open(sys.argv[1]) as fp:
    data = json.load(fp)
assert data["ground_revision"] == 1 and data["selected"] == 2
assert data["summer"]["step"] == 6 and data["summer"]["wallet"][2] == 137
assert data["summer"]["seen"] == [0, 1]
print("UPGRADE PASS, restored step 6, selected 2, wallet 137, seen [0,1]")
PY
done
exit "$shader_failure"
