#!/usr/bin/env bash
set -Eeuo pipefail

# Stop only the existing Stage 1 application container.
# Preserve odysseus-data, odysseus-internal, the image, and all other containers.
CONTAINER="odysseus-box"
STOP_TIMEOUT=45

die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }
good() { printf '[OK] %s\n' "$*"; }

[[ "$(id -u)" -ne 0 ]] || die "Run as the rootless SteamOS user 'deck', not with sudo."
command -v podman >/dev/null 2>&1 || die "podman is not available."
podman container exists "$CONTAINER" || die "Container '$CONTAINER' does not exist; nothing was changed."

state="$(podman inspect --format '{{.State.Status}}' "$CONTAINER")"
case "$state" in
    exited|stopped|created|configured)
        good "$CONTAINER is already stopped (state: $state)."
        exit 0
        ;;
    running) ;;
    *) die "Unexpected container state '$state'; refusing to stop it." ;;
esac

podman stop --time "$STOP_TIMEOUT" "$CONTAINER" >/dev/null || die "Podman stop failed."
state="$(podman inspect --format '{{.State.Status}}' "$CONTAINER")"
[[ "$state" == "exited" || "$state" == "stopped" ]] || die "Shutdown not confirmed; current state: $state"
good "$CONTAINER stopped. Persistent data and network were left untouched."
