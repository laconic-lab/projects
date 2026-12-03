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

The Deck does not have a native host `virt-ssh-helper`, native `nc` command, or native system libvirt daemon established for this integration. The helper is provided by the installed virt-manager Flatpak and is exposed through a user-owned wrapper. The libvirt management channel and graphical-console channel are separate SSH subprocesses; success of the former does not prove that the latter works.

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

The virt-manager GUI currently constructs a `/system` URI in the reported Add Connection workflow, and the user cannot edit that URI in the dialog. That creates two separate mismatches: `/system` is not the implemented session target, and the generated URI does not explicitly include the VMM `keyfile` parameter. The `nc: command not found` message does not identify which SSH key the GUI selected. It also does not, by itself, prove that the failed command was the `/system` libvirt management transport. There are two independent netcat use cases in this workflow: libvirt may use a proxy command for the management socket, while virt-manager separately uses `nc` for graphical-console tunnelling. The CLI session connection is proven; the GUI session connection and its selected SSH identity are not yet proven.

A possible client-side way to supply an explicit URI without editing the dialog is to launch virt-manager with the tested URI:

```bash
virt-manager --connect 'qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck'
```

This launch method is documented here as a proposed next test, not as a verified result. Confirm the installed virt-manager supports the option with `virt-manager --help`. If it opens the session connection successfully, use that URI consistently; do not create or select the `/system` connection.

## 8. Implementation audit and SPICE tunnel design

### 8.1 Static audit of the implemented management path

The implementation recorded above has these positive properties:

- The VMM identity is separate from the general administration identity.
- The VMM authorized-key entry uses `restrict` and a forced command; it does not grant an interactive shell, PTY, agent forwarding, or SSH TCP forwarding.
- The dispatcher compares the received command as a literal exact string. It does not evaluate `SSH_ORIGINAL_COMMAND`, expand user-supplied arguments, or accept an arbitrary libvirt URI.
- The accepted command is translated into a fixed absolute wrapper path and fixed `qemu:///session` argument.
- The wrapper invokes one named Flatpak application command and forwards its arguments as separate shell arguments.
- The tested CLI URI explicitly selects the dedicated VMM private key.

No weakness requiring an immediate change has been identified in the recorded dispatcher logic. This is a static review of the documented source, not a fresh on-device verification of current file contents, ownership, permissions, `authorized_keys`, or runtime behavior. The successful CLI test remains the latest runtime evidence.

### 8.2 Why the SPICE console needs a separate relay

The virt-manager upstream implementation inspected for this audit uses a second SSH process for graphical consoles. For a Unix-domain SPICE socket, its generated remote command invokes `nc -U <socket-path>`. The implementation also constructs a shell script that probes a netcat option and then executes the selected command. This is independent of the `virt-ssh-helper` process used for libvirt management. In the inspected upstream source, the console subprocess builds its SSH arguments from host, optional port, and optional username; it does not visibly pass the libvirt URI's `keyfile` value as an SSH `-i` argument. Therefore, the URI's explicit key selection for the management connection must not be assumed to select the same identity for the SPICE subprocess. The installed Flatpak version must be checked before treating this source observation as definitive for this machine.

