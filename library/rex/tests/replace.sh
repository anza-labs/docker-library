#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Run against a locally built Rex image. No provider credentials needed.
set -eu
image=${1:?usage: replace.sh IMAGE}
tmp=$(mktemp -d)
volume=$(docker volume create)
container=
cleanup() {
    if [ -n "$container" ]; then docker rm -fv "$container" >/dev/null || :; fi
    docker volume rm "$volume" >/dev/null
    rm -rf "$tmp"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
tr -d '-' </proc/sys/kernel/random/uuid >"$tmp/machine-id"
chmod 444 "$tmp/machine-id"
home=$(docker run --rm --entrypoint sh "$image" -ec 'test "$(id -u)" != 0; printf %s "$HOME"')
start() {
    container=$(docker run -d --network none \
        --mount "type=volume,source=$volume,target=$home" \
        --mount "type=bind,source=$tmp/machine-id,target=/etc/machine-id,readonly" "$image")
    n=0
    until docker exec -e REX_AUTOSTART=0 "$container" rex ls >/dev/null 2>&1; do
        n=$((n + 1))
        if [ "$n" -ge 20 ]; then docker logs "$container"; return 1; fi
        sleep 1
    done
}
start
docker exec "$container" sh -ec 'id -u >"$HOME/.rex-replacement-smoke"'
docker stop "$container" >/dev/null
docker rm -v "$container" >/dev/null
container=
start
docker exec "$container" sh -ec 'test "$(id -u)" = "$(cat "$HOME/.rex-replacement-smoke")"'
