# Steam Deck VMM Remote Access — Linux Mint to SteamOS

| Item | Verified value |
|---|---|
| Status | Remote libvirt management and virt-manager SPICE console both successfully tested |
| Client | Linux Mint 22.3, user `laco` |
| Client address observed | `192.168.1.169` |
| Host | Steam Deck OLED, SteamOS, `deck@Laco` |
| Host address observed | `192.168.1.161` |
| SSH port | TCP 22 |
| Connection type | QEMU/KVM user session |
| Working libvirt URI | `qemu+ssh://deck@steamdeck-vmm/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck` |
| VMM public-key fingerprint | `SHA256:pE2DyTecsF8+XYy3VRM3SXhb/Rp67FTYMOzTQLlv+bs` |
| Deck Flatpak | `org.virt_manager.virt-manager` 5.1.0 |
| Flatpak helper | `virt-ssh-helper` 12.10.0 |

## 1. Purpose and scope

This document records the complete, tested remote VMM integration: dedicated SSH identity, restricted libvirt helper dispatch, and a native-Python SPICE console relay used by Linux Mint to manage the Steam Deck's **QEMU/KVM user session**.

It is an extension of the existing [Steam Deck SSH LAN administration project](../README.md). It does not replace or alter the general Mint administration key, Windows key, OpenSSH baseline, firewall policy, or SteamOS system packages.

The management connection and graphical console were verified on 2026-12-03. The remote VM inventory included the running `archlinux` guest, and virt-manager successfully opened its SPICE console.

