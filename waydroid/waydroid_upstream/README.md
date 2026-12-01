# Waydroid Upstream — Steam Deck OLED

**Project status:** PHASE 0 COMPLETE — PHASE 1 READ-ONLY UPSTREAM AUDIT NEXT  
**Target:** Steam Deck OLED running SteamOS  
**Execution model:** Local Waydroid runtime on the Deck  
**Integration approach:** Upstream Waydroid with project-owned SteamOS integration  
**Lifecycle:** Manual start and stop; no autostart  
**Operating mode:** Desktop Mode only

## Mission

Install and operate upstream Waydroid locally on the Steam Deck OLED. Use Ryan Rudolf's SteamOS Waydroid project as a technical reference, while designing and maintaining our own custom integration around the upstream Waydroid runtime.

The objective is not to install Ryan's project unchanged, nor to create a nested Distrobox/Podman environment. Waydroid uses its own LXC-based runtime. Our work is to establish the upstream-supported core, identify the host integration actually needed by this project, and implement only the smallest integration that makes it work reliably.

**Platform compatibility is an established project premise.** Waydroid has previously worked on Steam Deck/SteamOS using Ryan's procedure. We are not reopening generic Steam Deck compatibility as a feasibility gate. If our installation fails, investigate our own installation sequence, configuration, paths, dependencies and integration first. Revisit a platform-level defect only when concrete evidence points to one.

This project is independent of the closed `waydroid_SSH` feasibility project. The archived SSH experiment and `ryan.scripts/` reference material remain untouched.

## Project layout and runtime model

Proposed project root:

```text
/home/deck/WaydroidProject/
├── decktools/       # project-owned install, lifecycle, audit and recovery scripts
├── config/          # project configuration
├── logs/            # diagnostic and operation reports
├── recovery/        # backups, manifests and recovery records
└── data/            # preferred location for persistent Android data, subject to validation
```

The requested project/runtime label is **`waydroid-box`**. It is a project label, not a Distrobox or Podman container.

The intended model is home-directory-centred:
- Keep project scripts, configuration, logs and recovery material under `/home/deck/WaydroidProject`.
- Keep Android images and persistent user data under the home directory if upstream Waydroid supports a safe, maintainable configuration for them.
- Do not assume that every Waydroid component can be relocated. Phase 1 must establish the actual supported data paths and identify any unavoidable host-managed paths.
- Keep host integration separate from project files and Android data so it can be inspected, replaced or recovered independently.

Waydroid may still require host-level support such as Binder, graphics access, session integration, system services or specific userspace libraries. A home-directory project does not by itself eliminate those requirements. Any such host integration must be justified by evidence, minimal, documented, reversible where possible, and approved before implementation.

## Integration principles

1. **Upstream core:** use upstream Waydroid and documented interfaces as the runtime foundation.
2. **Custom integration:** build our own SteamOS-specific scripts and integration; borrow useful ideas from Ryan Rudolf's project only after auditing their current implementation and dependencies.
3. **No nested container layer:** do not wrap Waydroid in Distrobox or Podman.
4. **Home-directory preference:** keep project-owned material and, where technically supported, Android images/data under `/home/deck`. Verify rather than assume relocatability.
5. **Minimal host footprint:** do not disable SteamOS read-only protection, install host packages, alter kernel/modules, change services, firewall or permissions unless the audit proves a requirement and the user approves an exact plan.
6. **Manual lifecycle:** start and stop only on request. No boot autostart, lingering workload, Steam shortcut or Game Mode integration.
7. **Desktop Mode only:** validate and operate Waydroid in Desktop Mode.
8. **Data protection:** keep replaceable host integration separate from Android persistent data. Back up before any operation that could reset, migrate or replace data.
9. **Supply chain:** pin external sources and versions, verify checksums/signatures where available, and document privileges, changed paths, update and rollback methods.
10. **SteamOS update resilience:** detect invalidated host integration and report or recover only the required components. Never claim that SteamOS updates cannot break it.

## Android image policy

Select the newest image that is genuinely supported by upstream Waydroid at the time of installation—not simply the highest Android version found online.

During Phase 1, re-check official image channels, Waydroid releases, architecture, image pairing, checksums and known issues. Clearly distinguish official upstream images from community builds. Prefer VANILLA for the initial baseline; GAPPS or ARM translation require a demonstrated requirement and a separate decision.

