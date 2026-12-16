# Odysseus — Installation Journey

**Scope:** Chronological record of the second rebuild's installation workstream.  
**Current state:** Stage 1 core UI/auth container is running at `127.0.0.1:7011`. Liveness and authenticated core readiness have passed; first administrator login/password change and removal of the one-time password file are confirmed. Mint browser access over an SSH tunnel has also been tested successfully. The named-network attachment and `Internal=true` property are verified; MOUNT-02 audit probe container and orphaned volume have been removed. Stage 1 remains partially accepted pending remaining security/recovery checks.  
**Last updated:** 2026-12-16

This document is the chronological installation record and the command ledger for Stage 1. It records the exact host commands used, observed outputs, decisions, failures, corrections and outcomes. It is not the authoritative deployment design or security-gate ledger.

- Use the [Installation & Deployment Guide](./ODYSSEUS-INSTALLATION-GUIDE.md) for the current design, prerequisites, approved stages and procedures.
- Use the [Phase 1.4 Deployment Feasibility & Security Audit](../2.audit/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT.md) for authoritative security findings, test evidence, blockers and gate status.
- This document preserves the installation chronology and links to those sources rather than duplicating their detailed evidence.

---

## Journey

| Date | Milestone | Outcome |
|---|---|---|
| 2026-11-09 | Installation planning document created | Defined the intended durable project layout, SteamOS-update considerations, deployment boundaries and future recovery requirements. No installation commands or host changes were authorized. |
| 2026-12-12 | Host and storage pre-flight evidence reviewed | The supplied SteamOS/Podman and storage observations were recorded. The proposed `/home/deck/odysseus-box` path was absent at that inspection. Existing audit resources were identified and explicitly preserved. No installation resources were created during this pre-flight. |
| 2026-12-15 | Upstream release candidate reviewed | PF-06 recorded the active upstream commit `0c0309a147b96bdae32bd158464147be22be5c75` and immutable multi-architecture image digest `sha256:4837cfad77b313133951a184f7cec2cf19ed4221a9ccd391f2b7f32adc66e1b6`. CI, native tests, CodeQL and image publication were reported successful. This did not establish Steam Deck runtime acceptance. |
| 2026-12-16 | Staged installation explicitly authorized | The user authorized a restricted, staged implementation. This authorization did not turn unresolved technical gates into PASS or authorize unrelated host changes. |
| 2026-12-16 | Immutable image pulled and verified | The exact published digest was pulled successfully. Its AMD64 architecture and embedded source commit were verified. |
| 2026-12-16 | Stage 1 resources prepared | The project root `/home/deck/odysseus-box`, its protected environment file, named volume `odysseus-data` and internal network `odysseus-internal` were created. Preserve these exact resources; do not broadly prune or recreate them. |
| 2026-12-16 | First Stage 1 installer attempt blocked | The first installer reached `podman create` and failed with exit status 125 because Podman rejected `uid=1000` in the `--tmpfs` options. No application container was created or started. The project root, protected environment file, volume and network remain and must be preserved. |
| 2026-12-16 | Corrected Stage 1 installer executed | The revised script passed the user's `bash -n` check (no syntax error was reported) and ran successfully. It reused the verified project root, volume and internal network, created and started `odysseus-box`, passed its health, identity, MAP-F, capability, no-new-privileges, read-only-root, mount-flag, cgroup, tested TCP-egress, loopback-listener and restart-persistence checks, and printed `PASS: restricted core UI/auth container running at http://127.0.0.1:7011/`. The report's `NETWORK=bridge` field was subsequently reconciled with direct inspection: the container is attached to `odysseus-internal`, whose `Internal=true` property was confirmed. |\n| 2026-12-16 | Obsolete MOUNT-02 audit probe retired | Removed the exact container `odysseus-mount02-probe-20261109`; verified its only volume mount was `odysseus-mount02-data-20261109`, `MountCount=0`, and no containers referenced it. Removed that exact volume; a subsequent `podman volume inspect` returned `[]` and `Error: no such volume`. No broad prune was used and the Stage 1 container/resources were preserved. |
| 2026-12-16 | Stage 1 application liveness and readiness verified | `GET /api/health` returned HTTP 200 with `status=healthy`. In the authenticated browser session, `GET /api/ready` returned `ready=true`; database, data directory and local-first checks passed. The optional tool index reported `state=idle`, `ready=false`, `critical=false`; it does not block core readiness. Reported application version: `1.0.4-dev.s1`. The initial administrator login and password change succeeded, and `/app/data/.initial_admin_password` was subsequently verified absent. ChromaDB connection warnings remain expected because ChromaDB is excluded from Stage 1. |
| 2026-12-16 | Linux Mint browser access verified through SSH forwarding | The SSH tunnel was ultimately started directly from the Linux Mint host (not from a nested SSH session on the Deck). Mint listens on `127.0.0.1:17011` and forwards to Deck loopback `127.0.0.1:7011`. `ss` confirmed the local SSH listener; `curl` returned HTTP 302 with `Location: /login`, and the Odysseus login page was opened successfully in the Mint browser. Port `17011` is only a client-side forwarding port; the Odysseus container binding remains unchanged. |
| 2026-12-16 | Deck lifecycle scripts authored; host installation pending | Added start, stop, status, health and logs helpers under `odysseus/decktools/`. They target only the existing `odysseus-box` container and preserve `odysseus-data` and `odysseus-internal`; no autostart, automatic restart, resource deletion or host changes were made. Scripts are committed to GitHub but have not yet been downloaded, chmodded or executed on the Deck. The legacy Deck Checkbox dashboard was archived and updated to report Stage 1 container/liveness state; Odysseus shutdown is reserved for its dedicated lifecycle script. |\n| 2026-12-16 | Permanent LAN access identified as future design work | The user wants Mint and Windows clients to access Odysseus without per-client SSH tunnels. The preferred direction discussed is LAN-only access through a dedicated HTTPS reverse proxy, with Pi-hole DNS resolving a stable hostname to the Deck. This is a proposal only: no proxy, DNS record, firewall rule, certificate or LAN-facing port has been configured or authorized in this installation step. Preserve the current loopback-only application binding and internal Podman network until the access design and security boundary are reviewed and approved. |

