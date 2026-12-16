#!/usr/bin/env bash
# Odysseus Stage 1: restricted core UI/auth bootstrap.
set -Eeuo pipefail
umask 077
readonly KERNEL="7.2.15-valve1-nofrl-1-neptune-72-g904927b2f2ed"
readonly PODMAN_VERSION="6.0.2"
readonly PARENT_MAP="0:1000:1;1:100000:65536"
readonly EFFECTIVE_MAP="0:1:999;999:1001:1;1000:1000:1;1001:1002:64535"
readonly SOURCE_COMMIT="0c0309a147b96bdae32bd158464147be22be5c75"
readonly IMAGE="ghcr.io/odysseus-dev/odysseus@sha256:4837cfad77b313133951a184f7cec2cf19ed4221a9ccd391f2b7f32adc66e1b6"
readonly NAME="odysseus-box" VOLUME="odysseus-data" NETWORK="odysseus-internal"
readonly ROOT="/home/deck/odysseus-box"
readonly ENV_FILE="$ROOT/config/stage1.env"
readonly PORT=7011

[[ "$(id -un)" == deck && "$HOME" == /home/deck ]] || { echo "STOP: run as deck."; exit 1; }
mkdir -p "$HOME/Desktop"
readonly REPORT="$HOME/Desktop/odysseus_stage1_install_$(date +%Y%m%d_%H%M%S).txt"
[[ ! -e "$REPORT" ]] || { echo "STOP: report exists."; exit 1; }
: > "$REPORT"; chmod 600 "$REPORT"
CONTAINER_STARTED=0 KEEP_RUNNING=0
on_error() {
  local rc=$?; trap - ERR
  echo "STAGE 1 FAILED ($rc); no broad cleanup."
  if [[ "$CONTAINER_STARTED" == 1 && "$KEEP_RUNNING" != 1 ]]; then podman stop --time 45 "$NAME" || true; fi
  echo "Report: $REPORT"; exit "$rc"
}
on_signal() {
  trap - INT TERM HUP
  echo "STAGE 1 INTERRUPTED ($1)."
  if [[ "$CONTAINER_STARTED" == 1 && "$KEEP_RUNNING" != 1 ]]; then podman stop --time 45 "$NAME" || true; fi
  echo "Report: $REPORT"; exit 130
}
trap on_error ERR
trap 'on_signal INT' INT
trap 'on_signal TERM' TERM
trap 'on_signal HUP' HUP

