# Waydroid Upstream — Project Charter & Implementation Plan

**Document ID:** WAYDROID-UPSTREAM-CHARTER  
**Record date:** 2026-11-30  
**Status:** APPROVED — READ-ONLY AUDIT FIRST  
**Canonical repository directory:** `waydroid/waydroid_upstream/`  
**Intended Steam Deck project root:** `/home/deck/WaydroidProject`

## 1. Objective

Install and operate upstream Waydroid locally on the Steam Deck OLED, using Ryan Rudolf's SteamOS Waydroid project as a technical reference while creating our own custom SteamOS integration.

The desired result is an upstream Waydroid runtime that works reliably in Desktop Mode, with a small, understandable and maintainable project-owned integration. We are not adopting Ryan's installer unchanged, and we are not placing Waydroid inside Distrobox or Podman.

The former `waydroid_SSH` remote-display feasibility project is separate and remains archived.

## 2. Architecture decision

### 2.1 Runtime

- Use upstream Waydroid as the Android runtime. Waydroid manages its own LXC-based container.
- The project label is **`waydroid-box`**. This is a project/runtime label only; it does not mean a Distrobox or Podman container.
- Do not add a nested Distrobox/Podman layer.

### 2.2 Home-directory-centred layout

The intended project root is:

```text
/home/deck/WaydroidProject/
├── decktools/
├── config/
├── logs/
├── recovery/
└── data/
```

The directories are planned, not yet created.

Keep project-owned scripts, configuration, logs, manifests and recovery records under this root. Prefer keeping Waydroid images and persistent Android data under `/home/deck` as well, but do not assume that upstream supports arbitrary relocation.

**Phase 1 must determine:**
- upstream's actual default image and data paths;
- whether those paths can be configured or safely relocated;
- whether bind mounts or another supported mechanism are needed;
- which runtime components necessarily remain in host-managed locations;
- how updates, upgrades and recovery interact with those paths.

Do not silently redirect paths or create bind mounts during the audit. Any proposed relocation must include ownership, permissions, mount lifecycle, failure handling, backup and rollback.

### 2.3 Host integration boundary

A home-directory-centred project may still need SteamOS host support, for example Binder kernel support, userspace Binder libraries, graphics/device access, session integration or system services. The audit must establish exactly what is required for this SteamOS build.

Host integration must be:
- limited to proven requirements;
- separate from replaceable project scripts and persistent Android data;
- documented by exact path, owner, permissions, source and version;
- reversible where technically possible;
- recoverable after SteamOS updates where feasible;
- approved by the user before any modification.

Do not promise a zero-host-change installation before feasibility is established. Equally, do not accept broad host modifications merely because a third-party installer performs them.

## 3. Operating constraints and scope

### In scope

- Local upstream Waydroid on SteamOS.
- Read-only Steam Deck baseline and dependency audit.
- Upstream image/version provenance and compatibility evaluation.
- Ryan Rudolf's installer and supporting scripts as reference material.
- Home-directory placement and data-relocation feasibility.
- Binder/kernel, graphics, audio, input, networking, storage and Desktop Mode session requirements.
- Project-owned custom integration, manual lifecycle, status and recovery.
- SteamOS-update detection and recovery planning.

### Explicit operating decisions

- **Desktop Mode only.**
- **Manual start and stop only.**
- **No boot autostart or background workload.**
- **No Steam shortcut or Steam library integration.**
- **No Game Mode integration.**

These are deliberate scope decisions, not deferred features.

### Out of scope unless separately approved

- SSH remote display/input from Windows or Linux Mint.
- Distrobox or Podman as an additional Waydroid wrapper.
- Steam/Game Mode integration.
- Unnecessary KernelSU/root features, ARM translation layers or Google services.
- Permanent firewall changes, broad device permissions or unrelated host services.
- Unreviewed third-party installers as required runtime dependencies.
- Any assumption that SteamOS updates will preserve host-side modifications.

## 4. Ryan Rudolf reference policy

Ryan Rudolf's SteamOS Waydroid project is a useful reference implementation for discovering Steam Deck-specific requirements and practical integration ideas.

Our policy is to:
1. inspect the current upstream repository, scripts, dependencies and documentation;
2. distinguish the installer, launcher, optional tools and Waydroid runtime itself;
3. identify every privileged operation and host path changed;
4. compare the current implementation with the archived scripts in `waydroid/ryan.scripts/`;
5. adopt only individual ideas that are necessary, understood and compatible with our security and maintenance standards.

Do not copy password handling that exposes credentials, wholesale firewall/service modifications, broad permission changes, destructive uninstall logic or unpinned downloads. Historical observations from archived scripts must not be presented as proof of the current upstream implementation; re-check current code.

The `waydroid/ryan.scripts/` archive is reference material and must remain unchanged unless the user separately requests otherwise.

## 5. Android image policy

Choose the newest Android image that is genuinely supported by upstream Waydroid at the time of installation. A newer community build is not automatically an upstream-supported image.

Before installation, verify:
- official upstream image channels and current Android version;
- Waydroid release compatibility;
- architecture and system/vendor image pairing;
- published checksums or signatures;
- required host libraries and Binder protocol support;
- known regressions and community-image status;
- a backup and rollback path.

Prefer VANILLA for the initial baseline. GAPPS requires an explicit user need. ARM translation is deferred until a specific application requirement justifies evaluating it.

Any version recommendation recorded during Phase 1 is time-sensitive and must be rechecked immediately before installation.

## 6. Engineering and security constraints

Apply the Steam Deck Lab Engineering & Security Baseline and Project Documentation Standard.

