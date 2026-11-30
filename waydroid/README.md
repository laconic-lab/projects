# Waydroid on Steam Deck OLED

This directory contains two deliberately separate projects:

1. **[Waydroid SSH — archived feasibility project](./waydroid_SSH/README.md)** — the former remote-display / rootless-container investigation. Closed as not feasible under its original requirements.
2. **[Waydroid Upstream — local SteamOS project](./waydroid_upstream/README.md)** — the new project: run Waydroid locally on the Steam Deck OLED, beginning with the smallest viable upstream installation and adding Steam integration incrementally.

These are different architectures and must not be conflated. The closure of the former SSH project does not prohibit the new local/native project.

## Project separation

| Project | Intended execution | Status |
|---|---|---|
| `waydroid_SSH` | Remote control/display from Windows or Linux Mint, rootless Podman boundary | CLOSED — NOT FEASIBLE under original requirements |
| `waydroid_upstream` | Local Waydroid on Steam Deck OLED / SteamOS | APPROVED ROADMAP — implementation not yet started |

## Engineering baseline

The new project follows the Steam Deck Lab Engineering & Security Baseline:

- Read-only diagnosis before host changes.
- Preserve SteamOS stability and existing working services.
- Least privilege and minimal host integration.
- No installation, package, kernel, firewall, permission, service or persistent host changes without a separately approved implementation step.
- Manual start/stop by default; no app autostart.
- Keep recovery material and project documentation separate from disposable host integration.
- Record evidence as VERIFIED, DOCUMENTED, REPORTED, PROPOSED or PENDING.
- Treat SteamOS updates as events requiring detection and recovery, not as something an installer can guarantee surviving.

Start the new work in [Waydroid Upstream](./waydroid_upstream/README.md).
