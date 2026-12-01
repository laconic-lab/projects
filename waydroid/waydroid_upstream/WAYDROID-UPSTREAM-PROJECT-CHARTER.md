# Waydroid Upstream — Project Charter & Implementation Plan

**Document ID:** WAYDROID-UPSTREAM-CHARTER  
**Record date:** 2026-12-01  
**Status:** PHASE 0 COMPLETE — PHASE 1 READ-ONLY UPSTREAM AUDIT NEXT  
**Canonical repository directory:** `waydroid/waydroid_upstream/`  
**Intended Steam Deck project root:** `/home/deck/WaydroidProject`

## 1. Objective

Install and operate upstream Waydroid locally on the Steam Deck OLED, using Ryan Rudolf's SteamOS Waydroid project as a technical reference while creating our own custom SteamOS integration.

The desired result is an upstream Waydroid runtime that works reliably in Desktop Mode, with a small, understandable and maintainable project-owned integration.

**Platform compatibility is established for this project.** Waydroid has previously worked on Steam Deck/SteamOS using Ryan's procedure. We are not reopening generic Steam Deck compatibility as a feasibility question or making it a project gate. If our implementation fails, first investigate our own installation method, sequencing, configuration, paths, dependencies and integration. A platform-level defect may be investigated if concrete evidence points to one; it is not the default explanation.

The user owns this project's architecture and decisions. Ryan Rudolf's work is reference material for technical knowledge and proven integration ideas only. This project is not a copy of Ryan's project, does not have to follow its installer architecture, and is not constrained by its implementation choices.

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

### Phase 0 — Read-only Steam Deck baseline (COMPLETE)

**Inspection period:** 2026-11-30 to 2026-12-01  
**Device:** Steam Deck OLED, AMD Custom APU 0932  
**SteamOS:** 3.9.5, stable, build `20261023.100`  
**Kernel:** `7.2.7-valve2-2-neptune-72`

**Binder baseline VERIFIED:**
- Kernel config: `# CONFIG_ANDROID_BINDER_IPC is not set`
- Kernel config: `CONFIG_ANDROID_BINDER_IPC_RUST=y`
- Kernel config: `CONFIG_ANDROID_BINDER_DEVICES=""`
- Built-in Rust Binder at `/sys/module/rust_binder`; Binder character-device major 243 in `/proc/devices`; `nodev binder` in `/proc/filesystems`.
- No BinderFS mount or Binder device nodes at baseline.

**Temporary BinderFS test VERIFIED — 2026-12-01 18:39 +0100:** inside a private mount namespace, BinderFS was mounted and all three devices were allocated and opened:

| Device | Major:minor | Result |
|---|---:|---|
| `anbox-binder` | `243:1` | Opened; Binder protocol v8 |
| `anbox-hwbinder` | `243:2` | Opened; Binder protocol v8 |
| `anbox-vndbinder` | `243:3` | Opened; Binder protocol v8 |

BinderFS was unmounted successfully. Follow-up inspection confirmed no persistent mount or Binder device nodes remained.

**Assessment:** SteamOS's built-in Rust Binder can expose and open the three Binder device interfaces required by the intended Waydroid integration through BinderFS. There is currently no evidence-based reason to install Ryan's external Binder module or build a custom module. This test verifies device creation/opening and protocol version, not a full Android Binder transaction or Waydroid boot.

**Desktop Mode graphics/session VERIFIED:**
- KDE Plasma Desktop Mode, Wayland (`XDG_SESSION_TYPE=wayland`, `WAYLAND_DISPLAY=wayland-0`).
- OpenGL direct rendering and acceleration available; AMD Van Gogh via radeonsi; Mesa 26.1.2; OpenGL 4.6 / OpenGL ES 3.2.
- Vulkan: AMD RADV VANGOGH; Mesa 26.2.0-devel; Vulkan API 1.4.350.
- These are host graphics findings, not proof of Android-side rendering or acceleration.

**Existing Waydroid remnants VERIFIED — PRESERVE:**
- `/var/lib/waydroid` exists on the separate `/var` filesystem.
- It contains an empty `waydroid.log` and a symlink `waydroid -> /home/deck/.local/share/waydroid`; the target is absent (dangling).
- `/usr/bin/waydroid`, `/usr/lib/waydroid`, `/etc/waydroid`, `/home/deck/.local/share/waydroid`, `/home/deck/.config/waydroid` and `/home/deck/WaydroidProject` were absent at inspection.
- No matching Waydroid/LXC/Binder packages or Waydroid/LXC systemd units were found in the inspected inventory.
- `/var` is 230 MB total, approximately 173 MB free at inspection.

