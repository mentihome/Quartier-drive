#!/usr/bin/env bash
# Verify the public debug package. Optional second APK is a local upgrade reference.
set -euo pipefail
sdk="${ANDROID_HOME:?}/build-tools/36.1.0"
apk=${1:?Expected APK path}
"$sdk/apksigner" verify --verbose "$apk"
"$sdk/zipalign" -c -P 16 4 "$apk"
package_info() {
    "$sdk/aapt" dump badging "$1" | sed -n '/^package: /p'
}
info=$(package_info "$apk")
echo "$info"
[[ $info == "package: name='ch.mentihome.quartierdrive' versionCode='5' versionName='0.5.0' "* ]]
python - "$apk" <<'PY'
from pathlib import PurePosixPath
from sys import argv
from zipfile import ZipFile

with ZipFile(argv[1]) as apk:
    paths = {PurePosixPath(name.lower()) for name in apk.namelist() if name.startswith("assets/")}
    roster = {f"assets/cast/{role}{i}.res" for role, count in
              [("adult", 6), ("child", 6), ("guest", 3)] for i in range(count)}
    if {str(path) for path in paths if PurePosixPath("assets/cast") in path.parents} != roster:
        raise SystemExit("Missing or unexpected cast resource")
    public = {"assets/world/mission_registry.json", "assets/world/quartier.json", "assets/world/dialogue.json"}
    if {str(path) for path in paths if path.suffix==".json"} != public:
        raise SystemExit("Unexpected or missing game data in APK")
    for path in paths:
        if any(part.startswith(("private", "neighbors.", "summer_v2.")) or
               part in {"atelier", "tests", "references", "speech"} for part in path.parts):
            raise SystemExit("Local or test data in APK")
        if path.name.startswith(("m01.", "c10.", "c16.")) and ".wav" in path.name:
            raise SystemExit("Unexpected dialogue recording in APK")
        if path.suffix in {".keystore", ".jks", ".pem", ".key", ".blend", ".glb"}:
            raise SystemExit("Unexpected key or model in APK")
PY
if [[ $# -eq 2 ]]; then
    signer() {
        "$sdk/apksigner" verify --print-certs "$1" | sed -n 's/^Signer #1 certificate SHA-256 digest: //p'
    }
    [[ $(package_info "$2") == "package: name='ch.mentihome.quartierdrive' versionCode='4' "* ]]
    certificate=$(signer "$apk")
    [[ -n $certificate && $certificate == "$(signer "$2")" ]]
    echo "Matching debug certificate and package, versionCode 4 -> 5"
fi
sha256sum "$apk"
