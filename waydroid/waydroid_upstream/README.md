# Waydroid Upstream — Steam Deck OLED

**Project status:** APPROVED ROADMAP — READ-ONLY BASELINE / RESEARCH FIRST  
**Target:** Steam Deck OLED running SteamOS  
**Execution model:** Local on the Deck; not SSH-remote Android display  
**Initial approach:** Minimal upstream Waydroid, followed by incremental Steam integration  
**Autostart:** Disabled by default; manual lifecycle

## Mission

Establish a maintainable, locally running Waydroid installation on the Steam Deck OLED. Use upstream Waydroid as the core and add only the SteamOS-specific compatibility and Steam/Game Mode integration that is demonstrably necessary.

This project is independent of the closed `waydroid_SSH` feasibility project. The old project tested a rootless, remote-display architecture with strict container-only boundaries. This project has a different scope and explicitly permits a carefully controlled native SteamOS integration where required.

## Android image policy

Prioritise the newest Android image that is genuinely supported by upstream Waydroid.

At project start, the upstream Waydroid README describes its official LineageOS-derived image as Android 13. Waydroid 1.6.3 release notes mention initial support for Android 16 images, but newer Android 16/17 images are community-produced rather than official upstream images. Android 17 community testing has also exposed host-library / Binder protocol compatibility issues.

Therefore:
- Android 13 is the initial official upstream baseline unless upstream image publication changes before installation.
- Android 16/17 community images remain candidates for a separately evaluated upgrade path.
- Do not label a community image as upstream-supported.
- Before image selection, re-check official image metadata, Waydroid release notes, checksums, architecture, vendor/system pairing and known issues.
- Prefer VANILLA initially unless the user explicitly requires Google Play / GAPPS.

## Architecture principles

1. **Upstream core:** use the official Waydroid project and documented interfaces wherever possible.
2. **SteamOS compatibility layer:** add only the host-side components proven necessary (for example Binder support and graphics/session handoff).
3. **Steam integration:** defer Steam shortcut, Game Mode, controller and launch-session integration until a plain local Waydroid session works.
4. **Lifecycle:** provide explicit status, start and stop operations; no automatic startup unless separately justified and approved.
5. **Recovery:** detect SteamOS/kernel changes and restore only required components. Never promise that host integration survives SteamOS updates unchanged.
6. **Security:** pin external sources/commits, verify downloads, minimise privileges, avoid broad permission changes and unnecessary firewall/network modifications.
7. **Data protection:** keep Android persistent data distinct from replaceable host integration and project scripts. Back up before any operation that could reset or replace Android data.

## Approved roadmap

| Phase | Work | Gate |
|---|---|---|
| 0 — Baseline | Read-only SteamOS, kernel, Binder, GPU/Mesa, Wayland/session, storage and existing-remnant inventory | Findings reviewed before changes |
| 1 — Upstream/dependency audit | Inspect Waydroid release, image channels, package provenance, Binder options, image checksums and community alternatives | Select exact versions and sources |
| 2 — Minimal design | Define smallest viable local installation and recovery boundary | Exact change plan approved |
| 3 — Core installation | Install/init upstream Waydroid and verify Android boot, graphics, audio and networking | Core works without Steam integration |
| 4 — Steam integration | Add and test a Steam shortcut / Game Mode launch path incrementally | Each integration change independently verified |
| 5 — Maintenance | Status, start, stop, update/recovery and diagnostic documentation/scripts | Recovery tested and documented |

Approval of this roadmap is not blanket approval for package installation, privileged commands, kernel/module changes, firewall changes, permission changes or other host modifications. Those require a phase-specific plan and approval.

## Initial baseline checklist

Record, without changing the host:

- SteamOS version, update channel and build
- Running kernel version and available kernel headers/build capability
- Binder-related kernel configuration and currently available modules/devices
- GPU, Mesa and Vulkan state
- Active Wayland session/compositor and Desktop Mode / Game Mode distinction
- Free storage and intended Android data location
- Existing Waydroid, LXC, Binder, container, service, package or script remnants
- Existing Steam shortcuts or integration remnants
- Current recovery/backup state

Do not assume that SteamOS behaves like a normal Arch Linux installation simply because it is Arch-based.

## Current decision record

- Local/native Steam Deck project: **APPROVED**
- Minimal upstream-first approach: **APPROVED**
- Steam/Game Mode integration: **incremental, after core validation**
- Newest genuinely upstream-supported Android image: **priority**
- Initial official image baseline: **Android 13, subject to re-check at Phase 1**
- Android 16/17 community images: **research candidates, not assumed supported**
- Installation or host modification: **NOT YET AUTHORIZED**
- Automatic startup: **not planned**

## Upstream references

- [Waydroid source](https://github.com/waydroid/waydroid)
- [Waydroid documentation](https://docs.waydro.id/)
- [Waydroid releases](https://github.com/waydroid/waydroid/releases)
- [WayDroid-ATV community builds](https://github.com/WayDroid-ATV/waydroid-builds)
- [SteamOS-Waydroid-Installer (reference implementation only)](https://github.com/ryanrudolfoba/SteamOS-Waydroid-Installer)

Ryan Rudolf's installer is a research/reference source, not a required project dependency. Its current scripts and dependencies must be audited before adopting any component.

---
*Steam Deck Lab — Waydroid Upstream project.*
