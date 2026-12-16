# Odysseus — Installation Journey

**Scope:** Chronological record of the second rebuild's installation workstream.  
**Current state:** Stage 1 preparation is partially complete; the application container has not been created or started.  
**Last updated:** 2026-12-16

This document records what happened during installation preparation and execution. It is not an installation procedure or a security-test ledger.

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
| 2026-12-16 | Corrected Stage 1 installer prepared | The revised script uses `--mount type=tmpfs` and `U=true`, and validates/reuses the exact partial-install resources. It has not yet passed `bash -n` or been executed. |

## Current handoff

**Stage 1 status:** <badge>BLOCKED — revised script not yet validated</badge>

- The exact immutable image is present and its architecture/source identity was verified.
- The project root, protected environment file, `odysseus-data` volume and `odysseus-internal` network are existing partial-install resources. Preserve them.
- No Odysseus application container has been created or started. No application startup or runtime acceptance has occurred.
- The revised [Stage 1 installer](./scripts/stage1-install.sh) must first be downloaded/inspected and checked with `bash -n`. Execute it only if the syntax check passes and the current preflight still matches.
- ChromaDB 1.5.9 and SearXNG remain excluded from Stage 1. No provider credentials, LocalAI route, external egress, MCP, host mounts or autonomous shell/Python execution are admitted.

The canonical Phase 1.4 audit remains authoritative for Gate 6/Gate 7 status and all technical blockers. The installation guide remains authoritative for the permitted next procedure and stop conditions.

---

## Recordkeeping

Append a dated entry when an installation milestone changes the actual state. Record only observed actions and outcomes; distinguish preparation, attempted operations, successful resource creation, application startup and acceptance. Put detailed security-test commands/results in the Phase 1.4 audit, not here.
