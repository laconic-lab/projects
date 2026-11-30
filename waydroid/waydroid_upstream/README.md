# Waydroid Upstream — Steam Deck OLED

**Project status:** APPROVED — READ-ONLY AUDIT FIRST  
**Target:** Steam Deck OLED running SteamOS  
**Execution model:** Local Waydroid runtime on the Deck  
**Integration approach:** Upstream Waydroid with project-owned SteamOS integration  
**Lifecycle:** Manual start and stop; no autostart  
**Operating mode:** Desktop Mode only

## Mission

Install and operate upstream Waydroid locally on the Steam Deck OLED. Use Ryan Rudolf's SteamOS Waydroid project as a technical reference, while designing and maintaining our own custom integration around the upstream Waydroid runtime.

The objective is not to install Ryan's project unchanged, nor to create a nested Distrobox/Podman environment. Waydroid uses its own LXC-based runtime. Our work is to establish the upstream-supported core, identify the SteamOS-specific host requirements, and implement only the smallest integration that makes it work reliably.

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

| Phase | Work | Gate |
|---|---|---|
| 0 — Baseline | Read-only SteamOS, kernel, Binder, graphics, session, storage and existing-remnant inventory | Review evidence before changes |
| 1 — Upstream/dependency audit | Audit upstream Waydroid, image channels, Ryan reference implementation, host requirements and home-directory feasibility | Agree on supported versions and dependencies |
| 2 — Minimal design | Define paths, host integration, privileges, lifecycle, backup and rollback | Approve exact change plan |
| 3 — Core installation | Install/init upstream Waydroid and verify Android boot, graphics, audio, input, network and persistence | Core works in Desktop Mode |
| 4 — Custom integration and hardening | Implement only necessary project-owned integration; validate manual lifecycle and SteamOS update detection | Each host change independently verified |
| 5 — Maintenance and recovery | Finalise status, start, stop, update and recovery scripts and documentation | Recovery procedure tested |

Approval of this roadmap is not blanket approval for package installation, privileged commands, kernel/module changes, service changes, firewall edits, permission changes or data migration. Those require a phase-specific plan and explicit approval.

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
- Ryan Rudolf project as a technical reference: **APPROVED**
- Our own custom SteamOS integration: **APPROVED IN PRINCIPLE; design follows audit**
- Distrobox/Podman wrapper: **NOT PART OF THIS DESIGN**
- Home-directory-centred project: **APPROVED; runtime/data relocation remains to be verified**
- Desktop Mode only: **APPROVED**
- Manual lifecycle; no autostart: **APPROVED**
- Steam shortcut / Game Mode integration: **NOT REQUIRED**
- Installation and host modifications: **NOT YET AUTHORIZED**

## References

- [Waydroid source](https://github.com/waydroid/waydroid)
- [Waydroid documentation](https://docs.waydro.id/)
- [Waydroid releases](https://github.com/waydroid/waydroid/releases)
- [SteamOS-Waydroid-Installer by Ryan Rudolf — reference implementation](https://github.com/ryanrudolfoba/SteamOS-Waydroid-Installer)

Ryan Rudolf's project is a reference for research and design ideas, not a required dependency or a template to apply wholesale. Audit current code before reusing any component.

---
*Steam Deck Lab — Waydroid Upstream project.*