- Diagnose before changing anything.
- Identify host/container/session boundaries and package managers before proposing commands.
- Use least privilege; avoid unnecessary `sudo`.
- Do not disable SteamOS read-only protection as a default technique.
- No package installation, kernel/module build or load, service change, firewall edit, permission change, host filesystem modification, data reset or migration during Phases 0–1.
- Do not install project Python packages into the SteamOS host Python. Bash lifecycle scripts do not require a Python virtual environment.
- Pin external sources and versions; avoid unpinned branch downloads in implementation scripts.
- Preserve Android user data and verify backups before risky operations.
- Separate VERIFIED, DOCUMENTED, REPORTED, PROPOSED, PENDING and DEPRECATED findings.
- Keep commands and scripts small, auditable and purpose-specific.
- No secrets or credentials in scripts, logs or repository documentation.

## 7. Roadmap and phase gates

### Phase 0 — Read-only Steam Deck baseline

Collect:
- SteamOS version, build and update channel;
- running kernel and available module/build information;
- Binder kernel configuration, modules and device nodes;
- GPU, Mesa, Vulkan and graphics access;
- Desktop Mode Wayland/compositor/session details;
- storage capacity and filesystem characteristics;
- existing Waydroid, LXC, Binder, service, package and script remnants;
- home-directory storage and candidate data paths;
- existing backup/recovery state.

**Output:** dated baseline report with commands/methods, results and evidence labels.  
**Restrictions:** no host modifications.

### Phase 1 — Upstream and dependency audit

Inspect:
- current upstream Waydroid release, installation requirements and supported interfaces;
- official image channels, Android versions, checksums and image pairing;
- current SteamOS kernel/Binder requirements and feasible implementations;
- required userspace Binder libraries and protocol compatibility;
- GPU/graphics, Wayland session, audio, input, networking and storage requirements;
- current Ryan Rudolf installer, launcher, optional tools and all external dependencies;
- upstream data/image path configuration and relocation support;
- SteamOS update impact and recovery options.

For each dependency record source, maintainer, exact release/tag/commit, download URL, checksum/signature status, privileges, changed paths, update mechanism and rollback method.

**Output:** dependency/source register, home-directory feasibility findings, risk register and version recommendation.  
**Gate:** review audit findings before designing changes.

### Phase 2 — Minimal custom integration design

Produce an exact implementation plan covering:
- upstream Waydroid and Android image versions;
- home-directory and host-managed paths;
- Binder/kernel strategy;
- required host packages, files, modules, services and permissions;
- project-owned scripts and lifecycle;
- graphics, audio, input and networking approach;
- backup, rollback and SteamOS update recovery;
- exact commands and expected side effects.

**Gate:** user explicitly approves the exact plan before any host or data changes.

### Phase 3 — Minimal upstream core installation

Install only the approved components. Verify independently:
- Waydroid runtime and Android boot;
- Android version and image identity;
- GPU acceleration, not merely successful window display;
- audio and input;
- networking;
- persistent data across restart;
- clean shutdown and manual restart.

Operate in Desktop Mode. Do not add Steam/Game Mode integration.

### Phase 4 — Custom integration and hardening

Implement only the project-owned SteamOS integration justified by the audit. Validate:
- explicit manual start/stop and reliable cleanup;
- status and useful diagnostics;
- correct handling of missing/incompatible Binder or host dependencies;
- no unintended autostart or persistent background workload;
- data separation and backup integrity;
- detection of relevant SteamOS/kernel updates.

Each host-side change must be independently verified and documented. No Steam shortcut or Game Mode work is planned.

### Phase 5 — Maintenance and recovery

Finalise the project scripts after the real installation and host requirements are known.

Planned scripts under `/home/deck/WaydroidProject/decktools/`:

- `waydroid-install.sh`
- `waydroid-start.sh`
- `waydroid-stop.sh`
- `waydroid-status.sh`
- `waydroid-update.sh`
- `waydroid-recovery.sh`

These are planned names, not existing files. Their responsibilities and safe behaviour must be specified before implementation. Recovery must preserve Android data, validate current SteamOS/kernel compatibility, and restore only required integration components. If a required module or dependency is incompatible, stop safely and report it rather than forcing an unsafe load.

## 8. Evidence and reporting

Use these labels in all project reports:

- **VERIFIED** — directly inspected or tested in this project.
- **DOCUMENTED** — supported by authoritative project documentation.
- **REPORTED** — reported by the user or a third party, not independently verified.
- **PROPOSED** — design idea not yet implemented.
- **PENDING** — requires inspection or testing.
- **DEPRECATED** — no longer recommended or used.

Every phase report records date, SteamOS build/kernel, exact versions, commands or methods, results, side effects and recovery state. Distinguish repository/documentation changes from Steam Deck host actions.

## 9. Current decision register

| Decision | Status |
|---|---|
| Install upstream Waydroid locally on Steam Deck OLED | **APPROVED** |
| Use Ryan Rudolf's project as a technical reference | **APPROVED** |
| Build our own custom SteamOS integration | **APPROVED IN PRINCIPLE; design after audit** |
| Use Distrobox/Podman wrapper | **REJECTED** |
| Home-directory-centred project layout | **APPROVED** |
| Relocate all Waydroid runtime/data into home | **PENDING technical validation** |
| Desktop Mode only | **APPROVED** |
| Manual lifecycle; no autostart | **APPROVED** |
| Steam shortcut / Game Mode integration | **NOT REQUIRED** |
| Install packages or modify SteamOS host | **NOT YET AUTHORIZED** |

## 10. Immediate next action

Begin Phase 0 with a compact, read-only diagnostic baseline on the Steam Deck OLED. Review the results before Phase 1 research is finalised.

Do not run an installer or `waydroid init`; install packages; change sysctl, firewall or permissions; load modules; enable services; create bind mounts; or migrate data during the baseline.

---
*Steam Deck Lab — project charter and implementation plan.*
