# Steam Deck VMM Remote Access — Linux Mint to SteamOS

| Item | Verified value |
|---|---|
| Status | CLI remote libvirt connection tested successfully; virt-manager GUI connection still pending |
| Client | Linux Mint 22.3, user `laco` |
| Client address observed | `192.168.1.169` |
| Host | Steam Deck OLED, SteamOS, `deck@Laco` |
| Host address observed | `192.168.1.161` |
| SSH port | TCP 22 |
| Connection type | QEMU/KVM user session |
| Working libvirt URI | `qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck` |
| VMM public-key fingerprint | `SHA256:pE2DyTecsF8+XYy3VRM3SXhb/Rp67FTYMOzTQLlv+bs` |
| Deck Flatpak | `org.virt_manager.virt-manager` 5.1.0 |
| Flatpak helper | `virt-ssh-helper` 12.10.0 |

## 1. Purpose and scope

This document records the dedicated SSH identity and restricted helper-dispatch path used by Linux Mint's libvirt client to manage the Steam Deck's **QEMU/KVM user session**.

It is an extension of the existing [Steam Deck SSH LAN administration project](../README.md). It does not replace or alter the general Mint administration key, Windows key, OpenSSH baseline, firewall policy, or SteamOS system packages.

The CLI connection was verified on 2026-12-03. The remote VM inventory command succeeded and returned an empty list. This confirms transport and libvirt access; it does not mean a guest VM has been created.

## 2. Architecture

```text
Linux Mint 22.3
  virsh / virt-manager
  dedicated VMM private key
          |
          | SSH TCP 22
          v
Steam Deck OpenSSH
  authorized_keys: VMM key with restrict + forced command
          |
          v
/home/deck/bin/virt-ssh-dispatch
  accepts one exact libvirt-generated command
          |
          v
/home/deck/bin/virt-ssh-helper
  launches Flatpak virt-ssh-helper
          |
          v
org.virt_manager.virt-manager Flatpak
          |
          v
Deck user-session libvirt sockets
  /run/user/1000/libvirt/
          |
          v
QEMU/KVM user-session
```

The Deck does not have a native host `virt-ssh-helper`, native `nc` command, or native system libvirt daemon established for this integration. The helper is provided by the installed virt-manager Flatpak and is exposed through a user-owned wrapper.

## 3. Dedicated client key

The private key remains on Linux Mint:

```text
/home/laco/.ssh/id_ed25519_vmm_steamdeck
/home/laco/.ssh/id_ed25519_vmm_steamdeck.pub
```

- Comment: `Linux-Mint-to-Steam-Deck-VMM`
- Fingerprint: `SHA256:pE2DyTecsF8+XYy3VRM3SXhb/Rp67FTYMOzTQLlv+bs`
- The private key is passphrase-protected and must never be copied to the Deck or committed to Git.
- The corresponding public key is the third entry in `/home/deck/.ssh/authorized_keys` (as installed on 2026-12-03).
- The existing general administration key remains separate:
  `SHA256:pFpy9JttHiixRdUseIYi76aAXTD+PWp4UlkiEDFHL64`.

The VMM key's authorized-key entry uses this structure (public key material intentionally omitted):

```text
restrict,command="/home/deck/bin/virt-ssh-dispatch" ssh-ed25519 <VMM_PUBLIC_KEY> Linux-Mint-to-Steam-Deck-VMM
```

`restrict` disables SSH capabilities not needed by this integration, including PTY, agent forwarding, and TCP forwarding. The forced command prevents this key from being used as a general-purpose shell login. Keep the existing administration key entries unchanged.

## 4. Steam Deck helper wrapper

File: `/home/deck/bin/virt-ssh-helper`

```sh
#!/bin/sh
exec /usr/bin/flatpak run \
  --command=virt-ssh-helper \
  org.virt_manager.virt-manager "$@"
```

Expected ownership and permissions:

