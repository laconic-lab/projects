# Steam Deck Lab — Local Projects & Infrastructure

A technical index of projects running on, or developed for, the **Steam Deck OLED with SteamOS**. It covers infrastructure, local applications, virtual machines, experiments and supporting documentation.

The Steam Deck is the host platform. Linux Mint and Windows PCs on the local network are primarily client workstations used to administer, develop and access selected services.

The general approach is to keep SteamOS minimally modified, use Distrobox or Podman where appropriate, and expose only the network access each project requires.

This is an evolving lab. Listed projects have different maturity levels; their presence here does not mean they are all currently running.

---

## At a glance

| Layer | Role |
|---|---|
| Host | Steam Deck OLED, SteamOS, user `deck` |
| Container tooling | Distrobox and rootless Podman |
| Workloads | Infrastructure, local AI, GPU applications, experiments and VMs |
| LAN clients | Linux Mint and Windows PCs |
| Remote access | SSH/SFTP, SSH tunnels and project-specific web interfaces |
| Lifecycle | Deliberate, primarily manual management |

## Architecture

```text
                    LOCAL NETWORK
          +----------------+----------------+
          |                                 |
    Linux Mint PC                     Windows PC
    - SSH / SFTP                      - SSH / SFTP
    - Browser                         - Browser
    - Development                     - Administration
          |                                 |
          +---------------+-----------------+
                          |
               Project-specific access
                          |
                +--------------------+
                |   STEAM DECK OLED  |
                |       SteamOS      |
                |                    |
                | Hardware / GPU     |
                | Network / SSH      |
                | Storage / Firewall |
                | Podman / Distrobox |
                +---------+----------+
                          |
             +------------+------------+
             |                         |
       Distrobox environments     Podman containers
       Tools and dependencies     Applications/services
             |                         |
             +------------+------------+
                          |
                Project-specific data,
                configuration and backups
```

The diagram is conceptual. Not every project uses both container technologies, runs continuously or provides LAN access.

### Host and container responsibilities

- **SteamOS:** physical hardware, kernel, host networking, SSH, firewall, storage and container lifecycle.
- **Distrobox:** project-specific Linux userspace for tools and dependencies. It integrates with the host and is not, by itself, a strong security boundary.
- **Podman:** container runtime for applications and services. Workloads can be managed independently of Distrobox.
- **Project data:** persistent files, models, databases and configuration need explicit storage and recovery procedures.

Container isolation depends on the actual configuration: namespaces, UID/GID mappings, mounts, capabilities, devices, sockets, privileges and network exposure.

### LAN access

Client PCs are remote workstations, not automatically part of the Deck's application runtime.

Access depends on each project's design:

- SSH and SFTP for administration and file transfer.
- Browser interfaces where a project deliberately provides them.
- SSH tunnels for services that should remain bound to loopback.
- Direct LAN publication only where a documented requirement exists.

A service should not be assumed to be reachable simply because its application is installed.

---

## Projects

Projects have different statuses: operational, manually launched, under development, under investigation or retained as historical reference. Consult their documentation before relying on a particular configuration.

| Project | Purpose | Current approach |
|---|---|---|
| [SSH](./SSH/) | SteamOS host administration and secure LAN access | Host OpenSSH service; key-based client access |
| [Pi-hole](./pi-hole/) | DNS filtering for the LAN | Rootless Podman with persistent host data |
| [Shyrka](./shyrka/) | Local AI agent and browser dashboard | Dedicated Distrobox; manually managed |
| [Stable Diffusion](./stable.diffusion/) | Local image generation using the Deck AMD GPU | Dedicated Distrobox; loopback WebUI and SSH tunnel |
| [Odysseus](./odysseus/) | AI application and multi-provider integration | Dedicated project environment; implementation documented separately |
| [Waydroid](./waydroid/) | Android workload feasibility on SteamOS | Investigation and audit; no approved native installation |
| [Windows](./windows/) | Windows 11 Pro 25H2 virtual machine | Rootless Podman with `dockurr/windows`; manually managed |

## Documentation

### Shared Steam Deck standards

- [Engineering & Security Baseline](./deck/docs/ENGINEERING-AND-SECURITY-BASELINE.md)
- [Project Documentation Standard](./deck/docs/PROJECT-DOCUMENTATION-STANDARD.md)
- [Python Runtime & Virtual Environment Standard](./deck/docs/PYTHON-VIRTUAL-ENVIRONMENT-STANDARD.md)
- [Maintenance scripts](./deck/scripts/)

### SSH

- [Project overview and audited baseline](./SSH/README.md)
- [Architecture and operations](./SSH/docs/SSH%20on%20SteamOS%20%E2%80%94%20Architecture%20%26%20Operations.md)
- [Installation and client setup](./SSH/docs/SSH%20on%20SteamOS%20%E2%80%94%20Installation%20%26%20Client%20Setup.md)
- [Security](./SSH/docs/SSH%20on%20SteamOS%20%E2%80%94%20Security.md)
- [Backup and recovery](./SSH/docs/SSH%20on%20SteamOS%20%E2%80%94%20Backup%20and%20Recovery.md)
- [Troubleshooting](./SSH/docs/SSH%20on%20SteamOS%20%E2%80%94%20Troubleshooting.md)

### Pi-hole

