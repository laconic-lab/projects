# SSH on SteamOS — Troubleshooting

**Scope:** SteamOS host OpenSSH and LAN connectivity.  
**Status:** Diagnostic reference based on the 2026-11-06 audit.

## Contents

- [1. Before troubleshooting](#1-before-troubleshooting)
- [2. Quick status checks](#2-quick-status-checks)
- [3. Client cannot reach the Deck](#3-client-cannot-reach-the-deck)
- [4. Connection times out or is refused](#4-connection-times-out-or-is-refused)
- [5. Public-key authentication fails](#5-public-key-authentication-fails)
- [6. Host-key warning](#6-host-key-warning)
- [7. Authentication logs](#7-authentication-logs)
- [8. Forwarding and tunnels](#8-forwarding-and-tunnels)
- [9. SteamOS Devkit distinction](#9-steamos-devkit-distinction)
- [10. Firewall caution](#10-firewall-caution)
- [11. Focused escalation snapshot](#11-focused-escalation-snapshot)
- [13. Linux Mint client-side SSH agent environment](#13-linux-mint-client-side-ssh-agent-environment)

## 1. Before troubleshooting

Start with read-only diagnostics. Determine whether the failure is client-side, network/firewall-side, daemon-side, authentication-side, or host-key-related. Do not change SSH settings or firewall rules merely because a connection failed. Keep an existing working session open during approved changes. Never share private keys, passwords, or unredacted sensitive logs.

## 2. Quick status checks

On the SteamOS host:

```bash
systemctl is-active sshd
systemctl is-enabled sshd
systemctl status sshd --no-pager -l
sudo /usr/bin/sshd -t
sudo ss -lntp | grep -E 'State|sshd|:22[[:space:]]'
```

Expected audited state: `sshd.service` active and enabled; syntax check exit code 0; listener `0.0.0.0:22`.

## 3. Client cannot reach the Deck

Inspect the host network and firewall:

```bash
ip -br addr
ip route
sudo ss -lntup
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --zone=public --list-all
```

Confirm that the Deck still uses `192.168.1.161`, the client is on the intended LAN, sshd listens on TCP 22, and the active zone is attached to the expected interface. The audited SSH rich rule explicitly permits `192.168.1.169/32`.

From Windows PowerShell:

```powershell
Test-NetConnection 192.168.1.161 -Port 22
```

A successful TCP test does not prove authentication will succeed. A Windows public key being present in `authorized_keys` does not prove that its current source address is allowed by the firewall.

## 4. Connection times out or is refused

| Symptom | Possible area | Next read-only check |
|---|---|---|
| Timeout | Routing, firewall, wrong source address | Check client address, routes, active zone and rules |
| Connection refused | No listener or service failure | Check `systemctl status sshd` and `ss -lntp` |
| Host unreachable | Address or network path | Check `ip -br addr` and routes |
| Mint works, Windows fails | Client source rule or Windows network | Verify Windows source IP and firewall path |

## 5. Public-key authentication fails

Inspect effective policy:

```bash
sudo /usr/bin/sshd -T | grep -E '^(allowusers|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|permitrootlogin|authorizedkeysfile) '
stat -c '%A %a %U:%G %n' ~/.ssh ~/.ssh/authorized_keys
ssh-keygen -lf ~/.ssh/authorized_keys
```

Expected audited values: `AllowUsers deck`, public-key authentication enabled, password and keyboard-interactive authentication disabled, root login disabled, `.ssh` mode `0700`, and `authorized_keys` mode `0600`.

Do not enable password authentication as a workaround. Verify the client is selecting the intended private key and that its public counterpart is authorized.

## 6. Host-key warning

If the client reports that the remote host identification changed:

1. Stop; do not bypass the warning.
2. Obtain the current server fingerprint locally.
3. Compare it against a trusted record.
4. Determine whether the host was reinstalled or keys intentionally regenerated.
5. Update client trust records only after verification.

Audited ED25519 fingerprint:

```text
SHA256:CgY3GLIC7bEaWP7O05IrjOjkWAa38l+qeLrPoO1+UdA
```

## 7. Authentication logs

```bash
sudo journalctl -u sshd --no-pager -n 100
```

Look for accepted/failed public-key authentication, username mismatch, source address mismatch, permissions errors, and daemon startup errors. The audit showed successful public-key logins from `192.168.1.169`; that historical observation does not prove current client reachability. Review logs before sharing them.

## 8. Forwarding and tunnels

Effective settings permit TCP and agent forwarding. If a tunnel fails, inspect the client command, destination binding, effective server policy, and target service. Do not assume forwarding is disabled. Prefer loopback binding plus a deliberately configured SSH tunnel when that is the project's documented access model.

## 9. SteamOS Devkit distinction

The Devkit service is separate from `sshd.service`. The package-managed service runs as `deck` and listens on TCP 32000. Its pairing hook can request Steam client approval and invoke a helper to enable SSH and install a public key. If keys appear unexpectedly or SSH enablement changes, inspect the Devkit service and package-owned hooks before editing `authorized_keys`.

The `steam-web-debug-portforward.socket` on port 8081 is also separate from SSH.

## 10. Firewall caution

The audited public zone permits TCP and UDP ports `1024-65535`. This broad allowance is an unresolved security finding. Do not add more broad rules or treat the SSH source restriction as a complete host firewall policy. Compare runtime and permanent configuration, identify service dependencies, and obtain approval before changing rules.

## 11. Focused escalation snapshot

```bash
systemctl status sshd --no-pager -l
sudo /usr/bin/sshd -t
sudo /usr/bin/sshd -T | grep -E '^(port|addressfamily|listenaddress|allowusers|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|permitrootlogin|authorizedkeysfile|allowtcpforwarding|allowagentforwarding) '
sudo ss -lntp | grep -E 'sshd|:22([[:space:]]|$)'
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --zone=public --list-all
```

Do not include private keys or secrets. Review output before posting publicly.


## 12. VMM remote libvirt troubleshooting

The VMM CLI session connection was verified on 2026-12-03 with the dedicated key and this URI:

```text
qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck
```

### `virt-ssh-helper: command not found`

Check that the client is using the VMM URI with its `keyfile` parameter. The dedicated key's authorized-key entry must have the forced dispatcher. Do not assume the SSH agent will select the correct identity when multiple keys are loaded.

### `VMM SSH dispatcher: rejected command`

The dispatcher received a command string that did not match its exact allowlist. The known libvirt command is:

```text
sh -c 'virt-ssh-helper 'qemu:///session''
```

Capture the actual `SSH_ORIGINAL_COMMAND` for diagnosis before changing the allowlist. Do not accept arbitrary commands or arguments.

### `could not proxy traffic: internal error: EOF on stdin`

This occurred when the helper was invoked directly through a plain SSH test without a libvirt client providing its protocol stream. It does not by itself indicate a broken helper. Use the `virsh` end-to-end test.

### `nc: command not found` with a `/system` URI

This indicates the GUI attempted a different system-mode remote transport:

```text
qemu+ssh://deck@192.168.1.161/system
```

The current integration is session-only. `/system` targets a system-wide libvirt daemon, which has not been installed or configured on this Deck. Installing netcat alone will not provide that daemon and will not make the system URI equivalent to the session URI. Do not change the dispatcher to accept `/system` or modify SteamOS services as an unreviewed workaround.

### Known-good CLI test from Mint

```bash
timeout 20s virsh -c 'qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck' uri

timeout 20s virsh -c 'qemu+ssh://deck@192.168.1.161/session?keyfile=/home/laco/.ssh/id_ed25519_vmm_steamdeck' list --all
```

See [Steam Deck VMM Remote Access — Linux Mint to SteamOS](./Steam%20Deck%20VMM%20Remote%20Access%20%E2%80%94%20Linux%20Mint%20to%20SteamOS.md) for implementation, GUI status, security restrictions, and recovery.

## 13. Linux Mint client-side SSH agent environment

This is a **Linux Mint client desktop-session issue**, not a SteamOS SSH daemon failure. It was reproduced on the Linux Mint 22.3 Cinnamon client on 2026-12-08.

### Observed symptom and reproduction

The normal SSH administration key and Steam Deck SSH service were working. After a Cinnamon logout followed by logging back into the same user session, a newly opened GNOME Terminal could have an empty `SSH_AUTH_SOCK`. In that state, SSH could not automatically use the running GNOME Keyring SSH agent and could prompt for the key passphrase again.

The behaviour observed during this investigation:

- Immediately after a full reboot, GNOME Terminal reported `SSH_AUTH_SOCK=/run/user/1000/keyring/ssh` and `ssh deck@deck` connected without a passphrase prompt.
- After logging out of Cinnamon and logging back in, GNOME Terminal reported an empty `SSH_AUTH_SOCK`.
- In the same investigation, Tilix reported `SSH_AUTH_SOCK=/run/user/1000/keyring/ssh` and could connect without a passphrase prompt. Terminal launch path and inherited environment should be considered when comparing terminal applications.
- The GNOME Keyring agent process and socket were present, and explicitly pointing `ssh-add` at the keyring socket listed the loaded keys. This supports an environment-propagation diagnosis; it does not establish the underlying Cinnamon/session lifecycle cause.
- A reboot restored the expected variable in the tested session.

### Read-only diagnosis

Run these commands in the affected Mint terminal:

```bash
printf 'SSH_AUTH_SOCK=%s\\n' "${SSH_AUTH_SOCK-<unset>}"
ssh-add -l
systemctl --user show-environment | grep '^SSH_AUTH_SOCK='
ps -ef | grep -E '[s]sh-agent|[g]nome-keyring-daemon'
ls -la /run/user/$(id -u)/keyring/
```

Compare the results in a newly opened GNOME Terminal and another terminal application, and record how each terminal was launched. A terminal started from an existing shell may inherit that shell's environment; it is not an independent comparison with an application launched from the desktop menu.

If `SSH_AUTH_SOCK` is empty but the user manager still reports the keyring socket, the discrepancy is in the environment delivered to the application/session, not proof that the SSH key or remote sshd is broken. Check the keyring socket and agent state before drawing further conclusions.

### Upstream reports

The observed sequence closely matches these Linux Mint reports:

- [Linux Mint Cinnamon issue #12604 — ssh_agent problem on 2nd sessions](https://github.com/linuxmint/cinnamon/issues/12604). A report/comment describes the agent socket remaining available while Cinnamon-launched applications lose `SSH_AUTH_SOCK` after a subsequent login. A comment dated 2026-04-17 reports a similar environment on Linux Mint 22.3 / Cinnamon 6.6.7.
- [Linux Mint issue #705](https://github.com/linuxmint/linuxmint/issues/705) documents an earlier logout/login SSH-agent environment problem.

These reports are strong corroborating evidence, not proof that every detail or root cause is identical on every Mint installation. Check the upstream issue for current status and any maintainer-confirmed fix.

### Remediation policy

Do not immediately add an `SSH_AUTH_SOCK` export to `~/.bashrc` or `~/.profile`, start additional `ssh-agent` processes, disable GNOME Keyring, or change session configuration. Those are potential workarounds, not an established root-cause fix, and may mask the session problem or introduce competing agents.

First establish the baseline, reproduce the logout/login regression, compare the user-manager and application environments, and inspect existing agent/socket state. Preserve the working configuration. Apply a workaround only after its scope and consequences are understood and the user explicitly approves it.

This client-side issue has not been demonstrated to be caused by the dedicated VMM key, libvirt URI, forced-command dispatcher, or SteamOS SSH configuration. See [Steam Deck VMM Remote Access — Linux Mint to SteamOS](./Steam%20Deck%20VMM%20Remote%20Access%20%E2%80%94%20Linux%20Mint%20to%20SteamOS.md) for the separate VMM identity and transport design.

