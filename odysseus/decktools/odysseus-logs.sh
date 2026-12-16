#!/usr/bin/env bash
set -Eeuo pipefail

CONTAINER="odysseus-box"
TAIL_LINES=100
FOLLOW=0

usage() {
    printf '%s\n' "Usage: odysseus-logs.sh [--tail N] [--follow]"
}
die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

[[ "$(id -u)" -ne 0 ]] || die "Run as the rootless SteamOS user 'deck', not with sudo."
command -v podman >/dev/null 2>&1 || die "podman is not available."

while (($#)); do
    case "$1" in
        --tail)
            (($# >= 2)) || die "--tail requires a number."
            [[ "$2" =~ ^[1-9][0-9]*$ ]] || die "--tail must be a positive integer."
            TAIL_LINES="$2"
            shift 2
            ;;
        --follow|-f)
            FOLLOW=1
            shift
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        *) usage >&2; die "Unknown option: $1" ;;
    esac
done

podman container exists "$CONTAINER" || die "Container '$CONTAINER' does not exist."
if ((FOLLOW)); then
    exec podman logs --tail "$TAIL_LINES" --follow "$CONTAINER"
else
    exec podman logs --tail "$TAIL_LINES" "$CONTAINER"
fi