- Owner: `deck:deck`
- Mode: `0755`

This wrapper launches the helper bundled in the Flatpak. Do not install it into `/usr/bin` or `/usr/local/bin`, and do not disable SteamOS read-only protection for this purpose.

## 5. Restricted SSH dispatcher

File: `/home/deck/bin/virt-ssh-dispatch`

Current implementation:

```sh
#!/bin/sh

case "$SSH_ORIGINAL_COMMAND" in
    "sh -c 'virt-ssh-helper 'qemu:///session''")
        exec /home/deck/bin/virt-ssh-helper qemu:///session
        ;;
    *)
        printf '%s\n' "VMM SSH dispatcher: rejected command" >&2
        exit 126
        ;;
esac
```

Expected ownership and permissions:

- Owner: `deck:deck`
- Mode: `0700`

The exact accepted command was captured from libvirt's SSH invocation:

```text
sh -c 'virt-ssh-helper 'qemu:///session''
```

The dispatcher deliberately matches this exact string and then invokes the helper with a fixed `qemu:///session` argument. It does not evaluate arbitrary client-supplied commands or accept an arbitrary URI.

Syntax check:

```bash
sh -n /home/deck/bin/virt-ssh-dispatch
```

Do not broaden the case pattern to `*`, accept arbitrary arguments, or change the fixed URI without a deliberate security and architecture review.

## 6. Working CLI connection

Run on Linux Mint:

```bash
virsh -c 'qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck' uri

virsh -c 'qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck' list --all
```

Verified on 2026-12-03:

- Both commands completed without a connection error.
- The URI query returned the remote connection URI.
- `list --all` returned a valid table with no defined guests.
- The dedicated VMM key was loaded in the Mint SSH agent alongside the separate administration key.

The `keyfile` URI parameter explicitly selects the dedicated VMM private key. Keep it in the connection URI when using this client identity.

## 7. Important distinction: `/session` versus `/system`

These paths are different libvirt connection targets:

- `/session` targets the authenticated user's libvirt session. This is the only mode implemented and tested by this integration.
- `/system` targets the host-wide system libvirt instance. It is not an alias for the user session.

The current Steam Deck configuration for this project uses the Flatpak helper and user-session sockets. A native system libvirt daemon and system-mode remote access have **not** been installed or configured.

A virt-manager-generated URI of:

```text
qemu+ssh://deck@192.168.1.161/system
```

is therefore not compatible with the currently tested session-only dispatcher. The observed error:

```text
sh: line 1: nc: command not found
```

shows that the attempted remote command tried to execute `nc` (netcat), which was not found. This is consistent with the GUI's `/system` transport attempt, but the error alone does not establish which SSH key was selected. Installing netcat alone would not create or enable a system libvirt daemon and would not make `/system` equivalent to `/session`.

Do not change the dispatcher to accept `/system`, install packages, enable system services, or modify SteamOS system files as a workaround. A system-session design would be a separate project decision requiring architecture, persistence, security, and recovery review.

### GUI connection status

The virt-manager GUI currently constructs a `/system` URI in the reported Add Connection workflow, and the user cannot edit that URI in the dialog. That creates two separate mismatches: `/system` is not the implemented session target, and the generated URI does not explicitly include the VMM `keyfile` parameter. The `nc: command not found` message does not identify which SSH key the GUI selected. If the restricted VMM key is selected for a command other than the exact allowlisted session-helper invocation, the dispatcher should reject it. The CLI session connection is proven; the GUI session connection and its selected SSH identity are not yet proven.

A possible client-side way to supply an explicit URI without editing the dialog is to launch virt-manager with the tested URI:

```bash
virt-manager --connect 'qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck'
```

This launch method is documented here as a proposed next test, not as a verified result. Confirm the installed virt-manager supports the option with `virt-manager --help`. If it opens the session connection successfully, use that URI consistently; do not create or select the `/system` connection.

