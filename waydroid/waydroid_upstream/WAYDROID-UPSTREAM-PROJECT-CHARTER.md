# Waydroid Upstream — Project Charter & Implementation Plan

**Document ID:** WAYDROID-UPSTREAM-CHARTER  
**Record date:** 2026-11-30  
**Status:** APPROVED ROADMAP — BASELINE AND RESEARCH ONLY  
**Canonical project directory:** `waydroid/waydroid_upstream/`

## 1. Objective

Run Android locally on the Steam Deck OLED using Waydroid. The project is not a continuation of the former SSH remote-display experiment.

The implementation strategy is upstream-first and incremental:

- establish the smallest viable Waydroid core;
- prove Android boots and uses the Deck's hardware correctly;
- add Steam integration only after the core is stable;
- build independent maintenance and recovery procedures.

## 2. Scope

### In scope

- Native/local Waydroid on SteamOS, if the baseline demonstrates a safe and supportable route.
- Read-only host diagnosis.
- Upstream Waydroid and image provenance/version evaluation.
- Binder/kernel compatibility assessment.
- GPU acceleration, Wayland session, audio, network and storage validation.
- Manual lifecycle controls.
- Later Steam shortcut and Game Mode integration.
- SteamOS-update detection and documented recovery.

### Out of scope unless separately approved

- SSH remote display/input from Windows or Linux Mint.
- Rootless Podman or nested LXC as a substitute for the local SteamOS integration.
- Automatic startup of Android or Waydroid.
- Unnecessary KernelSU/root features, ARM translation layers, Google services, firewall changes or broad device permissions.
- Unreviewed third-party installers as permanent dependencies.
- Any assumption that SteamOS updates will preserve host-side modifications.

## 3. Android version policy

The project asks for the newest Android image that is actually supported by upstream Waydroid—not simply the highest Android version number found online.

At the 2026-11-30 planning checkpoint:

- Upstream Waydroid's README identifies its official minimal LineageOS-derived image as Android 13.
- Waydroid 1.6.3 release notes mention initial support for Android 16 images.
- Android 16 and Android 17 images are available from community projects, but are not thereby official upstream images.
- Community Android 17 testing has reported AIDL6 / `libgbinder` compatibility issues requiring a newer library build and a service environment override.

**Initial selection:** official Android 13 image for the first minimal installation, unless Phase 1 discovers a newer official upstream image before installation.

**Upgrade policy:** Android 16/17 may be evaluated after the base system is working. Require a specific image source, published checksums, matching system/vendor images, Waydroid compatibility, host library requirements and a rollback plan. Do not mix system/vendor image builds or silently patch host libraries to force a boot.

Image flavour is a separate decision:
- VANILLA is the minimal baseline.
- GAPPS is only selected if Google Play / Google services are an explicit requirement.
- ARM translation is deferred until an actual app requirement justifies it.

## 4. Design constraints

### SteamOS host

SteamOS is an immutable/image-managed gaming OS with Valve-specific kernel and session integration. It is not interchangeable with a generic Arch Linux desktop. ArchWiki instructions are useful background, not an installation recipe to copy verbatim.

No package install, host filesystem modification, kernel/module build or load, service change, firewall edit, permission change, or data reset is allowed during the baseline phase.

### Runtime lifecycle

Waydroid is an application workload. It must start only when requested and stop cleanly when no longer needed. No boot autostart or lingering background workload is planned.

### Separation of state

Keep these areas distinct:
1. project scripts and documentation;
2. replaceable SteamOS host integration;
3. Waydroid system/vendor images;
4. persistent Android user data;
5. backups and recovery records.

Never treat re-initialisation or image replacement as harmless: it may affect Android data.

### Supply chain

For every external component record:
- source and maintainer;
- exact release, tag or commit;
- download URL;
- checksum/signature status;
- required privileges;
- files and host paths modified;
- update mechanism;
- uninstall/rollback method.

Use pinned versions for reproducibility. Avoid unpinned `main`/testing branch downloads in installation scripts.

## 5. Roadmap and phase gates

### Phase 0 — Read-only Steam Deck baseline

Collect and classify:
- SteamOS build/channel;
- kernel version and module build feasibility;
- Binder configuration, modules and device nodes;
- GPU/Mesa/Vulkan;
- Desktop Mode Wayland/compositor details;
- storage and intended data location;
- installed package/service/container remnants;
- existing scripts, shortcuts and backup state.

Output: dated baseline report. No host modifications.

### Phase 1 — Upstream and dependency audit

Inspect:
- current upstream Waydroid release and installation requirements;
- official image channels and actual Android version;
- Android 16/17 community image status and known regressions;
- Binder implementation required by the running SteamOS kernel;
- required userspace Binder libraries and protocol support;
- graphics, audio, networking and session requirements;
- SteamOS-specific integration candidates, including Ryan Rudolf's installer.

Audit complete scripts and every external dependency before reuse. Historical concerns about password handling, GPU permissions, firewall changes, updater replacement or other privileged actions must be rechecked against current code; do not assume old findings still apply.

Output: source/dependency register, risk findings and version recommendation.

### Phase 2 — Minimal installation design

Produce an exact change plan covering:
- package/source versions;
- kernel/Binder strategy;
- files and host paths changed;
- privileges and permission scope;
- services and lifecycle;
- image/data paths;
- backups and rollback;
- SteamOS update recovery.

Gate: user reviews and approves the exact plan before any changes.

### Phase 3 — Minimal upstream core

Install only the approved components. Verify independently:
- container and Android boot;
- Android version and image identity;
- GPU acceleration (not merely successful window display);
- audio;
- network;
- input;
- clean shutdown and restart;
- persistent data across restart.

Do not add Steam/Game Mode integration yet.

### Phase 4 — Steam integration

Add the smallest working integration:
- explicit launch and stop behaviour;
- Steam shortcut;
- Desktop Mode and Game Mode session handoff;
- controller and on-screen input as needed;
- predictable exit and cleanup.

Test each component separately. Avoid importing optional features from third-party installers without a demonstrated need.

### Phase 5 — Maintenance and recovery

Design manual tools only after the actual installation is understood. Candidate tools:
- `waydroid-status.sh`
- `waydroid-start.sh`
- `waydroid-stop.sh`
- `waydroid-update-check.sh`
- `waydroid-recovery.sh`

Names are proposals, not existing scripts.

Recovery should detect the current SteamOS/kernel version, validate Binder compatibility and restore only the required host integration. Preserve Android data. A kernel change that invalidates a module should stop safely and report the condition rather than forcing an incompatible module.

## 6. Evidence and reporting

Use the Steam Deck Lab evidence labels:

- **VERIFIED** — directly tested or inspected in this project.
- **DOCUMENTED** — supported by authoritative project documentation.
- **REPORTED** — reported by a third party or the user, not independently verified.
- **PROPOSED** — design idea not yet implemented.
- **PENDING** — requires further inspection or testing.
- **DEPRECATED** — no longer recommended or used.

Every phase report records date, host build/kernel, exact versions, commands or methods, results, side effects and recovery state.

## 7. Immediate next action

Begin Phase 0 with a compact read-only diagnostic baseline on the Steam Deck OLED. Do not run an installer, invoke `waydroid init`, install packages, change sysctl/firewall/permissions, load modules or enable services during this step.

---
*Steam Deck Lab — project charter and implementation plan.*