Do not delete or repurpose the existing `/var/lib/waydroid` remnant during the audit.

**Storage VERIFIED:**
- `/home`: ext4, approximately 939 GB total, 528 GB available at inspection.
- `/var`: separate filesystem, approximately 230 MB total.
- Upstream Waydroid has an `images_path` configuration/init option, but this alone does not establish that LXC state, configuration, overlays, runtime files and Android persistent data can all be relocated. Audit each path independently.

**Phase 0 conclusion:** the baseline is complete. Built-in Rust Binder successfully created and opened the three expected BinderFS devices, the host Desktop Mode graphics stack is present, and existing Waydroid remnants have been identified for preservation. No installation or persistent host changes were made during this baseline. Do not repeat this as a generic platform-feasibility exercise.

### Phase 1 — Upstream installation and custom integration audit (NEXT)

This is a read-only, implementation-focused audit, not a generic platform compatibility or feasibility exercise.

Inspect:
- current stable upstream release/tag, source commit, official installation methods and SteamOS-relevant interfaces;
- upstream setup's Binder detection, BinderFS mount strategy, device allocation/names, ownership, permissions, symlinks and cleanup;
- required userspace packages/libraries, LXC configuration/lifecycle, privilege boundaries and service expectations;
- exact host paths read or written by setup, init, start, stop and update operations;
- official image channels, Android version, architecture, system/vendor pairing and checksums/signatures;
- images, Android data, overlays, LXC state, configuration, runtime and log paths, including supported relocation;
- backup, update and rollback implications and treatment of the existing dangling `/var/lib/waydroid` remnant;
- required graphics/device access, Wayland session, audio, input and networking interfaces;
- current Ryan reference techniques that are useful, optional, outdated or unnecessary;
- manual Desktop Mode lifecycle and SteamOS update recovery.

For each dependency record source, maintainer, exact release/tag/commit, download URL, checksum/signature status, privileges, changed paths, update mechanism and rollback method.

**Deliverables:** source/dependency register, installation sequence map, Binder integration analysis, full path map, host-change inventory, risk register and proposed minimal custom integration.

**Restrictions:** no installer execution, package installation, `waydroid init`, service/sysctl/firewall/permission changes, module operations, bind mounts, data migration, cleanup of remnants or host filesystem modifications.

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
| Steam Deck/SteamOS platform compatibility | **ESTABLISHED PROJECT PREMISE; not an open feasibility gate** |
| Diagnose our implementation first if installation fails | **AGREED** |
| Use Ryan Rudolf's project as technical reference only | **APPROVED** |
| Build our own custom SteamOS integration | **APPROVED IN PRINCIPLE; design after audit** |
| Use Distrobox/Podman wrapper | **REJECTED** |
| Home-directory-centred project layout | **APPROVED** |
| Relocate all Waydroid runtime/data into home | **PENDING technical validation** |
| Desktop Mode only | **APPROVED** |
| Manual lifecycle; no autostart | **APPROVED** |
| Steam shortcut / Game Mode integration | **NOT REQUIRED** |
| Install packages or modify SteamOS host | **NOT YET AUTHORIZED** |
| Existing `/var/lib/waydroid` remnant | **PRESERVE during audit** |

## 10. Immediate next action

Proceed directly to **Phase 1 — upstream installation and custom integration audit**.

Use current upstream source and documentation as primary technical evidence. Consult Ryan's project selectively for SteamOS-specific implementation knowledge. Map actual upstream paths and dependencies, compare them with the completed Steam Deck baseline, and design the smallest project-owned integration that meets the agreed requirements.

Do not repeat a broad platform feasibility audit. Do not execute an installer or `waydroid init`; install packages; change sysctl, firewall or permissions; load modules; enable services; create bind mounts; delete remnants; or migrate data during Phase 1.

No host or Android data changes are authorized until the Phase 2 exact implementation plan is reviewed and explicitly approved.

---
*Steam Deck Lab — project charter and implementation plan.*
