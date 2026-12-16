#!/usr/bin/env bash
# Odysseus Stage 1 — restricted core UI/auth bootstrap.
# No sudo, Distrobox, host mounts, host sockets, devices, external egress or autostart.
set -Eeuo pipefail
umask 077

readonly EXPECTED_STEAMOS_VERSION="3.9.8"
readonly EXPECTED_KERNEL="7.2.15-valve1-nofrl-1-neptune-72-g904927b2f2ed"
readonly EXPECTED_PODMAN="6.0.2"
readonly EXPECTED_PARENT_MAP="0:1000:1;1:100000:65536"
readonly EXPECTED_SOURCE_COMMIT="0c0309a147b96bdae32bd158464147be22be5c75"
readonly EXPECTED_EFFECTIVE_MAP="0:1:999;999:1001:1;1000:1000:1;1001:1002:64535"
readonly IMAGE_REF="ghcr.io/odysseus-dev/odysseus@sha256:4837cfad77b313133951a184f7cec2cf19ed4221a9ccd391f2b7f32adc66e1b6"
readonly CONTAINER="odysseus-box"
readonly VOLUME="odysseus-data"
readonly NETWORK="odysseus-internal"
readonly PROJECT_ROOT="/home/deck/odysseus-box"
readonly ENV_FILE="$PROJECT_ROOT/config/stage1.env"
readonly PORT="7011"

if [[ "$(id -un)" != "deck" || "$HOME" != "/home/deck" ]]; then
  printf 'STOP: run as deck with HOME=/home/deck.\n' >&2
  exit 1
fi

mkdir -p "$HOME/Desktop"
readonly REPORT="$HOME/Desktop/odysseus_stage1_install_$(date +%Y%m%d_%H%M%S).txt"
if [[ -e "$REPORT" ]]; then
  printf 'STOP: refusing to overwrite report: %s\n' "$REPORT" >&2
  exit 1
fi
: > "$REPORT"
chmod 600 "$REPORT"

CONTAINER_STARTED=0
KEEP_RUNNING=0
on_error() {
  local rc=$?
  printf '\nSTAGE 1 FAILED (exit %s). No broad cleanup will be attempted.\n' "$rc"
  if [[ "$CONTAINER_STARTED" == "1" && "$KEEP_RUNNING" != "1" ]]; then
    printf 'Stopping only the exact Stage 1 container after failed acceptance...\n'
    podman stop --time 45 "$CONTAINER" || true
  fi
  printf 'Preserved report: %s\n' "$REPORT"
  exit "$rc"
}
on_signal() {
  local sig="$1"
  printf "\\nSTAGE 1 INTERRUPTED (%s).\\n" "$sig"
  if [[ "$CONTAINER_STARTED" == "1" && "$KEEP_RUNNING" != "1" ]]; then
    podman stop --time 45 "$CONTAINER" || true
  fi
  printf "Preserved report: %s\\n" "$REPORT"
  exit 130
}
trap 'on_signal INT' INT
trap 'on_signal TERM' TERM
trap 'on_signal HUP' HUP
trap on_error ERR