## 8. Troubleshooting

| Symptom | Meaning / next step |
|---|---|
| `virt-ssh-helper: command not found` | Helper lookup did not reach the forced dispatcher or the selected key/connection is not the VMM one. Check the URI's `keyfile` and VMM authorized-key entry. |
| `VMM SSH dispatcher: rejected command` | The received SSH command did not exactly match the allowlisted command. Capture `SSH_ORIGINAL_COMMAND` for diagnosis before changing the allowlist. |
| `could not proxy traffic: internal error: EOF on stdin` from a direct SSH helper test | Expected when invoking the helper manually without a libvirt client supplying its protocol stream. Test with `virsh`, not a plain SSH command. |
| `nc: command not found` with a `/system` URI | The GUI attempted a netcat-based system-mode command. This does not identify the selected SSH key and is not proof that the session helper is broken. |
| `/system` fails while CLI `/session` succeeds | Expected with the current session-only architecture. Do not install netcat as a substitute for system libvirt. |

Useful Mint checks:

```bash
ssh-add -l

timeout 20s virsh -c 'qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck' uri

timeout 20s virsh -c 'qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck' list --all
```

Useful Deck checks:

```bash
stat -c '%A %a %U:%G %n' \
  /home/deck/bin/virt-ssh-helper \
  /home/deck/bin/virt-ssh-dispatch \
  /home/deck/.ssh/authorized_keys

sed -n '1,80p' /home/deck/bin/virt-ssh-helper
sed -n '1,100p' /home/deck/bin/virt-ssh-dispatch
```

Never share the private key. Review and redact logs before publishing them.

## 9. Backup, recovery, and lifecycle

Relevant Steam Deck user files:

- `/home/deck/bin/virt-ssh-helper`
- `/home/deck/bin/virt-ssh-dispatch`
- `/home/deck/.ssh/authorized_keys` (contains all authorized public keys; preserve unrelated entries)
- `/home/deck/.bashrc` (a PATH change was made during an earlier experiment; the dispatcher-based connection does not depend on that PATH change)
- `/home/deck/vmm-ssh-command.log` (temporary diagnostic log created while capturing the original command; removal has not been confirmed)

Relevant Mint client files:

- `/home/laco/.ssh/id_ed25519_vmm_steamdeck` — private key; protect and back up securely, never commit.
- `/home/laco/.ssh/id_ed25519_vmm_steamdeck.pub` — public key.

A backup of `authorized_keys` was created before adding the VMM key:

```text
/home/deck/.ssh/authorized_keys.backup-vmm-dispatch-20261203-171250
```

A separate earlier backup of the same file and an SSH policy backup were created during a failed environment-variable experiment and then restored. Do not assume those older backups represent the current state without comparing them.

All integration files are under `/home/deck`, and the helper is supplied by the Flatpak. This avoids installing native host libvirt packages or changing system SSH configuration. Normal SteamOS updates and Flatpak updates still require revalidation; no guarantee is made for factory reset, user-data erase, re-image, or incompatible Flatpak updates.

After a SteamOS or Flatpak update, verify the wrapper still launches, check the installed helper version, run the CLI `virsh` tests, and confirm the GUI workflow separately. Preserve the existing administration key as the recovery path.

## 10. Change log

- **2026-12-03:** Dedicated ED25519 VMM key created on Mint and added to Deck `authorized_keys` with `restrict` and a forced dispatcher.
- **2026-12-03:** Flatpak helper wrapper and fixed-session dispatcher created under `/home/deck/bin`.
- **2026-12-03:** Captured libvirt's exact SSH command and adjusted the dispatcher to match it.
- **2026-12-03:** `virsh` remote URI and `list --all` tests succeeded using the dedicated VMM key and `/session`.
- **Pending:** virt-manager GUI connection using the explicit `/session` URI.
- **Not implemented:** remote `/system` libvirt access.
