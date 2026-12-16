#!/usr/bin/env bash
set -Eeuo pipefail

CONTAINER="odysseus-box"
HEALTH_URL="http://127.0.0.1:7011/api/health"

die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

[[ "$(id -u)" -ne 0 ]] || die "Run as the rootless SteamOS user 'deck', not with sudo."
command -v podman >/dev/null 2>&1 || die "podman is not available."
command -v curl >/dev/null 2>&1 || die "curl is not available."
podman container exists "$CONTAINER" || die "Container '$CONTAINER' does not exist."

state="$(podman inspect --format '{{.State.Status}}' "$CONTAINER")"
[[ "$state" == "running" ]] || die "$CONTAINER is not running (state: $state)."

printf 'Checking Odysseus liveness at %s ...\n' "$HEALTH_URL"
curl --silent --show-error --fail --max-time 5 "$HEALTH_URL" || die "Liveness request failed."
printf '\n[OK] Liveness endpoint returned HTTP success.\n'
printf '%s\n' "Note: /api/health is a liveness check, not authenticated application readiness."
