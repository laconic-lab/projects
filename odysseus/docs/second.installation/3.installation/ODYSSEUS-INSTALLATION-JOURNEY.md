# Odysseus — Installation Journey

**Scope:** Chronological record of the second rebuild's installation workstream.  
**Current state:** Stage 1 core UI/auth container is running at `127.0.0.1:7011`; installer acceptance checks passed. Network attachment requires one additional inspection because the container summary reports `NetworkMode=bridge`.  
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
| 2026-12-16 | Corrected Stage 1 installer executed | The revised script passed the user's `bash -n` check (no syntax error was reported) and ran successfully. It reused the verified project root, volume and internal network, created and started `odysseus-box`, passed its health, identity, MAP-F, capability, no-new-privileges, read-only-root, mount-flag, cgroup, tested TCP-egress, loopback-listener and restart-persistence checks, and printed `PASS: restricted core UI/auth container running at http://127.0.0.1:7011/`. The report also printed `NETWORK=bridge`; actual network attachment must be inspected before accepting the no-egress boundary. |

## Current handoff

**Stage 1 status:** **CORE UI/AUTH RUNNING — NETWORK ATTACHMENT VERIFICATION PENDING.**

- Container: `odysseus-box`; local UI: `http://127.0.0.1:7011/`.
- Persistent volume: `odysseus-data` (preserve); internal network resource: `odysseus-internal` (preserve).
- The installer completed its sequential acceptance checks and printed PASS. It confirmed the health endpoint, container identity and namespace maps, zero effective capabilities, no-new-privileges, read-only root, required mount flags, cgroup ceilings, blocked TCP connection to `1.1.1.1:443`, loopback-only host listener, and data persistence across a container restart.
- **Open anomaly:** the installer’s inspect summary printed `NETWORK=bridge`, because it reports `.HostConfig.NetworkMode`. The actual network attachment and internal-network properties still need direct inspection. Do not claim the network boundary fully accepted until that is resolved.
- ChromaDB 1.5.9 and SearXNG remain excluded. No provider credentials, LocalAI route, MCP, host mounts or autonomous shell/Python execution are admitted.

### Pending network inspection commands

Run these as `deck` on the SteamOS host. They are read-only:

```bash
podman inspect --format 'NetworkMode={{.HostConfig.NetworkMode}} Networks={{json .NetworkSettings.Networks}}' odysseus-box

podman network inspect --format 'Name={{.Name}} Internal={{.Internal}} Driver={{.Driver}}' odysseus-internal
```

Record the complete output here after review. Preserve the running container and all resources while investigating; do not recreate or reconfigure the network based only on the `NETWORK=bridge` summary field.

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

The `NETWORK=bridge` field is `.HostConfig.NetworkMode`, not yet proof of which named network appears in `.NetworkSettings.Networks`. Resolve it using the pending read-only inspection commands above.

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

## Recordkeeping

Append a dated entry when an installation milestone changes the actual state. Record only observed actions and outcomes; distinguish preparation, attempted operations, successful resource creation, application startup and acceptance. Put detailed security-test commands/results in the Phase 1.4 audit, not here.
