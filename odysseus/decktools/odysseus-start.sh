#!/usr/bin/env bash
set -Eeuo pipefail

# Start the existing Stage 1 container only. Never create, replace, or remove resources.
CONTAINER="odysseus-box"
HEALTH_URL="http://127.0.0.1:7011/api/health"
WAIT_SECONDS=30

die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }
good() { printf '[OK] %s\n' "$*"; }

[[ "$(id -u)" -ne 0 ]] || die "Run as the rootless SteamOS user 'deck', not with sudo."
command -v podman >/dev/null 2>&1 || die "podman is not available."
command -v curl >/dev/null 2>&1 || die "curl is not available."
podman container exists "$CONTAINER" || die "Container '$CONTAINER' does not exist; refusing to create or recreate it."

state="$(podman inspect --format '{{.State.Status}}' "$CONTAINER")"
case "$state" in
    running) good "$CONTAINER is already running." ;;
    exited|created|configured)
        podman start "$CONTAINER" >/dev/null || die "Podman could not start $CONTAINER."
        good "Started $CONTAINER."
        ;;
    *) die "Unexpected container state '$state'; no action taken." ;;
esac

for ((elapsed=0; elapsed<WAIT_SECONDS; elapsed++)); do
    state="$(podman inspect --format '{{.State.Status}}' "$CONTAINER" 2>/dev/null || printf 'unknown')"
    [[ "$state" == "running" ]] || die "$CONTAINER left the running state (state: $state). Inspect: podman logs $CONTAINER"
    if curl --silent --show-error --fail --max-time 3 "$HEALTH_URL" >/dev/null 2>&1; then
        good "Odysseus liveness endpoint is healthy: $HEALTH_URL"
        printf 'UI: http://127.0.0.1:7011/\n'
        exit 0
    fi
    sleep 1
done

printf '[ERROR] Container is running, but health was not confirmed within %s seconds.\n' "$WAIT_SECONDS" >&2
printf 'Inspect with: podman logs --tail 100 %s\n' "$CONTAINER" >&2
exit 1
