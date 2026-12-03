# Steam Deck SSH — LAN Administration

Documentation for the existing OpenSSH service on the Steam Deck OLED (SteamOS host `Laco`, account `deck`).

## Documentation

- [Architecture and Operations](./docs/SSH%20on%20SteamOS%20%E2%80%94%20Architecture%20%26%20Operations.md)
- [Installation and Client Setup](./docs/SSH%20on%20SteamOS%20%E2%80%94%20Installation%20%26%20Client%20Setup.md)
- [Security](./docs/SSH%20on%20SteamOS%20%E2%80%94%20Security.md)
- [Backup and Recovery](./docs/SSH%20on%20SteamOS%20%E2%80%94%20Backup%20and%20Recovery.md)
- [Troubleshooting](./docs/SSH%20on%20SteamOS%20%E2%80%94%20Troubleshooting.md)

## Audited baseline — 2026-11-06

- `sshd.service` active and enabled; syntax check passed.
- Public-key authentication only; password and keyboard-interactive authentication disabled.
- `AllowUsers deck`; root login disabled.
- IPv4 listener `0.0.0.0:22`.
- Two ED25519 client public keys in `/home/deck/.ssh/authorized_keys`.
- SSH firewall rich rule explicitly permits `192.168.1.169/32`.
- The public firewall zone also permits TCP and UDP `1024-65535`; this is a separate, high-priority security review item.
- SteamOS Devkit key-pairing hooks and service are documented separately from OpenSSH.

No host configuration was changed as part of the audit. The documents distinguish verified observations from unresolved questions and proposed future work.

## Operating rules

Diagnose before modifying. Back up before approved edits. Never publish private keys or secrets. Do not change SSH, firewall, service, or key configuration without explicit approval.


## VMM remote-management integration — implementation in progress

The Linux Mint 22.3 VMM client is being configured to manage the Steam Deck's user-session QEMU/KVM through the existing OpenSSH service. The Flatpak-provided `virt-ssh-helper` is exposed through a user-owned wrapper at `/home/deck/bin/virt-ssh-helper`. The wrapper has been verified when invoked by absolute path; libvirt's non-interactive SSH command still needs `/home/deck/bin` in the remote command `PATH`.

**Planned scoped solution (not yet applied or validated):** permit only the `PATH` variable through OpenSSH `PermitUserEnvironment PATH`, and attach an `environment="PATH=..."` option only to the existing `Linux-Mint-to-Steam-Deck` public-key entry. This preserves public-key-only authentication and avoids a global shell startup change, host package installation, or disabling SteamOS read-only protection.

Target libvirt URI: `qemu+ssh://deck@192.168.1.161/session`.

Status: pending Steam Deck configuration, syntax validation, SSH environment test, and successful VMM connection test.