main() {
  printf '===== ODYSSEUS STAGE 1 — RESTRICTED CORE BOOTSTRAP =====\n'
  printf 'Date: %s\n' "$(date --iso-8601=seconds)"
  printf 'Report: %s\n' "$REPORT"
  printf 'Scope: core UI/auth only; internal no-egress; loopback-only; manual lifecycle.\n\n'

  printf '===== 1. HOST AND ROOTLESS PODMAN PREFLIGHT =====\n'
  [[ "$(uname -m)" == "x86_64" ]] || { echo "STOP: expected x86_64 host."; return 1; }
  grep -Eq '^VERSION_ID="?3\.9\.8"?$' /etc/os-release || {
    echo "STOP: SteamOS build differs from the reviewed baseline."; return 1;
  }
  [[ "$(uname -r)" == "$EXPECTED_KERNEL" ]] || {
    echo "STOP: kernel differs from the reviewed baseline."; return 1;
  }
  [[ "$(podman version --format '{{.Client.Version}}')" == "$EXPECTED_PODMAN" ]] || {
    echo "STOP: Podman version differs from the reviewed baseline."; return 1;
  }
  [[ "$(podman info --format '{{.Host.Security.Rootless}}')" == "true" ]] || {
    echo "STOP: Podman is not running rootless."; return 1;
  }

  local uid_map gid_map free_kib
  uid_map="$(podman unshare cat /proc/self/uid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  gid_map="$(podman unshare cat /proc/self/gid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  [[ "$uid_map" == "$EXPECTED_PARENT_MAP" && "$gid_map" == "$EXPECTED_PARENT_MAP" ]] || {
    echo "STOP: rootless parent UID/GID map differs from the accepted MAP-F basis."; return 1;
  }

  command -v curl >/dev/null
  command -v ss >/dev/null
  command -v python3 >/dev/null
  free_kib="$(df -Pk "$HOME" | awk 'NR==2 {print $4}')"
  [[ "$free_kib" =~ ^[0-9]+$ && "$free_kib" -ge 8388608 ]] || {
    echo "STOP: less than 8 GiB free on the project filesystem."; return 1;
  }

  [[ ! -e "$PROJECT_ROOT" ]] || {
    echo "STOP: project root already exists; preserve and inspect it before proceeding."; return 1;
  }
  if podman container exists "$CONTAINER"; then echo "STOP: container name already exists."; return 1; fi
  if podman volume exists "$VOLUME"; then echo "STOP: volume name already exists."; return 1; fi
  if podman network exists "$NETWORK"; then echo "STOP: network name already exists."; return 1; fi
  if ss -H -ltn "sport = :$PORT" | grep -q .; then
    echo "STOP: host port 7011 is already occupied."; return 1;
  fi

  printf 'SteamOS version: %s\n' "$EXPECTED_STEAMOS_VERSION"
  printf 'Kernel: %s\n' "$EXPECTED_KERNEL"
  printf 'Podman: %s (rootless)\n' "$EXPECTED_PODMAN"
  printf 'Parent UID map: %s\n' "$uid_map"
  printf 'Parent GID map: %s\n' "$gid_map"
  printf 'Free project filesystem: %s KiB\n' "$free_kib"
  printf 'Resource names and loopback port: available\n\n'

  printf '===== 2. PULL AND VERIFY IMMUTABLE IMAGE =====\n'
  if podman image exists "$IMAGE_REF"; then
    echo "Exact image digest is already present; pull skipped."
  else
    podman pull "$IMAGE_REF"
  fi

  export EXPECTED_SOURCE_COMMIT
  podman image inspect "$IMAGE_REF" | python3 -c '
import json, os, sys
d = json.load(sys.stdin)[0]
env = dict(item.split("=", 1) for item in d.get("Config", {}).get("Env", []) if "=" in item)
arch = d.get("Architecture")
source = env.get("ODYSSEUS_SOURCE_COMMIT")
print("Image architecture:", arch)
print("Embedded source commit:", source)
if arch != "amd64":
    raise SystemExit("STOP: pulled image is not linux/amd64")
if source != os.environ["EXPECTED_SOURCE_COMMIT"]:
    raise SystemExit("STOP: embedded source commit does not match the reviewed commit")
'
  printf 'Image reference: %s\n\n' "$IMAGE_REF"

  printf '===== 3. CREATE PROJECT ROOT AND NON-SECRET CONFIG =====\n'
  install -d -m 700 "$PROJECT_ROOT" "$PROJECT_ROOT/config" "$PROJECT_ROOT/reports" "$PROJECT_ROOT/backups"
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
  echo "Project root and non-secret Stage 1 environment file created."

  printf '\n===== 4. CREATE ONLY THE APPROVED VOLUME AND INTERNAL NETWORK =====\n'
  podman volume create --uid 1000 --gid 1000 "$VOLUME"
  podman network create --internal "$NETWORK"
  [[ "$(podman network inspect --format '{{.Internal}}' "$NETWORK")" == "true" ]] || {
    echo "STOP: created network is not marked internal."; return 1;
  }

  printf '\n===== 5. CREATE RESTRICTED CONTAINER =====\n'
  podman create \
    --pull=never \
    --name "$CONTAINER" \
    --label io.odysseus.project=odysseus-box \
    --label io.odysseus.stage=stage1 \
    --user 1000:1000 \
    --uidmap 0:1:1 \
    --uidmap 1:2:998 \
    --uidmap 999:1001:1 \
    --uidmap 1000:1000:1 \
    --uidmap 1001:1002:64535 \
    --gidmap 0:1:1 \
    --gidmap 1:2:998 \
    --gidmap 999:1001:1 \
    --gidmap 1000:1000:1 \
    --gidmap 1001:1002:64535 \
    --read-only \
    --read-only-tmpfs=false \
    --cap-drop=ALL \
    --security-opt=no-new-privileges \
    --network="$NETWORK" \
    --publish "127.0.0.1:$PORT:7000" \
    --memory=2147483648b \
    --cpus=2 \
    --memory-swap=2148532224b \
    --pids-limit=128 \
    --restart=no \
    --stop-timeout=45 \
    --volume "$VOLUME:/app/data:rw,noexec,nosuid,nodev,nocopy" \
    --tmpfs /tmp:rw,nosuid,nodev,noexec,size=256m,mode=1777 \
    --tmpfs /app/logs:rw,nosuid,nodev,noexec,size=16m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/.ssh:rw,nosuid,nodev,noexec,size=4m,uid=1000,gid=1000,mode=0700 \
    --tmpfs /app/.local:rw,nosuid,nodev,noexec,size=16m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/.cache:rw,nosuid,nodev,noexec,size=128m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/.npm:rw,nosuid,nodev,noexec,size=16m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/bin:rw,nosuid,nodev,noexec,size=8m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/.config:rw,nosuid,nodev,noexec,size=8m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/llama.cpp:rw,nosuid,nodev,noexec,size=8m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/services/cache/search:rw,nosuid,nodev,noexec,size=16m,uid=1000,gid=1000,mode=0755 \
    --env-file "$ENV_FILE" \
    "$IMAGE_REF"

  printf '\n===== 6. INSPECT SECURITY CONFIG BEFORE START =====\n'
  podman inspect --format \
'ID={{.Id}}
NAME={{.Name}}
STATUS={{.State.Status}}
USER={{.Config.User}}
READ_ONLY_ROOT={{.HostConfig.ReadonlyRootfs}}
CAP_DROP={{.HostConfig.CapDrop}}
SECURITY_OPT={{.HostConfig.SecurityOpt}}
NETWORK={{.HostConfig.NetworkMode}}
MEMORY_BYTES={{.HostConfig.Memory}}
NANO_CPUS={{.HostConfig.NanoCpus}}
PIDS_LIMIT={{.HostConfig.PidsLimit}}
RESTART={{.HostConfig.RestartPolicy.Name}}
PORTS={{json .HostConfig.PortBindings}}
BINDS={{json .HostConfig.Binds}}
TMPFS={{json .HostConfig.Tmpfs}}' "$CONTAINER"
  echo "Container created. The exact configuration above is recorded before start."

  printf '\n===== 7. START AND WAIT FOR LOOPBACK HEALTH =====\n'
  podman start "$CONTAINER"
  CONTAINER_STARTED=1
  local healthy=0
  for _ in {1..40}; do
    if curl --noproxy '*' -fsS --max-time 3 "http://127.0.0.1:$PORT/api/health" >/dev/null 2>&1; then
      healthy=1
      break
    fi
    sleep 3
  done
  [[ "$healthy" == "1" ]] || { echo "STOP: app health endpoint did not become ready."; return 1; }
  echo "Application health endpoint: HTTP 200 on 127.0.0.1:7011"
  local admin_pw_meta
  admin_pw_meta="$(podman exec "$CONTAINER" stat -c '%a:%u:%g' /app/data/.initial_admin_password)"
  [[ "$admin_pw_meta" == "600:1000:1000" ]] || {
    echo "STOP: one-time admin credential file is missing or has unexpected owner/mode."; return 1;
  }
  echo "One-time admin credential file: mode/owner verified (600:1000:1000); value not displayed."

  printf '\n===== 8. VERIFY IDENTITY, CONTAINMENT AND RESOURCE LIMITS =====\n'
  local effective_uid_map effective_gid_map
  effective_uid_map="$(podman exec "$CONTAINER" cat /proc/self/uid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  effective_gid_map="$(podman exec "$CONTAINER" cat /proc/self/gid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  [[ "$effective_uid_map" == "$EXPECTED_EFFECTIVE_MAP" && "$effective_gid_map" == "$EXPECTED_EFFECTIVE_MAP" ]] || {
    echo "STOP: effective container UID/GID map differs from the accepted MAP-F result."; return 1;
  }
  [[ "$(podman exec "$CONTAINER" id -u)" == "1000" ]] || { echo "STOP: process UID is not 1000."; return 1; }
  [[ "$(podman exec "$CONTAINER" id -g)" == "1000" ]] || { echo "STOP: process GID is not 1000."; return 1; }
  [[ "$(podman exec "$CONTAINER" stat -c '%u:%g' /app/data)" == "1000:1000" ]] || {
    echo "STOP: /app/data is not owned by container UID/GID 1000:1000."; return 1;
  }

  local status root_opts mem_max mem_swap_max cpu_max pids_max
  status="$(podman exec "$CONTAINER" grep -E '^(CapEff|NoNewPrivs):' /proc/self/status)"
  grep -qE '^CapEff:[[:space:]]*0+$' <<<"$status" || { echo "STOP: effective capabilities are not zero."; return 1; }
  grep -qE '^NoNewPrivs:[[:space:]]*1$' <<<"$status" || { echo "STOP: NoNewPrivs is not set."; return 1; }
  root_opts="$(podman exec "$CONTAINER" awk '$5=="/" {print $6; exit}' /proc/self/mountinfo)"
  data_opts="$(podman exec "$CONTAINER" awk '$5=="/app/data" {print $6; exit}' /proc/self/mountinfo)"
  [[ ",$data_opts," == *",rw,"* && ",$data_opts," == *",noexec,"* && ",$data_opts," == *",nosuid,"* && ",$data_opts," == *",nodev,"* ]] || {
    echo "STOP: persistent data volume lacks rw,noexec,nosuid,nodev (options: $data_opts)."; return 1;
  }
  [[ ",$root_opts," == *",ro,"* ]] || { echo "STOP: container root mount is not read-only."; return 1; }

  check_tmpfs() {
    local target="$1" opts
    opts="$(podman exec "$CONTAINER" awk -v p="$target" '$5==p {print $6; exit}' /proc/self/mountinfo)"
    [[ -n "$opts" && ",$opts," == *",rw,"* && ",$opts," == *",noexec,"* && ",$opts," == *",nosuid,"* && ",$opts," == *",nodev,"* ]] || {
      echo "STOP: required tmpfs flags are missing at $target (options: $opts)."; return 1;
    }
  }
  for target in /tmp /app/logs /app/.ssh /app/.local /app/.cache /app/.npm /app/bin /app/.config /app/llama.cpp /app/services/cache/search; do
    check_tmpfs "$target"
  done
  if podman exec "$CONTAINER" sh -c 'touch /dev/shm/.stage1-write-test' >/dev/null 2>&1; then
    echo "STOP: /dev/shm is writable; Stage 1 expects it to remain read-only."; return 1;
  fi
  if podman exec "$CONTAINER" awk '$5=="/var/tmp" {found=1} END {exit !found}' /proc/self/mountinfo; then
    echo "STOP: /var/tmp has a separate mount; expected it to remain on the read-only root."
    return 1
  fi

  mem_max="$(podman exec "$CONTAINER" cat /sys/fs/cgroup/memory.max)"
  mem_swap_max="$(podman exec "$CONTAINER" cat /sys/fs/cgroup/memory.swap.max)"
  cpu_max="$(podman exec "$CONTAINER" cat /sys/fs/cgroup/cpu.max)"
  pids_max="$(podman exec "$CONTAINER" cat /sys/fs/cgroup/pids.max)"
  [[ "$mem_max" == "2147483648" ]] || { echo "STOP: memory limit not enforced (memory.max=$mem_max)."; return 1; }
  [[ "$mem_swap_max" == "1048576" ]] || { echo "STOP: container swap cap is not 1 MiB (memory.swap.max=$mem_swap_max)."; return 1; }
  [[ "$cpu_max" == "200000 100000" ]] || { echo "STOP: CPU limit not enforced (cpu.max=$cpu_max)."; return 1; }
  [[ "$pids_max" == "128" ]] || { echo "STOP: PID limit not enforced (pids.max=$pids_max)."; return 1; }

  printf 'Effective UID/GID map: %s\n' "$effective_uid_map"
  printf 'UID/GID: 1000:1000\n'
  printf 'CapEff / NoNewPrivs: %s\n' "$status"
  printf 'Root mount options: %s\n' "$root_opts"
  printf 'Data volume mount options: %s\n' "$data_opts"
  printf 'cgroup memory.max=%s memory.swap.max=%s cpu.max=%s pids.max=%s\n' "$mem_max" "$mem_swap_max" "$cpu_max" "$pids_max"

  printf '\n===== 9. VERIFY INTERNAL EGRESS BLOCK AND LOOPBACK-ONLY HOST BIND =====\n'
  if podman exec "$CONTAINER" python3 -c 'import socket; s=socket.socket(); s.settimeout(3); s.connect(("1.1.1.1",443)); print("connected")' >/dev/null 2>&1; then
    echo "STOP: container unexpectedly reached public TCP/443."
    return 1
  fi
  local listeners
  listeners="$(ss -H -ltn "sport = :$PORT" | awk '{print $4}')"
  [[ "$listeners" == "127.0.0.1:$PORT" ]] || {
    echo "STOP: host listener is not exactly loopback-only (found: $listeners)."; return 1;
  }
  echo "Public TCP/443 egress: blocked"
  echo "Host listener: $listeners"

  printf '\n===== 10. VERIFY PERSISTENCE ACROSS MANUAL RESTART =====\n'
  local marker readback
  marker="stage1-persistence-$(date +%s)-$$"
  podman exec "$CONTAINER" sh -c 'printf "%s" "$1" > /app/data/.stage1-persistence-check' sh "$marker"
  podman stop --time 45 "$CONTAINER"
  CONTAINER_STARTED=0
  podman start "$CONTAINER"
  CONTAINER_STARTED=1
  healthy=0
  for _ in {1..40}; do
    if curl --noproxy '*' -fsS --max-time 3 "http://127.0.0.1:$PORT/api/health" >/dev/null 2>&1; then
      healthy=1
      break
    fi
    sleep 3
  done
  [[ "$healthy" == "1" ]] || { echo "STOP: app did not recover after manual restart."; return 1; }
  readback="$(podman exec "$CONTAINER" cat /app/data/.stage1-persistence-check)"
  [[ "$readback" == "$marker" ]] || { echo "STOP: persistent volume readback failed."; return 1; }
  podman exec "$CONTAINER" rm -f /app/data/.stage1-persistence-check
  echo "Named-volume write/readback survived manual stop/start."

  printf '\n===== 11. STAGE 1 RESULT =====\n'
  echo "PASS: restricted core UI/auth container is running."
  echo "URL: http://127.0.0.1:7011/"
  echo "Container: $CONTAINER"
  echo "Persistent volume: $VOLUME (preserve; do not prune)"
  echo "Network: $NETWORK (internal, no egress)"
  echo "Manual stop: podman stop --time 45 $CONTAINER"
  echo "Manual start: podman start $CONTAINER"
  echo "Initial admin username: admin"
  echo "Retrieve the one-time password locally (do not include it in reports):"
  echo "podman exec --user 1000:1000 $CONTAINER cat /app/data/.initial_admin_password"
  echo "No provider credentials, external egress, ChromaDB, SearXNG, MCP servers or host access were configured."
  KEEP_RUNNING=1
  printf '\nREPORT=%s\n' "$REPORT"
}

main 2>&1 | tee -a "$REPORT"
 /etc/os-release || {
    echo "STOP: SteamOS build differs from the reviewed baseline."; return 1;
  }
  [[ "$(uname -r)" == "$EXPECTED_KERNEL" ]] || {
    echo "STOP: kernel differs from the reviewed baseline."; return 1;
  }
  [[ "$(podman version --format '{{.Client.Version}}')" == "$EXPECTED_PODMAN" ]] || {
    echo "STOP: Podman version differs from the reviewed baseline."; return 1;
  }
  [[ "$(podman info --format '{{.Host.Security.Rootless}}')" == "true" ]] || {
    echo "STOP: Podman is not running rootless."; return 1;
  }

  local uid_map gid_map free_kib
  uid_map="$(podman unshare cat /proc/self/uid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  gid_map="$(podman unshare cat /proc/self/gid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  [[ "$uid_map" == "$EXPECTED_PARENT_MAP" && "$gid_map" == "$EXPECTED_PARENT_MAP" ]] || {
    echo "STOP: rootless parent UID/GID map differs from the accepted MAP-F basis."; return 1;
  }

  command -v curl >/dev/null
  command -v ss >/dev/null
  command -v python3 >/dev/null
  free_kib="$(df -Pk "$HOME" | awk 'NR==2 {print $4}')"
  [[ "$free_kib" =~ ^[0-9]+$ && "$free_kib" -ge 8388608 ]] || {
    echo "STOP: less than 8 GiB free on the project filesystem."; return 1;
  }

  [[ ! -e "$PROJECT_ROOT" ]] || {
    echo "STOP: project root already exists; preserve and inspect it before proceeding."; return 1;
  }
  if podman container exists "$CONTAINER"; then echo "STOP: container name already exists."; return 1; fi
  if podman volume exists "$VOLUME"; then echo "STOP: volume name already exists."; return 1; fi
  if podman network exists "$NETWORK"; then echo "STOP: network name already exists."; return 1; fi
  if ss -H -ltn "sport = :$PORT" | grep -q .; then
    echo "STOP: host port 7011 is already occupied."; return 1;
  fi

  printf 'SteamOS version: %s\n' "$EXPECTED_STEAMOS_VERSION"
  printf 'Kernel: %s\n' "$EXPECTED_KERNEL"
  printf 'Podman: %s (rootless)\n' "$EXPECTED_PODMAN"
  printf 'Parent UID map: %s\n' "$uid_map"
  printf 'Parent GID map: %s\n' "$gid_map"
  printf 'Free project filesystem: %s KiB\n' "$free_kib"
  printf 'Resource names and loopback port: available\n\n'

  printf '===== 2. PULL AND VERIFY IMMUTABLE IMAGE =====\n'
  if podman image exists "$IMAGE_REF"; then
    echo "Exact image digest is already present; pull skipped."
  else
    podman pull "$IMAGE_REF"
  fi

  export EXPECTED_SOURCE_COMMIT
  podman image inspect "$IMAGE_REF" | python3 -c '
import json, os, sys
d = json.load(sys.stdin)[0]
env = dict(item.split("=", 1) for item in d.get("Config", {}).get("Env", []) if "=" in item)
arch = d.get("Architecture")
source = env.get("ODYSSEUS_SOURCE_COMMIT")
print("Image architecture:", arch)
print("Embedded source commit:", source)
if arch != "amd64":
    raise SystemExit("STOP: pulled image is not linux/amd64")
if source != os.environ["EXPECTED_SOURCE_COMMIT"]:
    raise SystemExit("STOP: embedded source commit does not match the reviewed commit")
'
  printf 'Image reference: %s\n\n' "$IMAGE_REF"

  printf '===== 3. CREATE PROJECT ROOT AND NON-SECRET CONFIG =====\n'
  install -d -m 700 "$PROJECT_ROOT" "$PROJECT_ROOT/config" "$PROJECT_ROOT/reports" "$PROJECT_ROOT/backups"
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
  echo "Project root and non-secret Stage 1 environment file created."

  printf '\n===== 4. CREATE ONLY THE APPROVED VOLUME AND INTERNAL NETWORK =====\n'
  podman volume create --uid 1000 --gid 1000 "$VOLUME"
  podman network create --internal "$NETWORK"
  [[ "$(podman network inspect --format '{{.Internal}}' "$NETWORK")" == "true" ]] || {
    echo "STOP: created network is not marked internal."; return 1;
  }

  printf '\n===== 5. CREATE RESTRICTED CONTAINER =====\n'
  podman create \
    --pull=never \
    --name "$CONTAINER" \
    --label io.odysseus.project=odysseus-box \
    --label io.odysseus.stage=stage1 \
    --user 1000:1000 \
    --uidmap 0:1:1 \
    --uidmap 1:2:998 \
    --uidmap 999:1001:1 \
    --uidmap 1000:1000:1 \
    --uidmap 1001:1002:64535 \
    --gidmap 0:1:1 \
    --gidmap 1:2:998 \
    --gidmap 999:1001:1 \
    --gidmap 1000:1000:1 \
    --gidmap 1001:1002:64535 \
    --read-only \
    --read-only-tmpfs=false \
    --cap-drop=ALL \
    --security-opt=no-new-privileges \
    --network="$NETWORK" \
    --publish "127.0.0.1:$PORT:7000" \
    --memory=2147483648b \
    --cpus=2 \
    --pids-limit=128 \
    --restart=no \
    --stop-timeout=45 \
    --volume "$VOLUME:/app/data:rw,noexec,nosuid,nodev,nocopy" \
    --tmpfs /tmp:rw,nosuid,nodev,noexec,size=256m,mode=1777 \
    --tmpfs /app/logs:rw,nosuid,nodev,noexec,size=16m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/.ssh:rw,nosuid,nodev,noexec,size=4m,uid=1000,gid=1000,mode=0700 \
    --tmpfs /app/.local:rw,nosuid,nodev,noexec,size=16m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/.cache:rw,nosuid,nodev,noexec,size=128m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/.npm:rw,nosuid,nodev,noexec,size=16m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/bin:rw,nosuid,nodev,noexec,size=8m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/.config:rw,nosuid,nodev,noexec,size=8m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/llama.cpp:rw,nosuid,nodev,noexec,size=8m,uid=1000,gid=1000,mode=0755 \
    --tmpfs /app/services/cache/search:rw,nosuid,nodev,noexec,size=16m,uid=1000,gid=1000,mode=0755 \
    --env-file "$ENV_FILE" \
    "$IMAGE_REF"

  printf '\n===== 6. INSPECT SECURITY CONFIG BEFORE START =====\n'
  podman inspect --format \
'ID={{.Id}}
NAME={{.Name}}
STATUS={{.State.Status}}
USER={{.Config.User}}
READ_ONLY_ROOT={{.HostConfig.ReadonlyRootfs}}
CAP_DROP={{.HostConfig.CapDrop}}
SECURITY_OPT={{.HostConfig.SecurityOpt}}
NETWORK={{.HostConfig.NetworkMode}}
MEMORY_BYTES={{.HostConfig.Memory}}
NANO_CPUS={{.HostConfig.NanoCpus}}
PIDS_LIMIT={{.HostConfig.PidsLimit}}
RESTART={{.HostConfig.RestartPolicy.Name}}
PORTS={{json .HostConfig.PortBindings}}
BINDS={{json .HostConfig.Binds}}
TMPFS={{json .HostConfig.Tmpfs}}' "$CONTAINER"
  echo "Container created. The exact configuration above is recorded before start."

  printf '\n===== 7. START AND WAIT FOR LOOPBACK HEALTH =====\n'
  podman start "$CONTAINER"
  CONTAINER_STARTED=1
  local healthy=0
  for _ in {1..40}; do
    if curl --noproxy '*' -fsS --max-time 3 "http://127.0.0.1:$PORT/api/health" >/dev/null 2>&1; then
      healthy=1
      break
    fi
    sleep 3
  done
  [[ "$healthy" == "1" ]] || { echo "STOP: app health endpoint did not become ready."; return 1; }
  echo "Application health endpoint: HTTP 200 on 127.0.0.1:7011"
  local admin_pw_meta
  admin_pw_meta="$(podman exec "$CONTAINER" stat -c '%a:%u:%g' /app/data/.initial_admin_password)"
  [[ "$admin_pw_meta" == "600:1000:1000" ]] || {
    echo "STOP: one-time admin credential file is missing or has unexpected owner/mode."; return 1;
  }
  echo "One-time admin credential file: mode/owner verified (600:1000:1000); value not displayed."

  printf '\n===== 8. VERIFY IDENTITY, CONTAINMENT AND RESOURCE LIMITS =====\n'
  local effective_uid_map effective_gid_map
  effective_uid_map="$(podman exec "$CONTAINER" cat /proc/self/uid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  effective_gid_map="$(podman exec "$CONTAINER" cat /proc/self/gid_map | awk 'NF==3 {printf "%s:%s:%s;",$1,$2,$3}' | sed 's/;$//')"
  [[ "$effective_uid_map" == "$EXPECTED_EFFECTIVE_MAP" && "$effective_gid_map" == "$EXPECTED_EFFECTIVE_MAP" ]] || {
    echo "STOP: effective container UID/GID map differs from the accepted MAP-F result."; return 1;
  }
  [[ "$(podman exec "$CONTAINER" id -u)" == "1000" ]] || { echo "STOP: process UID is not 1000."; return 1; }
  [[ "$(podman exec "$CONTAINER" id -g)" == "1000" ]] || { echo "STOP: process GID is not 1000."; return 1; }
  [[ "$(podman exec "$CONTAINER" stat -c '%u:%g' /app/data)" == "1000:1000" ]] || {
    echo "STOP: /app/data is not owned by container UID/GID 1000:1000."; return 1;
  }

  local status root_opts mem_max cpu_max pids_max
  status="$(podman exec "$CONTAINER" grep -E '^(CapEff|NoNewPrivs):' /proc/self/status)"
  grep -qE '^CapEff:[[:space:]]*0+$' <<<"$status" || { echo "STOP: effective capabilities are not zero."; return 1; }
  grep -qE '^NoNewPrivs:[[:space:]]*1$' <<<"$status" || { echo "STOP: NoNewPrivs is not set."; return 1; }
  root_opts="$(podman exec "$CONTAINER" awk '$5=="/" {print $6; exit}' /proc/self/mountinfo)"
  data_opts="$(podman exec "$CONTAINER" awk '$5=="/app/data" {print $6; exit}' /proc/self/mountinfo)"
  [[ ",$data_opts," == *",rw,"* && ",$data_opts," == *",noexec,"* && ",$data_opts," == *",nosuid,"* && ",$data_opts," == *",nodev,"* ]] || {
    echo "STOP: persistent data volume lacks rw,noexec,nosuid,nodev (options: $data_opts)."; return 1;
  }
  [[ ",$root_opts," == *",ro,"* ]] || { echo "STOP: container root mount is not read-only."; return 1; }

  check_tmpfs() {
    local target="$1" opts
    opts="$(podman exec "$CONTAINER" awk -v p="$target" '$5==p {print $6; exit}' /proc/self/mountinfo)"
    [[ -n "$opts" && ",$opts," == *",rw,"* && ",$opts," == *",noexec,"* && ",$opts," == *",nosuid,"* && ",$opts," == *",nodev,"* ]] || {
      echo "STOP: required tmpfs flags are missing at $target (options: $opts)."; return 1;
    }
  }
  for target in /tmp /app/logs /app/.ssh /app/.local /app/.cache /app/.npm /app/bin /app/.config /app/llama.cpp /app/services/cache/search; do
    check_tmpfs "$target"
  done
  if podman exec "$CONTAINER" sh -c 'touch /dev/shm/.stage1-write-test' >/dev/null 2>&1; then
    echo "STOP: /dev/shm is writable; Stage 1 expects it to remain read-only."; return 1;
  fi
  if podman exec "$CONTAINER" awk '$5=="/var/tmp" {found=1} END {exit !found}' /proc/self/mountinfo; then
    echo "STOP: /var/tmp has a separate mount; expected it to remain on the read-only root."
    return 1
  fi

  mem_max="$(podman exec "$CONTAINER" cat /sys/fs/cgroup/memory.max)"
  cpu_max="$(podman exec "$CONTAINER" cat /sys/fs/cgroup/cpu.max)"
  pids_max="$(podman exec "$CONTAINER" cat /sys/fs/cgroup/pids.max)"
  [[ "$mem_max" == "2147483648" ]] || { echo "STOP: memory limit not enforced (memory.max=$mem_max)."; return 1; }
  [[ "$cpu_max" == "200000 100000" ]] || { echo "STOP: CPU limit not enforced (cpu.max=$cpu_max)."; return 1; }
  [[ "$pids_max" == "128" ]] || { echo "STOP: PID limit not enforced (pids.max=$pids_max)."; return 1; }

  printf 'Effective UID/GID map: %s\n' "$effective_uid_map"
  printf 'UID/GID: 1000:1000\n'
  printf 'CapEff / NoNewPrivs: %s\n' "$status"
  printf 'Root mount options: %s\n' "$root_opts"
  printf 'Data volume mount options: %s\n' "$data_opts"
  printf 'cgroup memory.max=%s cpu.max=%s pids.max=%s\n' "$mem_max" "$cpu_max" "$pids_max"

  printf '\n===== 9. VERIFY INTERNAL EGRESS BLOCK AND LOOPBACK-ONLY HOST BIND =====\n'
  if podman exec "$CONTAINER" python3 -c 'import socket; s=socket.socket(); s.settimeout(3); s.connect(("1.1.1.1",443)); print("connected")' >/dev/null 2>&1; then
    echo "STOP: container unexpectedly reached public TCP/443."
    return 1
  fi
  local listeners
  listeners="$(ss -H -ltn "sport = :$PORT" | awk '{print $4}')"
  [[ "$listeners" == "127.0.0.1:$PORT" ]] || {
    echo "STOP: host listener is not exactly loopback-only (found: $listeners)."; return 1;
  }
  echo "Public TCP/443 egress: blocked"
  echo "Host listener: $listeners"

  printf '\n===== 10. VERIFY PERSISTENCE ACROSS MANUAL RESTART =====\n'
  local marker readback
  marker="stage1-persistence-$(date +%s)-$$"
  podman exec "$CONTAINER" sh -c 'printf "%s" "$1" > /app/data/.stage1-persistence-check' sh "$marker"
  podman stop --time 45 "$CONTAINER"
  CONTAINER_STARTED=0
  podman start "$CONTAINER"
  CONTAINER_STARTED=1
  healthy=0
  for _ in {1..40}; do
    if curl --noproxy '*' -fsS --max-time 3 "http://127.0.0.1:$PORT/api/health" >/dev/null 2>&1; then
      healthy=1
      break
    fi
    sleep 3
  done
  [[ "$healthy" == "1" ]] || { echo "STOP: app did not recover after manual restart."; return 1; }
  readback="$(podman exec "$CONTAINER" cat /app/data/.stage1-persistence-check)"
  [[ "$readback" == "$marker" ]] || { echo "STOP: persistent volume readback failed."; return 1; }
  podman exec "$CONTAINER" rm -f /app/data/.stage1-persistence-check
  echo "Named-volume write/readback survived manual stop/start."

  printf '\n===== 11. STAGE 1 RESULT =====\n'
  echo "PASS: restricted core UI/auth container is running."
  echo "URL: http://127.0.0.1:7011/"
  echo "Container: $CONTAINER"
  echo "Persistent volume: $VOLUME (preserve; do not prune)"
  echo "Network: $NETWORK (internal, no egress)"
  echo "Manual stop: podman stop --time 45 $CONTAINER"
  echo "Manual start: podman start $CONTAINER"
  echo "Initial admin username: admin"
  echo "Retrieve the one-time password locally (do not include it in reports):"
  echo "podman exec --user 1000:1000 $CONTAINER cat /app/data/.initial_admin_password"
  echo "No provider credentials, external egress, ChromaDB, SearXNG, MCP servers or host access were configured."
  KEEP_RUNNING=1
  printf '\nREPORT=%s\n' "$REPORT"
}

main 2>&1 | tee -a "$REPORT"
