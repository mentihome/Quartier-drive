# Only called with the isolated emulator's device() from ci_upgrade.sh.
# A completed Android boot does not guarantee the package service is ready.
# Push the whole file before talking to pm. A broken streaming pipe must
# never result in clearing app data or reinstalling a partially applied update.
install_test_apk() {
    local attempt path
    for attempt in {1..30}; do
        if path=$(device shell pm path android 2>/dev/null) && [[ $path == package:/* ]]; then
            device install --no-streaming --no-incremental "$@"
            return $?
        fi
        sleep 2
    done
    echo 'Android package manager did not become ready' >&2
    return 1
}

# Never print a complete boot log or a save file on the successful path.
check_android_rendering() {
    local log=$1
    if [[ ! -s $log ]] || ! grep -Eq 'NEIGHBORS menu frame gl_compatibility lights 8[[:space:]]*$' "$log"; then
        echo 'Missing Android menu frame with the expected graphics profile' >&2
        return 1
    fi
    if grep -Ei 'Program linking failed|GL_MAX_FRAGMENT_UNIFORM_VECTORS|shader compilation failed|SCRIPT ERROR:|FATAL EXCEPTION:' "$log"; then
        echo 'Android launch reported rendering or runtime errors' >&2
        return 1
    fi
    echo 'Android startup log checked for shader and script failures'
}

# Accept only the two debug coordinates within the 1280 × 720 emulator.
menu_target() {
    local line
    line=$(tr -d '\r' | grep -F 'NEIGHBORS menu target ' | tail -1) || return 1
    [[ $line =~ NEIGHBORS\ menu\ target\ ([1-9][0-9]{0,3})\ ([1-9][0-9]{0,2})$ ]] || return 1
    local x=${BASH_REMATCH[1]} y=${BASH_REMATCH[2]}
    (( x < 1280 && y < 720 )) || return 1
    printf '%d %d\n' "$x" "$y"
}