**Client-side SSH-agent caveat:** A separate Linux Mint 22.3 Cinnamon logout/login issue was reproduced on 2026-12-08: after logging out and back in, GNOME Terminal could lose `SSH_AUTH_SOCK` even while the GNOME Keyring agent/socket remained available. A reboot restored it in the tested case. This is documented in [SSH on SteamOS — Troubleshooting, section 13](./SSH%20on%20SteamOS%20%E2%80%94%20Troubleshooting.md#13-linux-mint-client-side-ssh-agent-environment). No causal link to the VMM integration has been established; do not modify the VMM identity or Steam Deck configuration to address it.

## 2. Architecture

```text
Linux Mint 22.3
  virsh / virt-manager
  SSH alias: steamdeck-vmm
  dedicated VMM private key
          |
          | SSH TCP 22
          v
Steam Deck OpenSSH
  authorized_keys: restrict + forced command
          |
          v
/home/deck/bin/virt-ssh-dispatch
       |                         |
       | exact libvirt command   | other command -> strict Python validation
       v                         v
virt-ssh-helper           virt-spice-relay
Flatpak helper            native /usr/bin/python
       |                         |
       v                         v
Flatpak session libvirt   127.0.0.1:SPICE_PORT
       |                         |
       v                         v
QEMU/KVM user session     loopback-only QEMU SPICE listener
```

The management and console streams are separate SSH subprocesses. The libvirt route uses the Flatpak-provided `virt-ssh-helper`; the graphical-console route uses a user-owned Python relay to connect to the guest's loopback-only SPICE TCP listener. Neither route requires a general shell or SSH TCP forwarding.

The Deck does not need native `nc` or a native system libvirt daemon for this integration. The libvirt helper is provided by the installed virt-manager Flatpak and exposed through a user-owned wrapper. Both management and graphical-console paths have been runtime-tested.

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
        exec /usr/bin/python /home/deck/bin/virt-spice-relay
        ;;
esac
```

Expected ownership and permissions:

- Owner: `deck:deck`
- Mode: `0700`

The exact libvirt management command remains allowlisted and invokes the wrapper with the fixed `qemu:///session` argument. All other requests are handed to the Python relay, which independently validates the complete `SSH_ORIGINAL_COMMAND` against the one supported virt-manager SPICE command template. The dispatcher does not execute the client command or pass it to a shell for evaluation.

The Python relay rejects any request that does not match the template, including altered host addresses, mismatched ports, out-of-range ports, extra commands, or unexpected arguments. Do not replace this validation with a wildcard shell execution path.

Syntax checks:

```bash
sh -n /home/deck/bin/virt-ssh-dispatch
/usr/bin/python /home/deck/bin/virt-spice-relay --self-test
```

The relay's self-test checks seven valid/invalid command cases. Re-run it after modifying the relay.

## 6. Working CLI and GUI connection

Mint SSH configuration includes this dedicated host alias:

```sshconfig
Host steamdeck-vmm
    HostName 192.168.1.161
    User deck
    Port 22
    IdentityFile ~/.ssh/id_ed25519_vmm_steamdeck
    IdentitiesOnly yes
```

This ensures the separate SSH process used for the SPICE console selects the VMM identity. The libvirt URI also explicitly names the key file:

```bash
URI='qemu+ssh://deck@steamdeck-vmm/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck'
virsh -c "$URI" list --all
virt-manager --connect "$URI"
```

Verified on 2026-12-03:

- `ssh -G steamdeck-vmm` reported `user deck`, `hostname 192.168.1.161`, `port 22`, `identitiesonly yes`, and the VMM identity file.
- An interactive SSH attempt was rejected by the forced-command dispatcher, as intended.
- `virsh list --all` succeeded and showed `archlinux` running.
- Launching virt-manager with the explicit `/session` URI opened the remote connection and the Arch graphical SPICE console successfully.

Keep both the alias and explicit `keyfile` URI parameter. The alias governs the separate console SSH process; the URI keyfile explicitly selects the management connection identity.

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

The generic Add Connection workflow initially produced a `/system` URI, which is not the session target used by this project. The verified workflow is to launch virt-manager with the explicit `/session` URI and dedicated key file:

```bash
virt-manager --connect 'qemu+ssh://deck@steamdeck-vmm/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck'
```

This workflow is runtime-verified, including successful opening of the Arch VM's graphical SPICE console. Do not select `/system` for this session-only integration.

## 8. Implementation audit and SPICE tunnel design

### 8.1 Security and implementation audit

The current implementation has these properties:

- The VMM identity is separate from the general administration identity.
- The VMM authorized-key entry uses `restrict` and a forced command; it does not grant an interactive shell, PTY, agent forwarding, or SSH TCP forwarding.
- The dispatcher matches the exact libvirt management command and invokes the wrapper with a fixed `qemu:///session` argument.
- Other requests are passed to the Python relay, which validates the complete expected SPICE command before using the parsed port.
- The relay never executes `SSH_ORIGINAL_COMMAND`, invokes a shell, or evaluates the submitted `nc` script.
- The wrapper invokes one named Flatpak application command and forwards its arguments as separate shell arguments.
- The Mint host alias pins the console SSH process to the dedicated VMM identity.

The current dispatcher and relay were installed on the Deck and their permissions checked. The management and console paths both succeeded at runtime. This is a review of the tested implementation; revalidate after changes to virt-manager, Flatpak, or SteamOS.

### 8.2 Why the SPICE console needs a separate relay

Virt-manager uses a separate SSH subprocess for graphical-console tunnelling. The installed Mint virt-manager 4.1.0 command was captured directly from `SSH_ORIGINAL_COMMAND`:

```text
sh -c 'nc -q 2>&1 | grep "requires an argument" >/dev/null;if [ $? -eq 0 ] ; then   CMD="nc -q 0 127.0.0.1 5900";else   CMD="nc 127.0.0.1 5900";fi;eval "$CMD";'
```

For this running Arch guest, the console uses a TCP SPICE listener at `127.0.0.1:5900`, not a Unix-domain socket. The Deck's `ss` output and QEMU process configuration confirmed that it is bound only to loopback. Native Python successfully connected to that endpoint before relay implementation.

The console subprocess does not inherit the libvirt URI's `keyfile` parameter as an SSH `-i` option. The Mint SSH alias `steamdeck-vmm` with `IdentityFile` and `IdentitiesOnly yes` makes identity selection deterministic for this separate process.

The upstream maintainer discussion in [virt-manager issue #439](https://github.com/virt-manager/virt-manager/issues/439) explains why virt-manager's graphical-console tunnel historically uses netcat separately from the libvirt helper. This implementation replaces that remote netcat operation for the observed command template with a native-Python relay.

Security boundaries:

- Do not install `nc` as a workaround.
- Do not expose the SPICE listener on a LAN interface.
- Do not enable SSH TCP forwarding or grant a general-purpose shell.
- Do not execute or `eval` the submitted remote command.
- Keep the command parser narrow and retest it if virt-manager changes its generated command or port behavior.

### 8.3 Implemented native-Python SPICE relay

Files:

- `/home/deck/bin/virt-ssh-dispatch`
- `/home/deck/bin/virt-spice-relay`

The exact command emitted by Mint virt-manager 4.1.0 was captured on the Deck:

```text
sh -c 'nc -q 2>&1 | grep "requires an argument" >/dev/null;if [ $? -eq 0 ] ; then   CMD="nc -q 0 127.0.0.1 5900";else   CMD="nc 127.0.0.1 5900";fi;eval "$CMD";'
```

The relay validates this complete command template as data. It requires the loopback address `127.0.0.1`, requires both command branches to specify the same numeric port, and restricts the port to 5900–5999. It does not run the submitted shell text, `nc`, or `eval`. The extracted port is used only to connect to `127.0.0.1` using Python's standard-library socket API.

The relay copies bytes bidirectionally between SSH stdin/stdout and the local SPICE TCP listener. Standard output carries only the SPICE stream; diagnostic messages go to standard error. The listener remains loopback-only on the Deck. The relay uses the existing `/usr/bin/python` 3.14.6; no Python packages, virtual environment, Distrobox, Podman, or system package installation are needed.

The relay's `--self-test` passed all seven command-validation tests, including rejection of out-of-range ports, changed loopback addresses, mismatched port branches, and appended commands. Python syntax compilation also passed.

The Mint SSH alias `steamdeck-vmm` pins the separate console SSH process to the dedicated VMM identity using `IdentityFile` and `IdentitiesOnly yes`. The libvirt URI retains its explicit `keyfile` parameter for management access.

### 8.4 Runtime verification and audit status

| Area | Finding | Status |
|---|---|---|
| Dedicated key and forced-command boundary | Dedicated VMM key remains restricted; general shell attempt rejected | Runtime verified |
| Libvirt management helper | `/session` connection and VM inventory succeed | Runtime verified |
| `/system` target | Not used; session-only architecture retained | Confirmed design boundary |
| SPICE command | Exact Mint virt-manager 4.1.0 command captured | Runtime observed |
| SPICE SSH identity | Mint alias selects only the dedicated VMM key | Effective SSH configuration verified |
| Python relay | Native Python syntax and seven validation cases pass | Verified |
| SPICE endpoint | `127.0.0.1:5900`; Python TCP connection succeeds | Runtime verified |
| GUI console | Arch VM graphical SPICE console opens successfully | Runtime verified |
| LAN exposure | QEMU SPICE listener remains bound to loopback | Runtime verified |

### 8.5 Operational verification

On the Steam Deck:

```bash
/usr/bin/python --version
/usr/bin/python /home/deck/bin/virt-spice-relay --self-test
sh -n /home/deck/bin/virt-ssh-dispatch
ss -lntp | grep 5900
stat -c '%A %a %U:%G %n' /home/deck/bin/virt-ssh-dispatch /home/deck/bin/virt-spice-relay
```

On Linux Mint:

```bash
ssh -G steamdeck-vmm | grep -E '^(hostname|user|port|identityfile|identitiesonly) '
URI='qemu+ssh://deck@steamdeck-vmm/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck'
virsh -c "$URI" list --all
virt-manager --connect "$URI"
```

After a SteamOS or Flatpak update, repeat these checks and open a guest console. Verify that every guest's SPICE listener remains bound to `127.0.0.1`. If virt-manager changes its generated SSH command or graphics port allocation, update and retest the strict parser deliberately; do not broaden it to arbitrary shell commands.



## 9. Troubleshooting

| Symptom | Meaning / next step |
|---|---|
| `virt-ssh-helper: command not found` | Helper lookup did not reach the forced dispatcher or the selected key/connection is not the VMM one. Check the URI's `keyfile` and VMM authorized-key entry. |
| `VMM SSH dispatcher: rejected command` | The received SSH command did not exactly match the allowlisted command. Capture `SSH_ORIGINAL_COMMAND` for diagnosis before changing the allowlist. |
| `could not proxy traffic: internal error: EOF on stdin` from a direct SSH helper test | Expected when invoking the helper manually without a libvirt client supplying its protocol stream. Test with `virsh`, not a plain SSH command. |
| `nc: command not found` during console launch | The original GUI tunnel depended on remote netcat. The implemented Python relay replaces that console-side dependency; recapture the command if a future virt-manager version changes its template. |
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
- `/home/deck/vmm-ssh-command.log` (earlier temporary diagnostic log; removal has not been confirmed)
- `/home/deck/vmm-spice-probe.log` (temporary command-capture log; contains the observed virt-manager SPICE command)
- Timestamped dispatcher backups created before the diagnostic and final relay dispatcher changes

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
- **2026-12-03:** Captured the exact SPICE SSH command generated by Mint virt-manager 4.1.0; it requests `nc` to `127.0.0.1:5900`.
- **2026-12-03:** Implemented `/home/deck/bin/virt-spice-relay` using native Python 3.14.6 and the standard library; seven command-validation tests passed.
- **2026-12-03:** Updated the forced dispatcher to preserve the exact libvirt-helper route and route other requests through strict Python validation; no submitted shell command is executed.
- **2026-12-03:** Added Mint SSH alias `steamdeck-vmm` with `IdentityFile` and `IdentitiesOnly yes` for deterministic console identity selection.
- **2026-12-03:** Verified Python access to the loopback SPICE listener, successful remote `virsh` inventory, and successful virt-manager Arch graphical console.
- **2026-12-08:** Documented the separate Mint Cinnamon/GNOME Keyring SSH-agent environment regression and linked the troubleshooting guidance; no VMM or SteamOS configuration changes were made.
- **Not implemented:** remote `/system` libvirt access; the integration intentionally uses the user session.
