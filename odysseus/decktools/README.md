# Odysseus — Steam Deck host scripts

These scripts operate the existing restricted Stage 1 rootless Podman container.

## Files

| Script | Purpose |
|---|---|
| `odysseus-start.sh` | Start the existing container and wait for the liveness endpoint |
| `odysseus-stop.sh` | Gracefully stop only the application container |
| `odysseus-status.sh` | Show container, network, mount, port and liveness status |
| `odysseus-health.sh` | Probe the unauthenticated liveness endpoint |
| `odysseus-logs.sh` | Show recent logs; optionally follow them |

## Archive

Legacy scripts from the previous host-side Python/Uvicorn deployment are preserved, but must not be executed, in [`20261216.legacy-archive/`](20261216.legacy-archive/).

## Install on Steam Deck

Download these files into:

```text
/home/deck/odysseus-box/decktools/
```

Then run on the Steam Deck host as user `deck`:

```bash
cd /home/deck/odysseus-box/decktools
chmod 700 odysseus-*.sh
```

Do not use `sudo`, Distrobox, or a nested Podman environment.

## Usage

```bash
./odysseus-start.sh
./odysseus-stop.sh
./odysseus-status.sh
./odysseus-health.sh
./odysseus-logs.sh
./odysseus-logs.sh --tail 250
./odysseus-logs.sh --tail 100 --follow
```

The application is published only on Deck loopback at `127.0.0.1:7011`. Linux Mint access continues to use the SSH tunnel to Mint loopback port `17011`.

## Safety contract

- Fixed target: `odysseus-box`; scripts refuse to run as root.
- Start never creates or replaces a container.
- Stop uses a 45-second graceful Podman stop and verifies the stopped state.
- No script removes containers, images, volumes or networks.
- The persistent `odysseus-data` volume and `odysseus-internal` network are never modified.
- No broad prune, automatic restart, systemd unit, boot autostart, or unrelated service management.
- No credentials are read, printed or stored.
- Health means only that unauthenticated `GET /api/health` succeeds. It does not claim that authenticated `/api/ready` checks, optional tool indexing, Agent execution, or later security gates have passed.

These are host-side operational helpers, not a deployment/recovery or backup mechanism. Keep the installation guide and Phase 1.4 audit as the authoritative design and acceptance records.