main() {
  echo "===== ODYSSEUS STAGE 1 ====="; date --iso-8601=seconds; echo "Report: $REPORT"
  [[ "$(uname -m)" == x86_64 ]] || { echo "STOP: architecture drift."; return 1; }
  grep -Eq '^VERSION_ID="?3\.9\.8"?$' /etc/os-release || { echo "STOP: SteamOS version drift."; return 1; }
  [[ "$(uname -r)" == "$KERNEL" ]] || { echo "STOP: kernel drift."; return 1; }
  [[ "$(podman version --format '{{.Client.Version}}')" == "$PODMAN_VERSION" ]] || { echo "STOP: Podman version drift."; return 1; }
  [[ "$(podman info --format '{{.Host.Security.Rootless}}')" == true ]] || { echo "STOP: Podman not rootless."; return 1; }

  local uid_map gid_map free_kib
  uid_map="$(podman unshare cat /proc/self/uid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  gid_map="$(podman unshare cat /proc/self/gid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  [[ "$uid_map" == "$PARENT_MAP" && "$gid_map" == "$PARENT_MAP" ]] || { echo "STOP: parent MAP-F drift."; return 1; }
  command -v curl >/dev/null; command -v ss >/dev/null; command -v python3 >/dev/null
  free_kib="$(df -Pk "$HOME" | awk 'NR==2 {print $4}')"
  [[ "$free_kib" =~ ^[0-9]+$ && "$free_kib" -ge 8388608 ]] || { echo "STOP: less than 8 GiB free."; return 1; }
  if podman container exists "$NAME"; then echo "STOP: container name occupied; inspect it before proceeding."; return 1; fi
  if [[ -e "$ROOT" ]]; then
    [[ -d "$ROOT" && ! -L "$ROOT" && "$(stat -c '%u:%g:%a' "$ROOT")" == "1000:1000:700" ]] || { echo "STOP: existing project root does not match the expected partial Stage 1 state."; return 1; }
    [[ -f "$ENV_FILE" && ! -L "$ENV_FILE" && "$(stat -c '%u:%g:%a' "$ENV_FILE")" == "1000:1000:600" ]] || { echo "STOP: existing Stage 1 env file is missing or has unexpected ownership/mode."; return 1; }
    [[ -d "$ROOT/config" && -d "$ROOT/reports" && -d "$ROOT/backups" ]] || { echo "STOP: existing Stage 1 directory structure is incomplete."; return 1; }
    echo "Reusing verified partial Stage 1 project directory."
  fi
  if podman volume exists "$VOLUME"; then
    local volume_mountpoint
    volume_mountpoint="$(podman volume inspect --format '{{.Mountpoint}}' "$VOLUME")"
    [[ "$(podman unshare stat -c '%u:%g' "$volume_mountpoint")" == "1000:1000" ]] || { echo "STOP: existing volume ownership mismatch."; return 1; }
    echo "Reusing verified Stage 1 volume."
  fi
  if podman network exists "$NETWORK"; then
    [[ "$(podman network inspect --format '{{.Internal}}' "$NETWORK")" == true ]] || { echo "STOP: existing network is not internal."; return 1; }
    echo "Reusing verified internal Stage 1 network."
  fi
  if ss -H -ltn "sport = :$PORT" | grep -q .; then echo "STOP: port occupied."; return 1; fi
  printf 'Kernel=%s Podman=%s UID-map=%s GID-map=%s Free-KiB=%s\n' "$KERNEL" "$PODMAN_VERSION" "$uid_map" "$gid_map" "$free_kib"

  if podman image exists "$IMAGE"; then echo "Image digest already present."
  else podman pull "$IMAGE"; fi
  export SOURCE_COMMIT
  podman image inspect "$IMAGE" | python3 -c '
import json,os,sys
d=json.load(sys.stdin)[0]
e=dict(x.split("=",1) for x in d.get("Config",{}).get("Env",[]) if "=" in x)
print("Image arch:",d.get("Architecture"),"source:",e.get("ODYSSEUS_SOURCE_COMMIT"))
if d.get("Architecture")!="amd64" or e.get("ODYSSEUS_SOURCE_COMMIT")!=os.environ["SOURCE_COMMIT"]: raise SystemExit("STOP: image mismatch")
'

  if [[ ! -e "$ROOT" ]]; then
    install -d -m 700 "$ROOT" "$ROOT/config" "$ROOT/reports" "$ROOT/backups"
    cat > "$ENV_FILE" <<'ENV'
TZ=Europe/Paris
PYTHONUNBUFFERED=1
AUTH_ENABLED=true
LOCALHOST_BYPASS=false
ALLOWED_ORIGINS=http://127.0.0.1:7011,http://localhost:7011
ODYSSEUS_ADMIN_USER=admin
ODYSSEUS_DATA_DIR=/app/data
DATABASE_URL=sqlite:////app/data/app.db
ODYSSEUS_DISABLE_MCP=1
ODYSSEUS_BROWSER_MCP_REQUIRE_CACHE=1
ODYSSEUS_INPROCESS_POLLERS=0
ODYSSEUS_INPROCESS_TASKS=0
ODYSSEUS_STARTUP_WARMUPS=0
ODYSSEUS_TOOL_INDEX_PREWARM=0
ODYSSEUS_REQUIRE_TOOL_INDEX_READY=0
ODYSSEUS_ENABLE_HOST_DOCKER=false
ODYSSEUS_TOOL_APPROVAL_GATE=true
CHROMADB_HOST=127.0.0.1
CHROMADB_PORT=8100
CHROMADB_CONNECT_TIMEOUT=0.2
ENV
    chmod 600 "$ENV_FILE"
  fi
  if podman volume exists "$VOLUME"; then
    echo "Keeping existing Stage 1 volume."
  else
    podman volume create --uid 1000 --gid 1000 "$VOLUME"
  fi
  if podman network exists "$NETWORK"; then
    echo "Keeping existing internal Stage 1 network."
  else
    podman network create --internal "$NETWORK"
  fi
  [[ "$(podman network inspect --format '{{.Internal}}' "$NETWORK")" == true ]] || { echo "STOP: network not internal."; return 1; }

  local -a maps tmpfs
  maps=(--uidmap 0:1:1 --uidmap 1:2:998 --uidmap 999:1001:1 --uidmap 1000:1000:1 --uidmap 1001:1002:64535
        --gidmap 0:1:1 --gidmap 1:2:998 --gidmap 999:1001:1 --gidmap 1000:1000:1 --gidmap 1001:1002:64535)
  tmpfs=(--tmpfs /tmp:rw,nosuid,nodev,noexec,size=256m,mode=1777
    --mount type=tmpfs,destination=/app/logs,tmpfs-size=16m,tmpfs-mode=0755,U=true,nosuid,nodev,noexec
    --mount type=tmpfs,destination=/app/.ssh,tmpfs-size=4m,tmpfs-mode=0700,U=true,nosuid,nodev,noexec
    --mount type=tmpfs,destination=/app/.local,tmpfs-size=16m,tmpfs-mode=0755,U=true,nosuid,nodev,noexec
    --mount type=tmpfs,destination=/app/.cache,tmpfs-size=128m,tmpfs-mode=0755,U=true,nosuid,nodev,noexec
    --mount type=tmpfs,destination=/app/.npm,tmpfs-size=16m,tmpfs-mode=0755,U=true,nosuid,nodev,noexec
    --mount type=tmpfs,destination=/app/bin,tmpfs-size=8m,tmpfs-mode=0755,U=true,nosuid,nodev,noexec
    --mount type=tmpfs,destination=/app/.config,tmpfs-size=8m,tmpfs-mode=0755,U=true,nosuid,nodev,noexec
    --mount type=tmpfs,destination=/app/llama.cpp,tmpfs-size=8m,tmpfs-mode=0755,U=true,nosuid,nodev,noexec
    --mount type=tmpfs,destination=/app/services/cache/search,tmpfs-size=16m,tmpfs-mode=0755,U=true,nosuid,nodev,noexec)
  podman create --pull=never --name "$NAME" --label io.odysseus.project=odysseus-box --label io.odysseus.stage=stage1 \
    --user 1000:1000 "${maps[@]}" --read-only --read-only-tmpfs=false --cap-drop=ALL --security-opt=no-new-privileges \
    --network="$NETWORK" --publish "127.0.0.1:$PORT:7000" --memory=2147483648b --memory-swap=2148532224b --cpus=2 --pids-limit=128 \
    --restart=no --stop-timeout=45 --volume "$VOLUME:/app/data:rw,noexec,nosuid,nodev,nocopy" \
    "${tmpfs[@]}" --env-file "$ENV_FILE" "$IMAGE"
  podman inspect --format 'USER={{.Config.User}} RO={{.HostConfig.ReadonlyRootfs}} CAPDROP={{.HostConfig.CapDrop}} NETWORK={{.HostConfig.NetworkMode}} MEM={{.HostConfig.Memory}} SWAP={{.HostConfig.MemorySwap}} PIDS={{.HostConfig.PidsLimit}} PORTS={{json .HostConfig.PortBindings}} BINDS={{json .HostConfig.Binds}}' "$NAME"

  podman start "$NAME"; CONTAINER_STARTED=1
  local healthy=0
  for _ in {1..40}; do
    if curl --noproxy '*' -fsS --max-time 3 "http://127.0.0.1:$PORT/api/health" >/dev/null 2>&1; then healthy=1; break; fi
    sleep 3
  done
  [[ "$healthy" == 1 ]] || { echo "STOP: health endpoint not ready."; return 1; }
  local admin_meta effective_uid effective_gid status root_opts data_opts
  admin_meta="$(podman exec "$NAME" stat -c '%a:%u:%g' /app/data/.initial_admin_password)"
  [[ "$admin_meta" == "600:1000:1000" ]] || { echo "STOP: admin password file mode/owner mismatch."; return 1; }
  [[ "$(podman exec "$NAME" id -u)" == 1000 && "$(podman exec "$NAME" id -g)" == 1000 ]] || { echo "STOP: process identity mismatch."; return 1; }
  effective_uid="$(podman exec "$NAME" cat /proc/self/uid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  effective_gid="$(podman exec "$NAME" cat /proc/self/gid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  [[ "$effective_uid" == "$EFFECTIVE_MAP" && "$effective_gid" == "$EFFECTIVE_MAP" ]] || { echo "STOP: effective MAP-F mismatch."; return 1; }
  status="$(podman exec "$NAME" grep -E '^(CapEff|NoNewPrivs):' /proc/self/status)"
  grep -qE '^CapEff:[[:space:]]*0+$' <<<"$status" || { echo "STOP: CapEff is not zero."; return 1; }
  grep -qE '^NoNewPrivs:[[:space:]]*1$' <<<"$status" || { echo "STOP: NoNewPrivs is not set."; return 1; }
  root_opts="$(podman exec "$NAME" awk '$5=="/" {print $6; exit}' /proc/self/mountinfo)"
  [[ ",$root_opts," == *",ro,"* ]] || { echo "STOP: root filesystem writable."; return 1; }
  data_opts="$(podman exec "$NAME" awk '$5=="/app/data" {print $6; exit}' /proc/self/mountinfo)"
  [[ ",$data_opts," == *",rw,"* && ",$data_opts," == *",noexec,"* && ",$data_opts," == *",nosuid,"* && ",$data_opts," == *",nodev,"* ]] || { echo "STOP: data volume flags mismatch."; return 1; }
  check_tmpfs() {
    local target="$1" opts
    opts="$(podman exec "$NAME" awk -v p="$target" '$5==p {print $6; exit}' /proc/self/mountinfo)"
    [[ -n "$opts" && ",$opts," == *",rw,"* && ",$opts," == *",noexec,"* && ",$opts," == *",nosuid,"* && ",$opts," == *",nodev,"* ]] || { echo "STOP: tmpfs flags missing at $target."; return 1; }
  }
  for target in /tmp /app/logs /app/.ssh /app/.local /app/.cache /app/.npm /app/bin /app/.config /app/llama.cpp /app/services/cache/search; do check_tmpfs "$target"; done
  if podman exec "$NAME" sh -c 'touch /dev/shm/.stage1-test' >/dev/null 2>&1; then echo "STOP: /dev/shm writable."; return 1; fi
  if podman exec "$NAME" sh -c 'touch /var/tmp/.stage1-test' >/dev/null 2>&1; then echo "STOP: /var/tmp writable."; return 1; fi

  local mem_max swap_max cpu_max pids_max
  mem_max="$(podman exec "$NAME" cat /sys/fs/cgroup/memory.max)"
  swap_max="$(podman exec "$NAME" cat /sys/fs/cgroup/memory.swap.max)"
  cpu_max="$(podman exec "$NAME" cat /sys/fs/cgroup/cpu.max)"
  pids_max="$(podman exec "$NAME" cat /sys/fs/cgroup/pids.max)"
  [[ "$mem_max" == 2147483648 && "$swap_max" == 1048576 && "$cpu_max" == "200000 100000" && "$pids_max" == 128 ]] || { echo "STOP: cgroup limits mismatch."; return 1; }
  if podman exec "$NAME" python3 -c 'import socket; s=socket.socket(); s.settimeout(3); s.connect(("1.1.1.1",443))' >/dev/null 2>&1; then echo "STOP: public egress works."; return 1; fi
  local listener
  listener="$(ss -H -ltn "sport = :$PORT" | awk '{print $4}')"
  [[ "$listener" == "127.0.0.1:$PORT" ]] || { echo "STOP: host listener is not loopback-only."; return 1; }

  local marker readback
  marker="stage1-persistence-$(date +%s)-$$"
  podman exec "$NAME" sh -c 'printf "%s" "$1" > /app/data/.stage1-persistence-check' sh "$marker"
  podman stop --time 45 "$NAME"; CONTAINER_STARTED=0
  podman start "$NAME"; CONTAINER_STARTED=1
  healthy=0
  for _ in {1..40}; do
    if curl --noproxy '*' -fsS --max-time 3 "http://127.0.0.1:$PORT/api/health" >/dev/null 2>&1; then healthy=1; break; fi
    sleep 3
  done
  [[ "$healthy" == 1 ]] || { echo "STOP: health failed after restart."; return 1; }
  readback="$(podman exec "$NAME" cat /app/data/.stage1-persistence-check)"
  [[ "$readback" == "$marker" ]] || { echo "STOP: persistence readback failed."; return 1; }
  podman exec "$NAME" rm -f /app/data/.stage1-persistence-check

  echo "PASS: restricted core UI/auth container running at http://127.0.0.1:7011/"
  echo "Container=$NAME Volume=$VOLUME (preserve) Network=$NETWORK"
  echo "Manual stop: podman stop --time 45 $NAME"
  echo "Manual start: podman start $NAME"
  echo "Initial admin username: admin"
  echo "Retrieve one-time password locally before first login; never paste it into reports:"
  echo "podman exec --user 1000:1000 $NAME cat /app/data/.initial_admin_password"
  KEEP_RUNNING=1
  echo "REPORT=$REPORT"
}
main 2>&1 | tee -a "$REPORT"
