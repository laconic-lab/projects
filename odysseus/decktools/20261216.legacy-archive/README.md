# Legacy Deck scripts — archived 2026-12-16

These files belong to the previous Odysseus deployment model and are retained for historical reference only.

## Why archived

The previous scripts managed a host-side Python/Uvicorn process through `distrobox-host-exec`, used PID and ChromaDB ownership markers, and assumed the old project root:

`/home/deck/OdysseusProject`

The current Stage 1 deployment instead uses the rootless Podman container `odysseus-box`, its persistent `odysseus-data` volume, and the `odysseus-internal` network. ChromaDB is deliberately excluded.

## Files

- `odysseus_start.sh` — legacy process/container startup script.
- `odysseus_status.sh` — legacy process, PID and ChromaDB status script.
- `odysseus_stop.sh` — legacy process and ChromaDB shutdown script.
- `odysseus_logs.sh` — legacy host-side log viewer.
- `odysseus_start.sh.before-update.20261030-053814` — preserved pre-update copy of the legacy startup script.

## Safety

**Do not execute these scripts against the current Stage 1 installation.** They are archived as source history, not supported operational tools. Use the current scripts in the parent `decktools/` directory.
