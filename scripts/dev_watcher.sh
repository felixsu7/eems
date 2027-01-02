#!/usr/bin/env bash
set -u

pids=()

watch_code() {
    while true; do
        rc=0
        find app/src/main/java -name '*.java' | entr -d -r ./scripts/run.sh || rc=$?
        [ "$rc" -eq 2 ] || break
    done
}

watch_resources() {
    while true; do
        rc=0
        find app/src/main/resources -type f \
            | entr -d -p curl -sf -X POST http://127.0.0.1:7070/__reload || rc=$?
        [ "$rc" -eq 2 ] || break
    done
}

cleanup() {
    trap - INT TERM EXIT
    for pid in "${pids[@]}"; do
        kill -TERM -- "-$pid" 2>/dev/null || kill -TERM "$pid" 2>/dev/null || true
    done
    wait 2>/dev/null || true
}
trap cleanup INT TERM EXIT

# Start each watcher in its own process group (requires job-style/setsid or plain bg)
watch_code &
pids+=("$!")

watch_resources &
pids+=("$!")

wait

