# Odysseus — Installation Journey

**Scope:** Chronological record of the second rebuild's installation workstream.  
**Current state:** Stage 1 core UI/auth container is running at `127.0.0.1:7011`. The named-network attachment and `Internal=true` property are verified; MOUNT-02 audit probe container and orphaned volume have been removed. Stage 1 remains partially accepted pending authenticated application and remaining security/recovery checks.  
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

## Current handoff

**Stage 1 status:** **CORE UI/AUTH RUNNING — NETWORK ATTACHMENT VERIFIED; APPLICATION ACCEPTANCE PARTIAL.**

- Container: `odysseus-box`; local UI: `http://127.0.0.1:7011/`.
- Persistent volume: `odysseus-data` (preserve); internal network: `odysseus-internal` (preserve).
- Installer checks passed for health, identity/MAP-F, zero effective capabilities, no-new-privileges, read-only root, mount flags, cgroup ceilings, the tested TCP connection to `1.1.1.1:443`, loopback-only publication and data persistence across restart.
- Direct inspection confirmed the container is attached to `odysseus-internal`; `podman network inspect` confirmed `Internal=true` and driver `bridge`. The reported `NetworkMode=bridge` is the network-mode label and does not mean the container is attached to the default Podman bridge.
- This resolves the attachment ambiguity, but does not constitute a complete egress assessment. Authenticated first login/readiness, one-time password-file removal, Agent shell/Python fail-closed behavior, MCP state, backup/restore and exact rollback remain pending.
- Obsolete audit resources `odysseus-mount02-probe-20261109` and `odysseus-mount02-data-20261109` were removed and their absence verified. No broad prune was used.
- ChromaDB 1.5.9 and SearXNG remain excluded. No provider credentials, LocalAI route, MCP servers, host mounts or autonomous shell/Python execution are admitted.

The canonical Phase 1.4 audit remains authoritative for Gate 6/Gate 7 status and all technical blockers. The installation guide remains authoritative for the approved deployment design and procedures.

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