| 2026-12-16 | Deck lifecycle scripts installed and runtime-validated | The user ran the Checkbox status check and the dedicated start, stop, status, health and logs helpers. The logs confirm the existing `odysseus-box` container stopped and restarted successfully, health returned, the pinned image, `odysseus-internal` network, `odysseus-data` volume and loopback publication remained intact, and the final state was running. The supplied runtime log is [terminal_logs_20261216_132017.txt](https://github.com/laconic-lab/projects/blob/main/odysseus/logs/terminal_logs_20261216_132017.txt). The user installed/executed the scripts from `/home/deck/odysseus-box/config/`, while the published decktools README currently instructs `/home/deck/odysseus-box/decktools/`. Runtime validation passed, but the canonical script location/documentation discrepancy remains open; no files were moved. ChromaDB warnings are expected because it remains excluded from Stage 1. |

## Current handoff

**Stage 1 status:** **CORE UI/AUTH RUNNING — LIVENESS AND CORE READINESS PASS; APPLICATION/SECURITY ACCEPTANCE PARTIAL.**
\n**Operational helpers:** GitHub scripts are available in [`odysseus/decktools/`](../../../../odysseus/decktools/README.md); installation and runtime validation are complete; the actual host path used was `/home/deck/odysseus-box/config/`. The published README still documents `/home/deck/odysseus-box/decktools/`; reconcile this path before declaring documentation aligned.\n
- Container: `odysseus-box`; local UI: `http://127.0.0.1:7011/`.
- Persistent volume: `odysseus-data` (preserve); internal network: `odysseus-internal` (preserve).
- Installer checks passed for health, identity/MAP-F, zero effective capabilities, no-new-privileges, read-only root, mount flags, cgroup ceilings, the tested TCP connection to `1.1.1.1:443`, loopback-only publication and data persistence across restart.
- Direct inspection confirmed the container is attached to `odysseus-internal`; `podman network inspect` confirmed `Internal=true` and driver `bridge`. The reported `NetworkMode=bridge` is the network-mode label and does not mean the container is attached to the default Podman bridge.
- This resolves the attachment ambiguity, but does not constitute a complete egress assessment. `/api/health` returned HTTP 200 (`status=healthy`). Authenticated `/api/ready` returned `ready=true`; database, data directory and local-first checks passed. The optional tool index is idle and non-critical (`critical=false`). First administrator login/password change succeeded, and `/app/data/.initial_admin_password` was verified absent. Agent shell/Python fail-closed behavior, MCP state, backup/restore and exact rollback remain pending.
- Obsolete audit resources `odysseus-mount02-probe-20261109` and `odysseus-mount02-data-20261109` were removed and their absence verified. No broad prune was used.
- ChromaDB 1.5.9 and SearXNG remain excluded. ChromaDB connection warnings are therefore expected; vector RAG/memory are not part of this Stage 1 readiness result. No provider credentials, LocalAI route, MCP servers, host mounts or autonomous shell/Python execution are admitted.
- Mint access was verified using an SSH tunnel started on Mint: `127.0.0.1:17011` → Deck `127.0.0.1:7011`. This is a client-side forwarding port, not a change to the Odysseus host binding. Keep the current loopback-only publication. A permanent LAN-only entry point for Mint and Windows (proposed HTTPS reverse proxy plus Pi-hole DNS) is future design work only; it has not been implemented. Do not expose port `7011` directly or change Podman networking as part of this proposal.

The canonical Phase 1.4 audit remains authoritative for Gate 6/Gate 7 status and all technical blockers. The installation guide remains authoritative for the approved deployment design and procedures.

---

## Stage 1 command ledger

All commands below are host-shell commands run as user `deck`, not in Distrobox. No `sudo` was used.

### 1. Initial installer download, inspection and syntax check

```bash
curl -fsSLo /tmp/odysseus-stage1-install.sh \
  https://raw.githubusercontent.com/laconic-lab/projects/main/odysseus/docs/second.installation/3.installation/scripts/stage1-install.sh

bash -n /tmp/odysseus-stage1-install.sh

less /tmp/odysseus-stage1-install.sh
```

The first committed script used `--tmpfs` declarations containing `uid=1000,gid=1000`. The initial execution pulled and verified the immutable image, created the project root/env file, volume and internal network, then failed at `podman create` with exit 125:

```text
Error: unknown mount option "uid=1000": invalid mount option
STAGE 1 FAILED (125); no broad cleanup.
```

No application container was created in that attempt. All created resources were retained.

### 2. Corrected installer download, syntax check and execution

The script was corrected to use `--mount type=tmpfs` with `U=true` and guarded reuse of the exact partial-install resources. The corrected script was downloaded to the same temporary path, syntax-checked, inspected and executed with the same commands:

```bash
curl -fsSLo /tmp/odysseus-stage1-install.sh \
  https://raw.githubusercontent.com/laconic-lab/projects/main/odysseus/docs/second.installation/3.installation/scripts/stage1-install.sh

bash -n /tmp/odysseus-stage1-install.sh

less /tmp/odysseus-stage1-install.sh

bash /tmp/odysseus-stage1-install.sh
```

Observed report: `/home/deck/Desktop/odysseus_stage1_install_20261216_015259.txt`, timestamp `2026-12-16T01:52:59+01:00`.

The corrected run reused the verified project directory, `odysseus-data` volume and `odysseus-internal` network. It found the pinned image already present and re-verified AMD64 architecture and source commit `0c0309a147b96bdae32bd158464147be22be5c75`. Container ID:

```text
0ac3aba5cab0cbf7545ea677ce55c67a6a46761d21f7c59aa66acb8a71836715
```

Installer outcome:

```text
USER=1000:1000 RO=true CAPDROP=[...] NETWORK=bridge MEM=2147483648 SWAP=2148532224 PIDS=128 PORTS={"7000/tcp":[{"HostIp":"127.0.0.1","HostPort":"7011"}]} BINDS=["odysseus-data:/app/data:rw,noexec,nosuid,nodev,nocopy,rprivate,rbind"]
PASS: restricted core UI/auth container running at http://127.0.0.1:7011/
Container=odysseus-box Volume=odysseus-data (preserve) Network=odysseus-internal
```

The `NETWORK=bridge` field is `.HostConfig.NetworkMode`. Subsequent read-only inspection confirmed `.NetworkSettings.Networks` contains `odysseus-internal`, and that network reports `Internal=true` with driver `bridge`.

### 3. One-time administrator credential retrieval

Run locally on the Deck only when ready to perform the first login. The password must not be copied into chat, reports, screenshots or the journey document:

```bash
podman exec --user 1000:1000 odysseus-box cat /app/data/.initial_admin_password
```

Username: `admin`. The initial password file is intended for one-time retrieval before first login.

### 4. Manual lifecycle commands

```bash
podman stop --time 45 odysseus-box
podman start odysseus-box
```

The installer itself performed a stop/start cycle and verified that the application health endpoint returned and a test marker in `/app/data` survived the restart. These commands are also the documented manual lifecycle controls; no autostart was configured.

---

### 5. Application acceptance probes and Mint SSH access

The unauthenticated liveness endpoint was checked from the Deck host:

```bash
curl --max-time 5 -sS -i http://127.0.0.1:7011/api/health
```

Observed: HTTP 200 and JSON `{"status":"healthy",...}`.

Core readiness was checked from the already authenticated Odysseus browser session by opening `http://127.0.0.1:7011/api/ready`. Observed:

```json
{
  "ready": true,
  "version": "1.0.4-dev.s1",
  "checks": {
    "database": {"ok": true},
    "data_dir": {"ok": true, "path": "/app/data"},
    "local_first": {"ok": true, "local": true},
    "tool_index": {
      "state": "idle",
      "ready": false,
      "ok": false,
      "critical": false
    }
  }
}
```

The optional tool index is not a critical readiness dependency. The readiness result does not imply that tool-index initialization or vector RAG/memory is available.

For Mint browser access, the SSH forwarding command must run in a terminal on the Mint host itself (not inside an SSH session connected to the Deck):

```bash
ssh -N -o ExitOnForwardFailure=yes \\
  -L 127.0.0.1:17011:127.0.0.1:7011 \\
  deck@192.168.1.161
```

With the tunnel running, Mint accesses `http://127.0.0.1:17011/`. The local listener was verified with `ss -lntp`; a curl request returned HTTP 302 with `Location: /login`, and the login page was successfully opened in the Mint browser. Port `17011` exists only on the Mint client as the SSH tunnel endpoint. The Deck application remains bound to `127.0.0.1:7011`.

The SSH tunnel is temporary and requires an active SSH process. A permanent LAN-only access path for Mint and Windows was discussed: a dedicated HTTPS reverse proxy on the Deck, with a stable hostname resolved by Pi-hole. This remains a proposed future architecture, not an implemented or approved Stage 1 change. No DNS records, proxy, certificates, firewall changes or LAN-facing application port were created. Preserve the existing loopback-only application binding and internal Podman network pending a separate security review and explicit implementation decision.

---

### 5. MOUNT-02 audit probe cleanup

The obsolete audit probe was no longer required for Stage 1. Its removal was narrowly scoped after verifying that its only mount was the old dedicated volume and that no other container referenced that volume.

Container removal:

```bash
podman rm odysseus-mount02-probe-20261109
```

Output:

```text
odysseus-mount02-probe-20261109
```

The old volume was inspected first and showed `MountCount=0`. The exact-reference check returned no containers:

```bash
podman ps -a --filter volume=odysseus-mount02-data-20261109 \
  --format 'Container={{.Names}} Status={{.Status}}'
```

No output was returned. The exact volume was then removed and its absence verified:

```bash
podman volume rm odysseus-mount02-data-20261109
podman volume inspect odysseus-mount02-data-20261109
```

Observed output:

```text
odysseus-mount02-data-20261109
[]
Error: no such volume odysseus-mount02-data-20261109
```

No prune command was used. The current Stage 1 container, `odysseus-data` volume and `odysseus-internal` network were preserved.

### Legacy status-script limitation

The legacy `CheckBoxStatus.sh` Odysseus line reports a hard-coded status for the decommissioned first installation. It is not a valid Stage 1 health indicator and was not used as deployment evidence. The script was not modified.

## Recordkeeping

Append a dated entry when an installation milestone changes the actual state. Record only observed actions and outcomes; distinguish preparation, attempted operations, successful resource creation, application startup and acceptance. Put detailed security-test commands/results in the Phase 1.4 audit, not here.