The virt-manager maintainer confirms that `virt-ssh-helper` handles libvirt Unix-domain sockets, while virt-manager still uses netcat for graphical-console tunnels; the helper does not currently replace that console relay. See [virt-manager issue #439](https://github.com/virt-manager/virt-manager/issues/439).

Consequences for this Steam Deck:

- Installing `nc` is not the selected design.
- Exposing a SPICE TCP port on the LAN is not the selected design.
- Broadening the VMM key into a general shell or enabling SSH TCP forwarding is not acceptable.
- The existing dispatcher will reject the graphical-console command. This is intentional under the current allowlist, not a defect to fix by allowing arbitrary commands.
- The relay must carry the SPICE byte stream over the existing SSH stdin/stdout channel and connect only to the intended local Unix socket on the Deck. The console subprocess's SSH identity must also be made deterministic without weakening the forced-command restriction or changing the general administration key.

### 8.3 Approved design, not yet implemented

The approved direction is a small user-owned, purpose-built Unix-socket relay under `/home/deck/bin`, invoked only through the dedicated VMM key and the existing forced-command boundary.

The implementation must meet all of these conditions:

1. Preserve the existing exact libvirt-helper allowlist and its working behavior.
2. Add a separate, narrowly validated SPICE relay command path. Do not execute the original remote shell command, `eval` it, or invoke a general-purpose shell with client-supplied text.
3. Accept only the command shape emitted by the installed virt-manager version. The current upstream source is a reference; the exact `SSH_ORIGINAL_COMMAND` from the installed Flatpak must be captured and verified before implementation.
4. Parse the requested socket path as data, not shell syntax. Require it to be an expected Unix socket within the Steam Deck user's libvirt runtime directory; reject traversal, unexpected paths, regular files, symlinks, and non-socket endpoints.
5. Connect to the socket and relay bytes bidirectionally between that socket and SSH stdin/stdout until EOF or disconnect. Diagnostics must go to stderr only; stdout is reserved for the SPICE protocol.
6. Do not enable SSH TCP forwarding, publish SPICE on a network interface, install system packages, alter system SSH configuration, or modify the firewall.
7. Keep the relay and dispatcher under `/home/deck`, with restrictive ownership and permissions, and document backup and SteamOS-update revalidation.

The actual socket directory and filename pattern must be established from a real session/domain XML. No guest currently exists in the verified inventory, so the socket-path policy cannot yet be finalized or runtime-tested.

### 8.4 Audit status

| Area | Finding | Status |
|---|---|---|
| Dedicated key and forced-command boundary | Correct design; no general shell granted | Documented; live recheck pending |
| Libvirt management helper | CLI `/session` connection and empty inventory succeeded | Runtime verified |
| `/system` target | Not configured; must not be treated as `/session` | Confirmed design boundary |
| SPICE tunnel mechanism | Separate SSH process; upstream uses remote `nc` for Unix sockets | Source verified; installed-version command capture pending |
| SPICE SSH identity | Inspected upstream console subprocess does not pass the URI keyfile as `-i` | Installed-version behavior and selected key pending |
| Purpose-built relay | Required to preserve SSH-only console transport without installing `nc` | Approved design; not implemented |
| Socket path validation | Must be grounded in actual libvirt domain XML/runtime | Pending guest creation |
| GUI console | Not yet tested successfully | Pending |

### 8.5 Read-only checks for the next runtime audit

After a test guest exists and before changing the dispatcher, capture the actual command and domain socket configuration. Do not publish private keys or full domain XML if it contains secrets.

On the Steam Deck, temporarily log only the received command to a user-owned file with restrictive permissions, using a controlled test window; remove the diagnostic logging after capture. Also inspect the guest's graphics configuration and socket path using `virsh dumpxml <domain>` from the session connection. Confirm the socket exists and is a Unix socket, and record its owner, group, mode, and parent directory permissions.

On Linux Mint, capture virt-manager's version and the console connection attempt's error output. Test with the explicit `/session` URI and the dedicated key. The result must distinguish management connection success from console tunnel success. Record which SSH identity the console subprocess actually offers; do not infer it from the libvirt URI's `keyfile` parameter.

Do not change the dispatcher or add a relay until these runtime values are available and reviewed.

## 9. Troubleshooting

| Symptom | Meaning / next step |
|---|---|
| `virt-ssh-helper: command not found` | Helper lookup did not reach the forced dispatcher or the selected key/connection is not the VMM one. Check the URI's `keyfile` and VMM authorized-key entry. |
| `VMM SSH dispatcher: rejected command` | The received SSH command did not exactly match the allowlisted command. Capture `SSH_ORIGINAL_COMMAND` for diagnosis before changing the allowlist. |
| `could not proxy traffic: internal error: EOF on stdin` from a direct SSH helper test | Expected when invoking the helper manually without a libvirt client supplying its protocol stream. Test with `virsh`, not a plain SSH command. |
| `nc: command not found` during connection or console launch | Netcat may be required by the libvirt management proxy or by virt-manager's separate graphical-console tunnel. Identify which SSH subprocess and command failed before diagnosing `/system`, key selection, or the dispatcher. |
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

## 10. Backup, recovery, and lifecycle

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

## 11. Change log

- **2026-12-03:** Dedicated ED25519 VMM key created on Mint and added to Deck `authorized_keys` with `restrict` and a forced dispatcher.
- **2026-12-03:** Flatpak helper wrapper and fixed-session dispatcher created under `/home/deck/bin`.
- **2026-12-03:** Captured libvirt's exact SSH command and adjusted the dispatcher to match it.
- **2026-12-03:** `virsh` remote URI and `list --all` tests succeeded using the dedicated VMM key and `/session`.
- **2026-12-03:** Static audit confirmed that virt-manager's graphical-console tunnel is separate from the libvirt helper path, invokes remote netcat for Unix-socket consoles, and may use a separate SSH identity-selection path from the libvirt URI; see the implementation audit section.
- **2026-12-03:** Approved a restricted user-space SPICE relay design; no relay or dispatcher change has been made yet.
- **Pending:** capture the exact graphical-console SSH command and socket path from the installed Flatpak with a test guest.
- **Pending:** virt-manager GUI connection and SPICE console verification using the explicit `/session` URI.
- **Not implemented:** remote `/system` libvirt access or the SPICE socket relay.