- [Architecture and operations](./pi-hole/docs/Pi-hole%20on%20SteamOS%20%E2%80%94%20Architecture%20%26%20Operations.md)
- [Installation guide](./pi-hole/docs/Pi-hole%20on%20SteamOS%20%E2%80%94%20Installation%20Guide.md)
- [Security](./pi-hole/docs/Pi-hole%20on%20SteamOS%20%E2%80%94%20Security.md)
- [Backup and recovery](./pi-hole/docs/Pi-hole%20on%20SteamOS%20%E2%80%94%20Backup%20and%20Recovery.md)
- [Troubleshooting](./pi-hole/docs/Pi-hole%20on%20SteamOS%20%E2%80%94%20Troubleshooting.md)

### Shyrka

- [Documentation directory](./shyrka/docs/)
- [Agent manifest](./shyrka/docs/AGENT-MANIFEST.md)
- [Release notes](./shyrka/docs/RELEASE-NOTES.md)
- [Python environment reference](./shyrka/docs/PYTHON-ENVIRONMENT.md)

### Stable Diffusion

- [Documentation index](./stable.diffusion/docs/README.md)
- [Project details and verified configuration](./stable.diffusion/docs/PROJECT-DETAILS.md)
- [Recovery and restore](./stable.diffusion/docs/RECOVERY-AND-RESTORE.md)
- [Safe update and rebuild](./stable.diffusion/docs/SAFE-UPDATE-GUIDE.md)
- [Build and backup manifest](./stable.diffusion/docs/BUILD-AND-BACKUP-MANIFEST.md)
- [Archived original documents](./stable.diffusion/docs/archive/originals/)

### Odysseus

- [Documentation directory](./odysseus/docs/)
- [Provider integration architecture](./odysseus/docs/ODYSSEUS_PROVIDER_INTEGRATION_ARCHITECTURE.md)
- [Deck lifecycle tools](./odysseus/decktools/)
- [Shared Python runtime standard](./deck/docs/PYTHON-VIRTUAL-ENVIRONMENT-STANDARD.md)

### Waydroid

- [Consolidated SSH feasibility audit](./waydroid/1.audit/1.0_Waydroid-SSH-Consolidated-Audit.md)
- [Audit source material](./waydroid/1.audit/)

### Windows VM

- [Project overview and verified status](./windows/README.md)
- [Installation guide and Roadbook](./windows/docs/WINDOWS-VM-INSTALLATION-GUIDE.md)
- [VM lifecycle and script philosophy](./windows/docs/WINDOWS-VM-LIFECYCLE-AND-SCRIPT-PHILOSOPHY.md)
- [Connections and credential naming](./windows/docs/WINDOWS-VM-CONNECTIONS-AND-CREDENTIALS.md)
- [Disposable VM I/O and SSD lab](./windows/docs/WINDOWS-VM-DISPOSABLE-IO-AND-SSD-LAB.md)
- [Per-VM configuration templates](./windows/templates/)

The Windows installation guide documents two deployment paths:

- **Path A:** ISO stored as a regular persistent file, without an ISO bind mount.
- **Path B:** temporary ISO-bound installer container followed by a separate ISO-free runtime container.

Path A remains subject to validation with the exact pinned image. Consult the guide for the latest test status before relying on it.

---

## Engineering principles

The lab follows a small set of common principles:

1. **Inspect before changing.** Establish the actual environment and current state before proposing modifications.
2. **Keep the host lean.** Prefer project-specific environments; make host-level changes only when necessary.
3. **Use least privilege.** Avoid unnecessary capabilities, broad mounts, privileged containers and network exposure.
4. **Protect data and credentials.** Keep persistent data recoverable and never commit secrets or unredacted sensitive logs.
5. **Preserve working systems.** Prefer targeted diagnostics and incremental changes over resets, reinstalls or replacement.
6. **Keep lifecycle intentional.** Manual startup is the default; autostart and background services require a deliberate decision.
7. **Distinguish evidence from assumptions.** Document what is verified, historical, proposed or still pending.
8. **Document the real design.** Each project has its own runtime, data paths, network model and recovery requirements.

These principles describe the intended approach; they do not imply that every historical configuration is currently operational or fully hardened.

## Working with this repository

This repository is a technical reference for both people and assisted development sessions.

Before working on a project:

- Read its overview and relevant architecture documentation.
- Check the shared standards where host, container, security or documentation decisions are involved.
- Identify the execution environment: SteamOS host, named Distrobox, Podman container or LAN client.
- Check current state when a decision depends on running services, versions, paths, permissions or network bindings.
- Prefer read-only inspection first. Obtain approval before destructive operations or security-sensitive host changes.
- Preserve project-specific decisions and protected data.
- State clearly what is verified, what is documented and what remains uncertain.

Shared standards provide a baseline; they do not override a project's documented architecture or authorize changes to it.

## Repository layout

```text
.
├── SSH/               # Host SSH administration
├── deck/              # Shared standards and maintenance scripts
├── odysseus/          # Odysseus documentation and tools
├── pi-hole/           # Pi-hole documentation and recovery
├── shyrka/            # Shyrka agent documentation
├── stable.diffusion/  # Stable Diffusion project
├── waydroid/          # Android feasibility research
├── windows/           # Windows VM project
└── tmp/               # Temporary diagnostic and working material
```

`tmp/` is not an authoritative documentation area. Supported procedures should live in the relevant project documentation.

## Using the repository

Start with this README, then follow the relevant project's documentation. Inspect scripts before execution and re-check live state whenever correctness depends on the current system.

The goal is to keep a useful, reproducible record of the lab without imposing one deployment pattern on every project.

---

*Maintained by [laconic-lab](https://github.com/laconic-lab).*
