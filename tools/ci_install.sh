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
