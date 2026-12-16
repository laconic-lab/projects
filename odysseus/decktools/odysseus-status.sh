#!/usr/bin/env bash
set -Eeuo pipefail

CONTAINER="odysseus-box"
HEALTH_URL="http://127.0.0.1:7011/api/health"

die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

[[ "$(id -u)" -ne 0 ]] || die "Run as the rootless SteamOS user 'deck', not with sudo."
command -v podman >/dev/null 2>&1 || die "podman is not available."

printf '%s\n' "ODYSSEUS — STAGE 1 STATUS" "----------------------------------------"
if ! podman container exists "$CONTAINER"; then
    printf '[ERROR] Container %s does not exist.\n' "$CONTAINER"
    exit 2
fi

podman inspect --format 'Container: {{.Name}}
State:     {{.State.Status}}
Image:     {{.ImageName}}
Networks:  {{range $name, $network := .NetworkSettings.Networks}}{{$name}} {{end}}
Mounts:    {{range .Mounts}}{{.Name}} -> {{.Destination}} ({{.Type}}) {{end}}
Ports:     {{json .NetworkSettings.Ports}}' "$CONTAINER"

state="$(podman inspect --format '{{.State.Status}}' "$CONTAINER")"
if [[ "$state" == "running" ]]; then
    printf 'Liveness:  '
    if command -v curl >/dev/null 2>&1 && curl --silent --show-error --fail --max-time 3 "$HEALTH_URL" >/dev/null 2>&1; then
        printf 'HEALTHY (%s)\n' "$HEALTH_URL"
    else
        printf 'NOT CONFIRMED (container is running; endpoint unavailable)\n'
    fi
else
    printf 'Liveness:  NOT CHECKED (container is not running)\n'
fi

printf '%s\n' "----------------------------------------"
printf '%s\n' "Persistent volume and network are status-only; this script never changes them."