## Approved roadmap

| Phase | Work | Status / gate |
|---|---|---|
| 0 — Baseline | Read-only SteamOS, kernel, Binder, graphics, session, storage and existing-remnant inventory | **COMPLETE — evidence recorded below** |
| 1 — Upstream/dependency audit | Audit upstream installation, image channels, host requirements, path configuration and Ryan reference | **NEXT — read-only; no host changes** |
| 2 — Minimal design | Define paths, host integration, privileges, lifecycle, backup and rollback | User approves exact change plan |
| 3 — Core installation | Install/init upstream Waydroid and verify Android boot, graphics, audio, input, network and persistence | Separate implementation approval |
| 4 — Custom integration and hardening | Implement only necessary project-owned integration; validate manual lifecycle and SteamOS update detection | Each host change independently verified |
| 5 — Maintenance and recovery | Finalise status, start, stop, update and recovery scripts and documentation | Recovery procedure tested |

The Phase 1 audit is not a generic test of whether Waydroid can run on Steam Deck. It is an implementation-focused audit: determine the current upstream installation interfaces and dependencies, map them to this known-working platform, and design our own controlled integration.

Approval of this roadmap is not blanket approval for package installation, privileged commands, kernel/module changes, service changes, firewall edits, permission changes or data migration. Those require a phase-specific plan and explicit approval.

## Phase 0 — completed baseline

**Date:** 2026-11-30 to 2026-12-01  
**Device:** Steam Deck OLED, AMD Custom APU 0932  
**SteamOS:** 3.9.5, stable, build `20261023.100`  
**Kernel:** `7.2.7-valve2-2-neptune-72`

### Binder — VERIFIED

Kernel configuration:

```text
# CONFIG_ANDROID_BINDER_IPC is not set
CONFIG_ANDROID_BINDER_IPC_RUST=y
CONFIG_ANDROID_BINDER_DEVICES=""
```

The Rust Binder implementation is built into the running kernel. Baseline inspection found `/sys/module/rust_binder`, Binder character-device major 243 in `/proc/devices`, and `nodev binder` in `/proc/filesystems`. No BinderFS mount or Binder device nodes were present at baseline.

**Temporary BinderFS test — VERIFIED, 2026-12-01 18:39 +0100:** in a private mount namespace, BinderFS was mounted temporarily. The following devices were allocated and opened successfully:

| Device | Major:minor | Result |
|---|---:|---|
| `anbox-binder` | `243:1` | Opened; Binder protocol v8 |
| `anbox-hwbinder` | `243:2` | Opened; Binder protocol v8 |
| `anbox-vndbinder` | `243:3` | Opened; Binder protocol v8 |

BinderFS was unmounted successfully; follow-up inspection confirmed no persistent mount or Binder device nodes remained.

**Assessment:** SteamOS's built-in Rust Binder can expose and open the three Binder device interfaces required by the intended Waydroid integration through BinderFS. There is currently no evidence-based reason to install Ryan's external Binder module or build a custom module. This test validates device creation/opening and protocol version, not a full Android transaction or Waydroid boot.

### Desktop Mode graphics and session — VERIFIED

- KDE Plasma Desktop Mode, Wayland (`XDG_SESSION_TYPE=wayland`, `WAYLAND_DISPLAY=wayland-0`).
- OpenGL direct rendering and acceleration available; AMD Van Gogh via radeonsi; Mesa 26.1.2; OpenGL 4.6 / OpenGL ES 3.2.
- Vulkan: AMD RADV VANGOGH; Mesa 26.2.0-devel; Vulkan API 1.4.350.

These are host graphics-stack findings, not proof of Android-side rendering or acceleration.

### Existing Waydroid remnants — VERIFIED; PRESERVE

- `/var/lib/waydroid` exists on the separate `/var` filesystem.
- It contains an empty `waydroid.log` and a symlink `waydroid -> /home/deck/.local/share/waydroid`; the target does not exist (dangling symlink).
- `/usr/bin/waydroid`, `/usr/lib/waydroid`, `/etc/waydroid`, `/home/deck/.local/share/waydroid`, `/home/deck/.config/waydroid` and `/home/deck/WaydroidProject` were absent at inspection.
- No matching Waydroid/LXC/Binder packages or Waydroid/LXC systemd units were found in the inspected inventory.
- `/var` is a separate 230 MB filesystem, with approximately 173 MB free at inspection.

Do not delete or repurpose the existing `/var/lib/waydroid` remnant during the audit. Preserve it until the final installation layout is approved.

### Storage — VERIFIED

- `/home`: ext4, approximately 939 GB total, 528 GB available at inspection.
- `/var`: separate filesystem, approximately 230 MB total.

Upstream Waydroid has an `images_path` configuration/init option. That alone does not establish that LXC state, configuration, overlays, runtime files and Android persistent data can all be relocated. Phase 1 must inspect and document each path independently.

### Baseline conclusion

Phase 0 is complete. The evidence confirms a built-in Rust Binder path that successfully creates and opens the three expected BinderFS devices, and a working host Desktop Mode graphics stack. Existing Waydroid remnants have been identified and must be preserved. No installation or persistent host changes were made by the BinderFS test.

The baseline does not need to be repeated as a general platform-feasibility exercise. Proceed to the upstream/dependency and project-integration audit.

## Planned project scripts

Scripts are planned under `/home/deck/WaydroidProject/decktools/`; none are claimed to exist yet:

- `waydroid-install.sh`
- `waydroid-start.sh`
- `waydroid-stop.sh`
- `waydroid-status.sh`
- `waydroid-update.sh`
- `waydroid-recovery.sh`

Implement only after the audit establishes the supported installation and lifecycle interfaces. Do not create a Python virtual environment for Bash-only tooling.

## Initial audit checklist

Read-only inspection only:

- SteamOS version, build and update channel
- Running kernel and available module/build information
- Binder kernel configuration, modules and device nodes
- GPU, Mesa, Vulkan and graphics access
- Desktop Mode Wayland/compositor and session details
- Storage capacity and filesystem characteristics
- Existing Waydroid, LXC, Binder, service, package and script remnants
- Current home-directory data-path options and upstream relocation support
- Existing backup/recovery state

Do not assume SteamOS behaves like a generic Arch installation.

## Current decisions

- Local upstream Waydroid on Steam Deck OLED: **APPROVED**
- Steam Deck/SteamOS platform compatibility: **ESTABLISHED PROJECT PREMISE; not an open feasibility gate**
- Diagnose any failure first as a possible project installation/configuration/integration issue: **AGREED**
- Ryan Rudolf project as technical reference only: **APPROVED**
- Our own custom SteamOS integration: **APPROVED IN PRINCIPLE; design follows audit**
- Distrobox/Podman wrapper: **NOT PART OF THIS DESIGN**
- Home-directory-centred project: **APPROVED; runtime/data relocation remains to be verified**
- Desktop Mode only: **APPROVED**
- Manual lifecycle; no autostart: **APPROVED**
- Steam shortcut / Game Mode integration: **NOT REQUIRED**
- Installation and persistent host modifications: **NOT YET AUTHORIZED**
- Existing `/var/lib/waydroid` remnant: **PRESERVE; do not clean up during audit**

## Phase 1 — immediate next action

Conduct a read-only audit of current upstream Waydroid and this project's required integration:
- current upstream release, installation method and source/version provenance;
- upstream setup scripts' BinderFS/device handling and exact required device names;
- package and userspace dependencies, LXC lifecycle and system configuration;
- images, Android data, overlays, runtime/configuration paths and supported relocation;
- SteamOS host integration actually needed for this installation;
- current Ryan reference code, used only to identify useful SteamOS-specific techniques;
- manual Desktop Mode lifecycle, update detection, backup and recovery design.

Deliver a source/dependency register, path map, risk register and proposed minimal integration. Keep the audit read-only. No installation, package installation, `waydroid init`, service/sysctl/firewall/permission changes, bind mounts, data migration or host filesystem modifications until the exact Phase 2 plan is reviewed and explicitly approved.

## References

- [Waydroid source](https://github.com/waydroid/waydroid)
- [Waydroid documentation](https://docs.waydro.id/)
- [Waydroid releases](https://github.com/waydroid/waydroid/releases)
- [SteamOS-Waydroid-Installer by Ryan Rudolf — reference implementation](https://github.com/ryanrudolfoba/SteamOS-Waydroid-Installer)

Ryan Rudolf's project is a reference for research and design ideas, not a required dependency or a template to apply wholesale. Audit current code before reusing any component.

---
*Steam Deck Lab — Waydroid Upstream project.*
