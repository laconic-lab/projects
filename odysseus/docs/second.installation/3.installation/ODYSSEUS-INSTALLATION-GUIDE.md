# Odysseus — Installation & Deployment Guide

> **Document type:** Controlled installation and deployment record  
> **Status:** IMPLEMENTATION AUTHORIZED — STAGED / NOT YET DEPLOYED  
> **Applies to:** Odysseus second rebuild  
> **Canonical path:** odysseus/docs/second.installation/3.installation/ODYSSEUS-INSTALLATION-GUIDE.md  
> **Last reviewed:** 2026-12-16

## 1. Purpose and phase separation

This document records the requirements, decisions and controlled implementation procedures for the Odysseus second rebuild. It is separate from the Phase 1.4 deployment-feasibility audit.

- **Audit 1 — Phase 1.3:** source-level security audit; closed as a source audit only.
- **Audit 2 — Phase 1.4:** deployment feasibility and runtime security audit; active.
- **Installation — 3.installation:** implementation is authorized as of 2026-12-16; deployment proceeds in controlled stages and remains subject to technical acceptance.

The audit remains the authoritative source for test evidence, technical findings, blockers and gate status. The user's explicit 2026-12-16 authorization supersedes its former conditional installation-approval rule. This guide must not rewrite audit results or turn proposals into verified facts.

**Current decision: INSTALLATION AUTHORIZED — STAGED IMPLEMENTATION.** The user's explicit authorization dated 2026-12-16 supersedes the audit's former conditional approval rule. This does not convert unresolved gates into PASS or authorize unrelated host changes.

## 2. Governing documents and order of authority

Read these documents before planning or performing deployment work:

1. [Repository Engineering & Security Baseline](../../../../deck/docs/ENGINEERING-AND-SECURITY-BASELINE.md) — shared engineering and security principles.
2. [Odysseus project README](../../../README.md) — project purpose and generation history.
3. [Second rebuild README](../README.md) — phase map and continuation instructions.
4. [Phase 1.4 Deployment Feasibility & Security Audit](../2.audit/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT.md) — authoritative evidence, blockers and authorization status.
5. This guide — controlled implementation stages and the installation record.

If this guide conflicts with current audit evidence or the shared baseline, stop and reconcile the documents before proceeding. The audit does not become an installation manual; the installation guide does not become an audit ledger.

## 3. Current known decisions and constraints

| Area | Current recorded position |
|---|---|
| Target host | Steam Deck OLED / SteamOS |
| Container manager under audit | Rootless Podman |
| Candidate upstream | odysseus-dev/odysseus |
| Source pin | 1c1509094963f9eb9445928d57f2856296057cf4 (historical audit pin; not re-approved for Stage 1) |
| PF-06 upstream review | Active dev HEAD 0c0309a147b96bdae32bd158464147be22be5c75 (2026-12-15), version 1.0.4-dev.s1; published immutable multi-arch digest sha256:4837cfad77b313133951a184f7cec2cf19ed4221a9ccd391f2b7f32adc66e1b6; CI/native tests/CodeQL/publish successful; runtime pull and acceptance pending |
| Deployment name | odysseus-box (lowercase) |
| Durable project root | /home/deck/odysseus-box/ — approved deployment location; creation pending first staged install action |
| Installation status | AUTHORIZED — staged implementation |
| Application container | Not created |
| Production network | Not created |
| Build | Not required on Steam Deck for Stage 1; published immutable image digest is the candidate; local/derived build deferred |
| Agent execution | Native shell/Python fails closed without Bubblewrap; built-in MCP disabled; no custom MCP, provider credentials or egress in Stage 1 |
| Lifecycle | Manual start/stop by default; no boot autostart or automatic restart without separate approval |
| Current Phase 1.4 state | ACTIVE — Gate 6 OPEN; Gate 7 and later gates blocked/not tested; installation authorized but technically gated |
| ChromaDB | Omitted from Stage 1; 1.5.9 remains BLOCKED — DO NOT PULL OR RUN |

These are planning constraints, not a claim that the deployment exists.


### 3.1 Target deployment architecture and security boundaries

**Architecture clarification:** the current target under evaluation is a directly managed, rootless Podman deployment on the SteamOS host. It is **not** a Distrobox containing Odysseus, and it is not “Distrobox + nested Podman”. Distrobox is not required in the application runtime path.

The broad execution model remains container-based, but the security design has been substantially constrained and is still being validated. The diagrams below describe architectural intent; they are **not** an approved or proven deployment.

#### Diagram 1 — Deployment and access architecture

This diagram shows where Odysseus runs, how its image is introduced into the runtime, and how the local user reaches the application.

```mermaid
flowchart TB
    subgraph HOST["STEAM DECK · STEAMOS HOST"]
        USER["Local user"]
        BROWSER["Local browser"]
        LOOP["Loopback endpoint<br/>127.0.0.1:7011 → container:7000"]
        PODMAN["Rootless Podman<br/>deck user"]
        PROJECT["/home/deck/odysseus-box/<br/>Deployment definitions · scripts<br/>backups · recovery"]
        SOURCE["Reviewed source and build inputs"]
    end

    subgraph RUNTIME["ROOTLESS PODMAN RUNTIME"]
        IMAGE["Reviewed immutable image<br/>Exact digest required"]
        APP["ODYSSEUS APPLICATION<br/>Non-root identity<br/>Containment compatibility unresolved"]
    end

    USER --> BROWSER
    BROWSER --> LOOP
    LOOP --> APP
    PROJECT -. "Not mounted wholesale" .-> PODMAN
    SOURCE --> IMAGE
    IMAGE --> PODMAN
    PODMAN --> APP

    classDef pending stroke-dasharray:5 5
    class LOOP,IMAGE,APP pending
```

**Reading Diagram 1**

1. **Host:** SteamOS remains the host. Podman is invoked directly in rootless mode as the `deck` user. No Distrobox is required to launch or contain the application.
2. **Build/pull:** Stage 1 uses the selected source commit and immutable multi-architecture image digest in §3.3; pulling that exact digest is authorized only through the controlled script in §6.9. The base-image digest and complete dependency lock remain insufficient for a reproducible custom build. No custom image build, mutable-tag pull or alternate image pull is authorized.
3. **Runtime:** upstream supports a direct non-root startup path, but its writable-path and execution-containment requirements are unresolved. The stock Dockerfile does not install Bubblewrap, while the reviewed native Agent shell/Python containment path requires it and fails closed without it.
4. **Host project directory:** `/home/deck/odysseus-box/` is intended for durable deployment definitions, reviewed scripts, source/build records, backups and recovery material. It must not be mounted wholesale into the application container. The proposed path was absent at the last pre-flight inspection and has not been created.
5. **Access:** upstream Compose defaults to host `127.0.0.1:7011` mapped to container port `7000`. This is a reference candidate only; the final endpoint, healthcheck and network topology remain unaccepted. No LAN/public exposure is approved.

#### Diagram 2 — Application, persistence and service boundaries

This diagram separates application state, additional writable paths and dependent services. It also makes the shared application/Agent network boundary explicit.

```mermaid
flowchart TB
    subgraph APPBOUNDARY["ODYSSEUS CONTAINER · SHARED NETWORK NAMESPACE"]
        APP["Odysseus application"]
        AGENT["Agent / tool execution"]
        WRITES["Additional writable paths<br/>logs · .ssh · .local · .cache · .npm<br/>bin · .config · llama.cpp · service caches<br/>Mount/tmpfs/image design pending"]
        APP <--> AGENT
        APP <--> WRITES
    end

    subgraph STORAGE["PERSISTENT APPLICATION STATE"]
        DATA[("/app/data<br/>Sensitive state: keys · database · vault<br/>user state · uploads · Agent workspace")]
    end

    subgraph PRIVATE["RESTRICTED PODMAN SERVICE NETWORK · PROPOSED"]
        CHROMA["ChromaDB service<br/>1.5.9 BLOCKED — DO NOT PULL OR RUN"]
        CHDATA[("/data<br/>Separate named volume")]
        SEARX["SearXNG<br/>Compatibility not accepted"]
    end

    APP <--> DATA
    APP -. "Private service access only<br/>final topology pending" .-> CHROMA
    CHROMA <--> CHDATA
    APP -. "Optional service<br/>not approved" .-> SEARX

    NOTE["SECURITY LIMITATION<br/>Agent subprocesses share the application's<br/>network namespace. Podman network policy<br/>does not create Agent-only egress isolation."]
    AGENT -. "Same network namespace" .-> NOTE

    classDef blocked stroke:#dc2626,stroke-width:2px
    classDef pending stroke-dasharray:5 5
    class CHROMA blocked
    class WRITES,SEARX,NOTE pending
```

#### Filesystem layout — host versus container

The following table is the practical map of the two filesystems. The host project directory and the container's `/app` directory serve different purposes; they are not matching directories and the host project root is not mounted wholesale into Odysseus.

| Scope | Path | Purpose and contents | Storage / access model |
|---|---|---|---|
| SteamOS host | `/home/deck/odysseus-box/` | Durable deployment definitions, reviewed scripts, non-secret configuration, source/build records, backups and recovery material | Host-side project area. Separate from application data; not mounted wholesale into the container. |
| Odysseus container | `/app/` | Application working directory: application code, configuration, runtime directories and the `/app/data` mountpoint | Container filesystem. Stage 1 root filesystem is read-only except for explicitly defined mounts. |
| Persistent application state | `/app/data/` | Database(s), application encryption key, authentication/vault/session state, user state, uploads, personal documents, memory/RAG state and Agent workspace | One Podman-managed named volume, `odysseus-data`, mounted read/write. Durable and sensitive; host access is mediated through Podman. |
| Additional writable runtime paths | `/app/logs`, `/app/.ssh`, `/app/.local`, `/app/.cache`, `/app/.npm`, `/app/bin`, `/app/.config`, `/app/llama.cpp`, `/app/services/cache/search` | Other directories checked by the upstream non-root startup contract | Stage 1 uses bounded tmpfs overlays for these paths. They are runtime-only, not part of the durable application-data volume, and their contents must be treated as disposable. |

**Important:** `/app/data` is the persistent application-state location *inside the container*. It is not a host directory named `/app/data`. Podman manages the volume's physical storage and translates ownership through the rootless user namespace. Use the inspection and export procedures in §6.5.1 rather than browsing or changing Podman's storage directory directly.

The list of additional writable paths describes the Stage 1 compatibility overlays, not a promise that every related feature is enabled. In particular, shell/Python execution, SSH integrations, mutable user-installed tools and other deferred capabilities remain governed by the Stage 1 feature profile and the Phase 1.4 audit.


**Reading Diagram 2**

1. **Application state:** `/app/data` is the primary sensitive-state volume candidate. It can contain application keys, authentication/vault/database/user state, uploads and Agent workspace. A named volume does **not** by itself prevent the Agent from accessing those files.
2. **Additional writable paths:** the stock upstream startup contract checks multiple writable directories, including `/app/logs`, `/app/.ssh`, `/app/.local`, `/app/.cache`, `/app/.npm`, `/app/bin`, `/app/.config`, `/app/llama.cpp` and `/app/services/cache/search`. Each path must be classified as a narrowly scoped persistent volume, bounded tmpfs, or removed through a reviewed feature/image change. No additional mount is approved by this review.
3. **ChromaDB:** the intended design is a separate internal-only service with its own `/data` named volume, no host-published port and independent backup/recovery. The 1.5.9 image remains **BLOCKED — DO NOT PULL OR RUN**. Internal networking does not protect the service from a compromised application peer that can reach it.
4. **Other services:** upstream Compose includes SearXNG and ChromaDB dependencies plus a separate ntfy service. SearXNG is separately digest-pinned upstream, but compatibility with the final Podman topology is not accepted. ntfy is not shown as an approved runtime dependency.
5. **Network boundary:** the application and its Agent subprocesses share a network namespace. Podman network restrictions therefore apply to both; they do not provide Agent-only egress isolation. The final topology and egress policy remain pending.

#### Security-boundary interpretation

Use the following conventions when reading both diagrams:

| Visual convention | Meaning |
|---|---|
| Solid connection | Architectural relationship shown by the current target design; not proof of runtime enforcement |
| Dashed connection | Proposed, unresolved or not yet accepted relationship |
| Red component | Explicitly blocked; must not be deployed |

The diagrams distinguish architecture from acceptance evidence. A solid line does not mean that a security control has passed runtime testing.

**What is deliberately not shown as settled**

- Final UID/GID mapping and volume ownership.
- Exact application and service image digests and build provenance.
- Final application writable-path/mount contract.
- Bubblewrap availability and effective execution containment in rootless Podman.
- Agent-specific network isolation.
- Final network topology, egress policy and application port.
- A safe ChromaDB replacement image.
- Approved feature profile and enforceable workload/resource limits.
- Backup, restore and recovery acceptance.

This section is an architecture explanation, **not an installation recipe or authorization**. The user's separate 2026-12-16 authorization permits only the restricted Stage 1 actions in §§6.8–7; these diagrams do not authorize any additional image, container, mount or host-resource change.

### 3.2 PF-06 upstream source/build review — 2026-12-12

**Status: EVIDENCE CAPTURED — ACCEPTANCE INCOMPLETE.**

**Repository and source baseline**

- The active upstream repository is [odysseus-dev/odysseus](https://github.com/odysseus-dev/odysseus), whose default branch is `dev`.
- The reviewed branch head is [`57c3bcea9fab5a45b3b5a3f6b122cc7fa8471f16`](https://github.com/odysseus-dev/odysseus/commit/57c3bcea9fab5a45b3b5a3f6b122cc7fa8471f16).
- The recorded Phase 1.4 pin [`1c1509094963f9eb9445928d57f2856296057cf4`](https://github.com/odysseus-dev/odysseus/commit/1c1509094963f9eb9445928d57f2856296057cf4) is an ancestor **236 commits behind** that branch head. It remains the historical audit input; changing the build baseline requires an explicit source-baseline reconciliation.
- [odysseus-dev/odysseus-current](https://github.com/odysseus-dev/odysseus-current) is a separate repository whose reviewed `dev` head is the commit titled “Initial public snapshot” (`142b93ad86073efb24981df385423f58fe5376b1`). Its Dockerfile is older and materially simpler than the active repository's current Dockerfile. It is not treated as the current deployment source.

**Build and supply-chain observations**

- The active [Dockerfile](https://github.com/odysseus-dev/odysseus/blob/57c3bcea9fab5a45b3b5a3f6b122cc7fa8471f16/Dockerfile) uses `python:3.14.10-slim` without an immutable base-image digest. Apt packages are installed without exact package-version pins.
- The current `requirements.txt` is not a complete hash-locked dependency set. The Dockerfile installs it with ordinary `pip install -r requirements.txt`. `requirements-bootstrap.txt` hash-pins the bootstrap pip and certifi wheels only; it does not lock the complete application dependency graph.
- The Docker CLI is version-pinned and its downloaded archive is checksum-verified. This does not make the rest of the image build reproducible.
- The [container publish workflow](https://github.com/odysseus-dev/odysseus/blob/57c3bcea9fab5a45b3b5a3f6b122cc7fa8471f16/.github/workflows/docker-publish.yml) builds `linux/amd64` and `linux/arm64` on separate runners and publishes a multi-architecture GHCR manifest. The `ci / docker publish` run for the reviewed head reported success. The exact resulting registry manifest digest has not been captured or accepted.
- The Steam Deck's x86_64 architecture corresponds to the workflow's `linux/amd64` target. At the time of PF-06 review, no build, image pull or target-host compatibility test had been performed. The Stage 1 pull is now authorized only for the immutable digest in §3.3; it has not yet been executed. The intended no-toolchain-on-SteamOS route remains the verified GHCR image.

**Application runtime and filesystem contract**

- The upstream Dockerfile creates an `odysseus` account at UID/GID `1000:1000`. The normal entrypoint starts with root initialization, adjusts the service identity and directory-root ownership, then drops privileges. Upstream also documents direct non-root startup (for example `--user 1000:1000`), which bypasses root initialization and requires all mounted paths to be pre-provisioned.
- The non-root startup check in `docker/container_setup.py` requires writable directories at `/app/data`, `/app/logs`, `/app/.ssh`, `/app/.local`, `/app/.cache`, `/app/.npm`, `/app/bin`, `/app/.config`, `/app/llama.cpp` and `/app/services/cache/search`. An existing `/app/.cache/huggingface` path has a separate read-only-access allowance.
- Upstream Compose mounts `/app/data`, `/app/logs`, `/app/.ssh`, `/app/.cache/huggingface` and `/app/.local`. Other startup-checked directories are writable image directories in the normal writable-root deployment.
- Consequently, the current one-volume `/app/data` proposal is not a complete writable-path contract for the stock image. A read-only root filesystem would require explicit bounded tmpfs/volume mounts or a reviewed image/startup change for every required writable path. No additional mount is approved by this review.
- The upstream server listens on container port `7000`; Compose defaults to host `127.0.0.1:7011`. Its Compose service also depends on healthy SearXNG and a started ChromaDB service. ntfy is a separate service. These are upstream defaults, not an accepted deployment recipe.

**Agent execution compatibility and network boundary**

- [`src/containment.py`](https://github.com/odysseus-dev/odysseus/blob/57c3bcea9fab5a45b3b5a3f6b122cc7fa8471f16/src/containment.py) sets enforcing mode and requires filesystem, process-tree and wall-clock containment for model-reachable native subprocesses. Bubblewrap is the Linux mechanism that provides the required filesystem/process-tree dimensions; the weaker process-group mechanism does not satisfy them, so execution fails closed when Bubblewrap is unavailable.
- The active Dockerfile's apt package list does **not** install Bubblewrap. Therefore the stock image has no evidenced path to satisfy the current native Agent shell/Python containment contract. Adding Bubblewrap to a derived image would still require a functional probe inside the actual rootless Podman runtime; package presence alone is not acceptance.
- The native execution spec defaults to inherited networking. Network isolation is added only when a caller explicitly requests it; the standard `agent_spec` path does not do so. The application and its Agent subprocesses share the container network namespace, so a Podman network restriction applies to both. It does not create Agent-only egress isolation.
- `THREAT_MODEL.md` still describes a “No shell/filesystem sandbox” gap, while current `src/containment.py` and `specs/shell-mcp.md` describe the Bubblewrap-based enforcing path. This documentation discrepancy must be reconciled before using the threat-model text as current implementation evidence.

**PF-06 disposition**

Source and build inputs have been inspected, but PF-06 is **not accepted as PASS**. The current dev commit and immutable multi-arch image digest are recorded in §3.3; base-image and full dependency immutability remain unresolved, and exact Deck pull/runtime provenance is pending. The stock image's writable-path contract requires bounded writable overlays, and native Agent shell/Python execution fails closed without Bubblewrap. No image was pulled to the Steam Deck and no host resource was changed during this source review; that statement records the 2026-12-12 review state. The Stage 1 image pull is now authorized but has not yet occurred.

### 3.3 Current Stage 1 source and image candidate — 2026-12-16

The active upstream branch advanced after the 2026-12-12 review. The current Stage 1 candidate is:

- Repository: odysseus-dev/odysseus, branch dev.
- Source commit: 0c0309a147b96bdae32bd158464147be22be5c75 (interim-1.0.4-dev.s1, 2026-12-15).
- Immutable image: ghcr.io/odysseus-dev/odysseus@sha256:4837cfad77b313133951a184f7cec2cf19ed4221a9ccd391f2b7f32adc66e1b6.
- Human-readable immutable tag: 1.0.4-dev.s1.0c0309a.
- CI, native test suites, CodeQL and multi-architecture Docker publish all succeeded for this commit.
- This is a development prerelease, not a stable release. It is selected only as a restricted Stage 1 candidate; the image must be pulled by digest and its local metadata verified before container creation.

The stock image supports direct non-root startup as UID/GID 1000:1000. Its setup hook generates a one-time administrator password under /app/data when no password is supplied. The password file is mode 0600, is removed after first login/password rotation, and must be retrieved locally on the Deck without copying it into logs or this chat.

The stock image does not install Bubblewrap. Native Agent shell/Python execution therefore fails closed in the shipped enforcing mode. Stage 1 deliberately does not attempt to enable it. Built-in MCP registration is disabled, no custom MCP server is configured, and no provider credentials are supplied.

## 4. Durable host layout and SteamOS-update resilience

### 4.1 Required project root

The future deployment must keep its durable project definition and recovery material under /home/deck/odysseus-box/.

Proposed layout (not a final mount allowlist):

- home/ — optional dedicated HOME for a separately selected tool; not an Odysseus application bind mount and not a Distrobox requirement
- config/ — reviewed deployment settings; no secrets in Git
- scripts/ — reviewed start/stop/repair/backup helpers
- source/ — pinned source and build inputs, if retained on host
- binaries/ — rebuildable or restorable host-side artifacts, if needed
- data/ — persistent application state, subject to approved mount design
- logs/ — separate operational logs only if justified
- backups/ — local recovery snapshots; an independent backup is still preferred

This is a proposed layout, not a final mount allowlist. Gate 6 and the remaining audit must determine which paths are actually mounted into the application, with what identity and access mode. A directory existing under this root does not mean it should be writable or even visible inside the container.

### 4.2 SteamOS resilience requirements

SteamOS updates may replace or reset host-managed system files and packages. Therefore:

- Do not place essential Odysseus configuration, scripts, deployment definitions or recovery instructions solely in mutable SteamOS system paths.
- Treat the application container/image layer as reproducible and disposable, not the only copy of deployment knowledge or valuable data.
- Preserve exact source revision, image digests, runtime configuration, UID/GID mapping, mount allowlist, network policy and required package/tool versions.
- Keep durable configuration and recovery scripts beneath /home/deck/odysseus-box/.
- Keep valuable application state independently backed up; do not assume a container image or container export is a data backup.
- Keep a known-good build or restorable binary artifact where technically appropriate, alongside the pinned source and reproducible rebuild procedure.
- Before and after a SteamOS update, perform read-only compatibility checks first. Revalidate Podman, storage, namespaces, UID/GID maps, cgroups, mounts, networking and any host dependencies before repair or rebuild.
- If runtime binaries are damaged or incompatible, prefer a controlled rebuild/repair in a separate staging location, verify it, and only then replace the working artifact. Preserve a dated rollback copy.
- Never solve an update problem by disabling SteamOS read-only protections or making broad host modifications without a separately reviewed justification and explicit approval.

The repair runbook, binary provenance and post-update acceptance tests remain pending. They are required before relying on an automatic repair path, but do not prevent the restricted Stage 1 manual deployment.

## 5. Distrobox deployment convention — separate from the application runtime

**Architecture decision for the current plan:** Distrobox is not the Odysseus application runtime. The application target is direct rootless Podman as described in §3.1. This section records the repository convention only in case a separate Distrobox is later chosen for development or maintenance.

**Project convention:** if Distrobox is used for Odysseus or another project in this repository, keep that project's deployment rooted under /home/deck/<project-name>/. For this project the name is odysseus-box.

For a Distrobox-based environment, the intended dedicated HOME candidate is:

/home/deck/odysseus-box/home

This convention is about predictable, durable project placement and recovery. It does not mean:

- mounting the entire host /home/deck into an application container;
- granting access to sibling projects, SSH keys, credentials, Podman sockets or host runtime sockets;
- assuming Distrobox --home alone creates a security sandbox;
- switching the current audited rootless-Podman architecture to Distrobox.

Distrobox deliberately integrates with the host. If it is selected for a maintenance/development environment, inspect the actual --home path, user identity, mounts, devices, sockets, namespaces and environment. If it is selected as an application runtime, that is a material architecture change and must return to audit/design review before use. The application trust boundary must remain independently enforced.

## 6. Security requirements inherited from Phase 1.4

The following are requirements for any proposed initial deployment profile. They are not yet proof of implementation.

### 6.1 Identity, mounts and host access

- Use a fixed, non-root application identity.
- Do not use the default rootless mapping that maps container root to host UID 1000 as the preferred application boundary.
- Do not assume --userns=auto works; the recorded attempts failed with the available subordinate-ID allocation.
- The tested --userns=nomap bind-mount ownership-repair sequence failed (UID-04 scoped FAIL). Do not repeat it as if it were a working solution.
- Resolve named-volume ownership and application-identity access through the remaining evidence gates.
- Do not mount the host home broadly.
- Do not mount SSH credentials, provider keys, Podman/Docker sockets, unrelated project paths or host runtime sockets.
- Keep the effective mount allowlist narrow, documented and tested.
- Do not use privileged mode, host networking, host PID/IPC namespaces or broad host mounts as shortcuts.
- Drop all unnecessary capabilities; require no-new-privileges and a read-only root filesystem where the selected application profile permits it.

### 6.2 Application state

The source review identifies /app/data as the primary sensitive application-state root. It may contain the app key, auth/vault/session data, database and user uploads. It is not an Agent sandbox. PF-06 also confirms that the stock upstream image requires additional writable runtime directories outside /app/data; their persistent-versus-ephemeral disposition remains unresolved.

- Keep DATA_DIR and DATABASE_URL consistent and explicitly verified.
- Back up the complete required application state consistently.
- Do not assume that a volume boundary restricts what an Agent can do within that volume.
- Do not add separate mounts for paths not justified by source tracing.
- ChromaDB, if retained, needs a separately designed state and recovery policy.

### 6.3 Agent and execution policy

The proposed initial profile is default-deny for powerful Agent capabilities:

- Shell/Bash and arbitrary Python: disabled.
- Arbitrary filesystem reads/writes/deletes: disabled.
- SSH, Podman/Docker API and host administration: disabled.
- MCP and browser automation: disabled initially.
- Email, integrations, scheduler/background jobs, arbitrary URL fetch and downloads: disabled initially.
- Provider API access: disabled until a separate broker and credential policy is reviewed and approved.
- Application/API route registration and Agent dispatch must both enforce the disabled policy; prompt instructions or UI role labels are not security boundaries.

### 6.4 Network and lifecycle

- Do not use the default rootless bridge as an Agent isolation boundary; recorded probes showed LAN/router and public HTTPS access.
- --network=none and a dedicated internal network have demonstrated specific blocked paths, but the final topology and permitted service-to-service flows remain to be designed and tested.
- Current upstream native Agent subprocess specs default to inherited networking; network isolation is only applied when explicitly requested. The application and subprocesses share the same container network namespace, so a Podman network policy cannot isolate Agent egress while independently preserving application access to cloud providers and local model services.
- Any later admission of shell/Python execution requires a deliberate Agent egress design (for example, explicit per-execution network isolation where compatible, or a separately contained executor). Do not claim Agent-specific network isolation from the current Podman network tests.
- No public exposure by default. Prefer loopback and an approved SSH tunnel where suitable.
- Manual lifecycle is the default. No boot autostart, scheduled job or automatic restart without separate approval.
- Document startup order, shutdown behavior, health checks and recovery.

## 6.5 Gate 6 mount scope — current evidence and PF-06 source delta

The audit's provisional persistent-state candidate remains **one dedicated rootless Podman named volume at /app/data**, read/write. The disposable MOUNT-02 probe subsequently passed positive mount activation, write/readback and restart-persistence checks. RO-01 through RO-04 also passed their scoped inspections, including a negative write returning EROFS under the tested root identity with all inspected capability sets zero.

These results validate the disposable probe configuration only. They do not prove compatibility or ownership behavior for the actual Odysseus application image and its final application identity, nor do they complete the broader Gate 6 contract.

PF-06 source review adds an important runtime constraint: the stock upstream image's non-root startup check requires these writable directory roots:

- /app/data
- /app/logs
- /app/.ssh
- /app/.local
- /app/.cache
- /app/.npm
- /app/bin
- /app/.config
- /app/llama.cpp
- /app/services/cache/search

If /app/.cache/huggingface exists, it has a separate read-only-access allowance. Upstream Compose mounts /app/data, /app/logs, /app/.ssh, /app/.cache/huggingface and /app/.local. The remaining checked paths are image-owned writable directories in the ordinary writable-root deployment.

Therefore, the proposed single /app/data volume is **not** a complete mount contract for the stock upstream image. A read-only root filesystem would require an explicit decision for every other checked path: a separately approved persistent volume, a bounded tmpfs, or a reviewed upstream-derived image/startup change. The fact that a directory is created in the image does not make it writable when the root filesystem is read-only. No additional mount or tmpfs is approved by this source review.

The stock image's direct non-root startup path bypasses root ownership repair, but the service identity must already be able to write every required path. UID/GID mapping and volume ownership remain unproven for the actual application image.

No host-home, project-root, source-tree, runtime-socket or Podman-socket mount is approved. The Agent workspace is a canonical child of /app/data; it is not a separate OS sandbox. A read-only Inspector mount remains deferred because no concrete source path or Inspector service contract has been selected.

The upstream Compose definition also mounts /app/static/fonts/custom only through a separate feature overlay; custom-font writes remain disabled or require redesign while the image root is read-only.

ChromaDB retention is an accepted architectural decision: a separate internal-only service, its own /data named volume, no host-published port, and independent backup/recovery. The currently pinned 1.5.9 image is **BLOCKED — DO NOT PULL OR RUN** because of CVE-2026-85664. The reviewed 1.5.10.dev326 tag is a development prerelease, not an accepted stable replacement. Chroma is therefore not ready for deployment. The upstream Compose app also depends on a healthy SearXNG service; that dependency must be retained, replaced or explicitly excluded in the selected feature profile.

The audit's general tmpfs design policy remains provisional. Stage 1 uses bounded writable /tmp at 256 MiB, while /dev/shm and /var/tmp remain read-only because browser/ML shared-memory workloads are excluded. The /tmp value is not validated workload capacity.

The exact application mount list, access modes, application-image compatibility and workload/exhaustion contract remain open in Phase 1.4. Stage 1 resource creation is authorized only within the restricted profile and stop conditions in §§6.8–7.

### 6.5.1 Named-volume ownership and host-side access boundary

Stage 1 uses one Podman-managed named volume, `odysseus-data`, mounted at `/app/data`. The application process runs as the fixed non-root UID/GID `1000:1000` under the explicit MAP-F user-namespace mapping defined by the Stage 1 profile. That container identity is mapped into the rootless Podman's subordinate host-ID space; it is not the SteamOS host account identity. The named volume is separate from the durable project-definition directory described in §4.1.

**The volume's physical Mountpoint is not a normal host-user data directory.** `podman volume inspect` reports where Podman stores the volume, but that path is managed within rootless Podman storage. An ordinary SteamOS shell or Dolphin process does not automatically enter the Podman user namespace. Consequently, the host may display the owner as an unresolved `UNKNOWN` account or numeric UID/GID, and restrictive parent-directory permissions may prevent traversal. This is expected namespace/permission behavior, not by itself an installation failure.

| View | Ownership representation | Intended inspection route |
|---|---|---|
| SteamOS host shell / Dolphin | Mapped subordinate IDs may appear as numeric or unresolved owners; direct traversal can be denied | Do not browse or modify the Podman storage path directly |
| Podman user namespace | The same stored IDs are translated for that namespace and may resolve to a local account name | Use `podman unshare` for ownership and filesystem-metadata inspection |
| Odysseus container | The mounted directory is visible as `/app/data` to the configured non-root application identity | Use `podman exec` for application-side inspection |

Account names shown in different views are namespace-relative labels. For example, an owner displayed as `deck` inside a `podman unshare` command does not mean that the host's ordinary `deck` process owns or can traverse the on-disk volume path. Likewise, the container's `odysseus` account is not the host account.

**Read-only inspection commands**

Use the volume name and container name recorded by the installation; obtain the Mountpoint from Podman rather than hard-coding the storage path:

```bash
podman volume inspect <volume-name>
podman unshare stat -c '%A %u:%g %n' "<mountpoint-from-inspect>"
podman exec <container-name> sh -c 'id; ls -ldn /app/data'
```

`sudo -v` only validates/caches sudo credentials. It does not place the shell or a later `cd` command inside Podman's user namespace, so it is not a volume-access method. Do not weaken the boundary with recursive `chown`, broad `chmod`, a host bind mount, or a direct host-account mapping simply to make Dolphin browse the storage directory.

**Controlled file inspection in Dolphin**

For a selected, non-sensitive file that is safe to copy, export only that file to a normal host-owned inspection directory:

```bash
mkdir -p "$HOME/odysseus-box/inspection"
podman cp <container-name>:/app/data/<selected-file> \
  "$HOME/odysseus-box/inspection/"
dolphin "$HOME/odysseus-box/inspection"
```

Treat the exported copy as a separate data copy. Do not export administrator-password material, authentication files, encryption keys, vault contents, provider credentials or other secrets into an ordinary inspection directory. Do not edit the live volume through a copied file. For SQLite databases, do not copy only the main database file while the application is running: use a SQLite-consistent backup procedure or a controlled quiesced backup that accounts for the write-ahead log.

**Security and audit interpretation**

- The host-side access restriction is a consequence of rootless user-namespace ownership and filesystem permissions. It is not a separate storage service, an added mount, or a new isolation mechanism.
- The named volume is a persistence boundary, **not an Agent sandbox**. Application and Agent code running with access to `/app/data` can access the data available to that process. This limitation remains as recorded in Phase 1.4 DR-02.
- Phase 1.4 DR-01 prefers Podman-managed named volumes and a fixed non-root identity rather than runtime ownership repair of host bind mounts. UID-04's scoped FAIL applies to the specific tested `nomap` bind-mount ownership-repair sequence; it must not be generalized into a finding that Podman named volumes fail.
- This subsection explains the host/user-namespace/container views. It does not add mounts, alter MAP-F, change the Stage 1 feature profile, authorize direct host access, or close any Phase 1.4 acceptance gate. The audit remains authoritative for evidence and gate status.


## 6.6 Initial deployment feature profile and admission matrix — PROPOSED

**Purpose:** identify which capabilities may belong in the first restricted deployment and what enforcement must exist before each capability is admitted. This is a planning matrix, not a user-approved feature selection and not evidence that any feature has been safely deployed.

The product vision describes Odysseus's broad intended capabilities. The initial deployment profile must be narrower. A feature is not enabled merely because upstream exposes it, because the UI displays it, or because an Agent prompt says not to use it.

| Capability / entry point | Proposed initial disposition | Resource and authority considerations | Admission condition before enablement |
|---|---|---|---|
| Core conversation and Agent reasoning | **UNDECIDED** | Requires a selected model route, authentication boundary and known service topology. | Complete local-model/provider route decision and the corresponding network/security tests. |
| Local model route (including a separate LocalAI service) | **DEFER** | Must not use or alter the existing protected LocalAI service as an unapproved test target. | Define a narrowly permitted route and prove it without general host/LAN egress; separately approve any interaction with an existing service. |
| SQLite/JSON application persistence | **CANDIDATE — CONDITIONAL** | Sensitive state, auth/session data, uploads and Agent workspace converge beneath /app/data. | Validate the actual application image, fixed application identity, effective UID/GID map, data-root consistency, ownership, backup and restore. |
| ChromaDB semantic/vector RAG | **DEFER — BLOCKED IMAGE** | Retained as a separate internal-only service with independent /data volume and recovery. Current 1.5.9 image is prohibited; no host-published port. | Review and accept a fixed stable image/digest, then validate private networking, storage, backup and recovery. |
| General Agent filesystem access | **DISABLE** | Workspace and application path checks are not an OS sandbox; broad host/project access is prohibited. | A concrete narrow Inspector design, exact read-only path and independent enforcement tests would be required for any later access. |
| Shell/Bash, arbitrary Python and detached execution | **DISABLE** | High-authority host/container execution; detached jobs and artifacts can outlive requests. | Separate execution architecture and externally enforced isolation, lifecycle, quotas and operator authorization. Not part of the initial profile. |
| MCP and arbitrary tool/plugin execution | **DISABLE INITIALLY** | Tool names and prompts do not enforce authority; each server/tool expands network and data access. | Per-tool allowlist, identity, network, data and execution boundary reviewed and tested. |
| Browser automation and arbitrary URL fetch | **DISABLE INITIALLY** | Browser subprocesses can spool stdout/stderr to temporary files; post-exit read limits do not bound write-time growth. | Decide whether browser is needed; enforce bounded capture during execution, child-process lifecycle and destination policy. |
| Agent PDF/image/video processing | **DEFER PENDING ADMISSION DESIGN** | Multiple tools share /tmp; decoding/OCR/ffmpeg can expand RAM and temporary storage. | One common reservation mechanism across every enabled producer, bounded process lifecycle, measured resource envelope and exhaustion behavior. |
| Local speech-to-text | **DEFER** | Local faster-whisper writes temporary audio and uses model RAM/compute; direct API route is separate from Agent tools. | Include the STT route and model workers in the shared resource contract; decide local versus provider mode. |
| Memory PDF import | **DEFER** | Direct API upload and temporary PDF producer; upload bytes also occupy RAM. | Same document/media admission contract, safe worker cancellation and cleanup. |
| Writing-style document extraction | **DEFER** | Direct upload and asyncio.to_thread worker; cancelling the awaiting coroutine does not terminate the worker. | Keep input/reservation alive until actual worker completion, or use a supervised terminable process. |
| Scheduled email processing and PDF attachments | **DISABLE INITIALLY** | Background poller is an independent producer; attachment PDFs use temporary storage; email adds credentials and external side effects. | Credential broker, explicit user authorization, shared admission, scheduling/lifecycle and attachment cleanup policy. |
| Document conversion and PDF form export | **DEFER** | LibreOffice worker owns temporary directory; FileResponse cleanup runs after response delivery; persistent compose staging is a separate quota class. | Reserve through worker exit, response completion and background cleanup; define persistent staging retention and quota. |
| Email compose attachment staging | **DISABLE INITIALLY** | Persistent staging under application data, not ephemeral /tmp. | Define per-user/application quota, retention, cleanup, backup and deletion behavior. |
| GFPGAN/local image enhancement | **DISABLE** | Optional model weights cache under the system temp directory; model package presence is not proof feature is enabled. | Keep disabled or move to a separately bounded persistent cache and include image/model RAM and compute. |
| Integrations, provider APIs and cloud credentials | **UNDECIDED — NO DIRECT KEY ACCESS** | Provider keys must remain outside the application/Agent mounts; current broker implementation is not proven. | Implement and test a narrow provider broker as sole credential reader, with per-provider permissions and no raw key exposure. |
| Cookbook, SSH, custom tools/packages and user-local installs | **DISABLE** | Upstream convenience mounts /app/.ssh and /app/.local would widen authority and persist executable tooling. | Separate reviewed design; not admitted by the initial restricted profile. |
| Custom fonts | **DISABLE / REDESIGN** | Upstream path is outside DATA_DIR and conflicts with a read-only application root. | Disable writes or redesign under a separately reviewed data path. |
| Scheduled jobs and background managers generally | **DISABLE INITIALLY** | Background work can consume resources independently of interactive sessions and survive browser disconnects. | Enumerate each worker, prove single-owner scheduling or cross-process coordination, and define stop/restart/recovery semantics. |

### 6.6.1 Shared admission contract required for every enabled producer

The Phase 1.4 source inventory (§18.16–§18.17) shows that a single semaphore around Agent media tools would be incomplete. If any document, media, STT, email, memory, browser or export path is enabled, all applicable entry points must participate in one enforceable workload contract.

The contract must distinguish at least:

1. **Ephemeral temporary storage:** reserve capacity before work begins; hold it until the actual worker/process exits and cleanup completes.
2. **In-memory upload and transformation:** account for request-body bytes, decoded/intermediate representations, model memory and inference/CPU demand separately from disk reservations.
3. **Persistent caches and staging:** use dedicated paths with independent quotas, retention, backup and cleanup; do not treat them as ephemeral /tmp work.
4. **Detached operational artifacts:** if ever enabled, define their own storage and lifecycle contract; they are not covered merely by a media semaphore.
5. **Browser subprocess output:** enforce a write-time output cap or bounded streaming capture, not only a post-execution read limit.

A process-local semaphore is acceptable only if the final topology proves one application process and one owner for every relevant background poller. Otherwise, admission must coordinate across processes. For asyncio.to_thread, cancellation of the awaiting coroutine is not worker termination: source files and reservations must remain valid until the worker actually completes. PDF responses retain their reservation through response transmission and background cleanup.

On capacity exhaustion, the design must reject before expensive work starts, return a controlled capacity error, avoid automatic retries, and admit new work only after the actual resource owner releases its reservation. **No numeric concurrency, queue, RAM or temporary-storage limits are selected here.** Derive them only after the exact runtime/image, feature set, worker topology and representative workload evidence are available.

### 6.6.2 Profile decision status

- The broad dispositions above remain assistant-proposed planning defaults; Stage 1 is the restricted implementation target explicitly defined in §6.8.
- No capability outside the Stage 1 profile is silently enabled.
- User approval is required before admitting later provider, local-model, MCP, shell/Python, browser, document/media, email or unattended integration capabilities.
- Any selected feature that cannot satisfy its admission, isolation, lifecycle or recovery conditions remains disabled/deferred.
- This matrix does not close Gate 6 or Gate 7. Stage 1 resource creation is authorized within the specific scope and stop conditions in §7.

## 6.7 Current Phase 1.4 handoff — 2026-12-16

The canonical audit is **v3.60**. It is ACTIVE — STAGED IMPLEMENTATION AUTHORIZED.

The latest audit blockers and constraints carried into this guide are:

- ChromaDB retention is accepted, but the pinned 1.5.9 image is **BLOCKED — DO NOT PULL OR RUN**; no accepted fixed stable candidate is recorded.
- The cross-path producer inventory is complete only to the stated targeted source-review scope. The enabled-feature admission matrix and enforceable reservation/lifecycle interface are the next design dependencies.
- The 256 MiB /tmp ceiling remains provisional, not validated workload capacity.
- The actual Odysseus application image and application-identity mount compatibility have not been proven.
- No numeric concurrency, queue, RAM or temporary-storage limits have been selected.
- Installation is **AUTHORIZED — STAGED IMPLEMENTATION** by the user's explicit decision dated 2026-12-16. Gate status remains independent of authorization.

- Current Stage 1 source candidate: upstream commit 0c0309a147b96bdae32bd158464147be22be5c75; immutable multi-arch image digest sha256:4837cfad77b313133951a184f7cec2cf19ed4221a9ccd391f2b7f32adc66e1b6. CI/native tests/CodeQL/publish succeeded; build reproducibility and exact Deck runtime acceptance remain incomplete.
- The stock image does not install Bubblewrap. Native Agent shell/Python execution remains fail-closed; Stage 1 does not attempt to enable it.
**Phase transition:** this guide is now the active implementation record. Stage 1 is limited to core UI/auth bootstrap and runtime acceptance; later AI/provider/service capabilities remain deferred until their boundaries are proven. This does not close or pass Phase 1.4; the audit remains authoritative for open gates.

### 6.8 Stage 1 restricted core-app bootstrap — implementation target

**Purpose:** install and verify the core Odysseus web application without admitting unproven Agent authority, provider egress or optional services. This is the first deployment stage, not the final product feature profile.

| Dimension | Stage 1 disposition |
|---|---|
| Application image | Exact immutable multi-arch digest in §3.3; no mutable tag |
| Container identity | Rootless Podman; explicit five-segment MAP-F UID/GID mapping; process UID/GID 1000:1000 |
| Root filesystem | Read-only; all capabilities dropped; no-new-privileges |
| Persistent state | One named volume at /app/data, container-visible UID/GID 1000:1000 |
| Additional writable paths | Bounded tmpfs at /app/logs, /app/.ssh, /app/.local, /app/.cache, /app/.npm, /app/bin, /app/.config, /app/llama.cpp and /app/services/cache/search |
| Temporary storage | /tmp 256 MiB rw,nosuid,nodev,noexec; /dev/shm remains read-only; /var/tmp remains non-writable. Stage 1 excludes browser/ML shared-memory workloads. The /tmp ceiling is provisional until measured. |
| Network | Dedicated internal no-egress Podman network; only 127.0.0.1:7011 on the host maps to container port 7000 |
| Resource ceilings | Candidate 2 GiB memory, 2 CPUs and 128 PIDs; container swap capped at 1 MiB. Enforcement must be inspected and tested. |
| Authentication | AUTH_ENABLED=true; LOCALHOST_BYPASS=false; generated one-time admin password stored only in the data volume |
| Background work | Built-in MCP disabled; in-process tasks and email pollers disabled; model warmups and tool-index prewarm disabled |
| Excluded services | ChromaDB, SearXNG, ntfy and all other optional service containers |
| Excluded integrations | No provider API keys, LocalAI route, external egress, custom MCP servers, host Docker socket, host mounts or device access |
| Agent execution | Native shell/Python unavailable because Bubblewrap is absent; enforcing mode must remain unchanged |
| Lifecycle | Manual start/stop; no restart policy, systemd unit or boot autostart |

The application UI and authentication can be validated in this stage. Cloud/local model access, search, RAG/vector memory, MCP and autonomous code execution are intentionally unavailable. Their absence is a scoped Stage 1 limitation, not an installation failure.

Do not mark Gate 6 or Gate 7 PASS from the disposable MOUNT-02 probe. The exact upstream image must prove startup under the explicit mapping, volume ownership, tmpfs mounts, read-only root and cgroup limits. Do not remove the data volume after a failed startup; preserve it for diagnosis. Rollback may remove only the exact Stage 1 container/network and must preserve the data volume unless the user separately directs otherwise.

### 6.9 Stage 1 installer — reviewed deployment script

The controlled Stage 1 installer is [scripts/stage1-install.sh](scripts/stage1-install.sh).

It performs a strict host/runtime preflight before deployment. If the SteamOS version, kernel, Podman version, rootless parent UID/GID map, free storage, project-root state, resource state or host port differ from the reviewed baseline, it stops without trying to repair or bypass the difference. It can resume only the exact partial state created by the first Stage 1 attempt: a mode-0700 deck-owned project root with the expected mode-0600 env file and directory structure, the `odysseus-data` volume owned by 1000:1000, and the `odysseus-internal` network confirmed internal. It refuses an existing container or unexpected resource state.

If preflight passes, it:
- pulls the exact multi-architecture image digest in §3.3 and verifies the embedded source commit;
- creates /home/deck/odysseus-box and a non-secret mode-0600 environment file;
- creates or validates/reuses only the odysseus-data named volume and odysseus-internal network;
- creates the container using explicit MAP-F UID/GID mappings, process UID/GID 1000:1000, read-only root, all capabilities dropped, no-new-privileges, no host binds, noexec/nosuid/nodev on persistent data, bounded tmpfs overlays (Podman `--mount type=tmpfs` with `U=true` ownership), internal no-egress networking and loopback-only publication;
- starts the app and verifies health, identity, capabilities, mount flags, cgroup memory/CPU/PID limits and the 1 MiB swap cap, egress denial, loopback listener and data persistence across a manual restart.

The script writes a timestamped report to Desktop, verifies that the generated one-time administrator password file has mode 0600 and owner 1000:1000, and does not print the password value. It prints a local command for retrieving the one-time password from the protected volume; retrieve it before first login and store it in the user's password manager. Never paste the password into this chat or a report.

The initial script blob `b540bc93edbebebfc0c575a1958b6c871fab05d5` failed on the Deck at container creation because Podman rejected `uid=1000` in the `--tmpfs` options. The immutable image was pulled and verified; the project root, env file, named volume and internal network were created and must be preserved. The revised script blob is `4a18515eb8001370cd278b8548e992c4c7efad68`; it switches the application tmpfs mounts to `--mount type=tmpfs` with `U=true` and supports guarded reuse of the exact partial resources. This revision has not yet passed `bash -n` or been executed. Run `bash -n` on the downloaded copy before execution. ShellCheck remains unavailable/not run.

Download, inspect and syntax-check before execution; do not pipe a remote script directly into Bash:

    curl -fsSLo /tmp/odysseus-stage1-install.sh https://raw.githubusercontent.com/laconic-lab/projects/main/odysseus/docs/second.installation/3.installation/scripts/stage1-install.sh
    bash -n /tmp/odysseus-stage1-install.sh
    less /tmp/odysseus-stage1-install.sh
    bash /tmp/odysseus-stage1-install.sh

A failure after resource creation stops only the exact Stage 1 container and preserves the volume, network, project root and report for diagnosis. After the 2026-12-16 mount-option failure, the revised script is specifically designed to validate and reuse those exact partial resources. Do not remove them or use broad cleanup. The script does not install host packages, use sudo/Distrobox, configure provider credentials, enable external egress, create ChromaDB/SearXNG, add host mounts/sockets/devices, or configure autostart.


## 7. Stage-specific installation prerequisites and stop conditions

Installation is authorized. The former requirement that every Phase 1.4 gate pass before any installation is superseded by the user's explicit 2026-12-16 decision. This does not mean every feature is authorized or every gate is accepted.

Each stage may proceed only when its own prerequisites are satisfied. Stage 1 is limited to the core UI/auth bootstrap and exact-image compatibility tests. It deliberately excludes blocked or unproven optional dependencies and high-authority Agent features.

Before the Stage 1 container is started, verify:

- The exact immutable image digest and embedded source commit.
- Current SteamOS/Podman identity, rootless mode, architecture and cgroup support.
- The explicit MAP-F UID/GID mappings and container-visible volume ownership.
- No conflicting Odysseus resource names or unaccounted project-root state.
- One persistent /app/data volume and the bounded tmpfs plan for every additional upstream-required writable path.
- Read-only root, all capabilities dropped, no-new-privileges and no host bind/socket/device mounts.
- Internal no-egress network and loopback-only host publication.
- Manual lifecycle and exact rollback that preserves the data volume.

A failed, partial, blocked or untested gate continues to block the affected feature or stage. Do not mark a gate PASS because installation is authorized. Do not enable provider credentials, external egress, ChromaDB 1.5.9, SearXNG, custom MCP, host Docker, LocalAI, shell/Python or unattended integrations as part of Stage 1.

Stop without improvising if the host/runtime has materially drifted, any resource name is occupied unexpectedly, the image digest/source metadata does not match, explicit mapping or volume ownership fails, an upstream writable path is missing, the internal network permits egress, a host bind/socket/device appears, or the container cannot meet its read-only/non-root contract. Preserve the exact failure state and report; do not prune or broadly clean Podman resources.

## 8. Pre-flight and authorized staged installation

The pre-flight phase is read-only and evidence-gathering only. It remains distinct from the authorized deployment script. Passing pre-flight does not accept a technical gate; installation authorization is already active.

### 8.1 Pre-flight boundary

Permitted within this phase:

- Read existing host/runtime metadata and current project documentation.
- Inspect existing Odysseus-named containers, images, volumes and networks without changing them.
- Inspect free space and filesystem metadata without creating directories or test files.
- Reconcile the candidate source revision and deployment dependencies from public repository metadata.
- Record findings, unknowns, conflicts and blockers in this guide and the canonical audit where they are audit evidence.

Not permitted:

- Pulling or building images; cloning or downloading source onto the Deck.
- Creating, starting, stopping, restarting, renaming or deleting containers, volumes or networks.
- Creating project directories, files, configuration, backups, logs or temporary test artifacts.
- Installing/updating packages, changing Podman configuration, UID/GID maps, mounts, cgroups, firewall or network settings.
- Starting services, publishing ports, changing lifecycle/autostart or touching protected projects.
- Reading or displaying secrets, tokens, private keys, app keys, environment secrets or credential contents.

A command is not pre-flight merely because it is described as a check. It must be demonstrably read-only and scoped to the question being answered. If a command may create state, trigger a pull/build, alter a resource, or expose secret material, omit it and stop for review.

### 8.2 Pre-flight work packages and status

| ID | Work package | Evidence required | Current status |
|---|---|---|---|
| PF-00 | Documentation and authority reconciliation | Current guide, Phase 1.4 audit, parent README and shared baseline agree on scope and authorization | **PASS — documentation read and reconciled 2026-12-12** |
| PF-01 | SteamOS host identity | Current SteamOS release/build, kernel, architecture and host identity; compare with recorded baseline | **EVIDENCE CAPTURED — baseline drift identified; reconciliation required** |
| PF-02 | Rootless Podman/runtime | Podman version, rootless state, OCI runtime, network backend and relevant storage driver; no configuration changes | **EVIDENCE CAPTURED — metadata captured; deployment compatibility not yet accepted** |
| PF-03 | Storage capacity | Free bytes/inodes for the intended project filesystem and relevant Podman storage filesystem; mount/filesystem identity | **EVIDENCE CAPTURED — 393 GiB free; 14,654,308 inodes free; shared ext4 filesystem** |
| PF-04 | Existing Odysseus resources | Exact-name inventory of Odysseus containers, images, volumes and networks; no mutation or cleanup | **EVIDENCE CAPTURED — audit probe, linked Python image and named volume identified; no Odysseus-tagged images/networks or separate application container evidenced** |
| PF-05 | Project-root state | Whether /home/deck/odysseus-box exists; if present, inspect only its metadata and contents needed to identify pre-existing state; do not create or alter it | **EVIDENCE CAPTURED — proposed path absent; no directory created** |
| PF-06 | Source and build inputs | Revalidate approved repository, exact commit, Dockerfile/build context, base-image digests, dependency locks and architecture compatibility | **EVIDENCE CAPTURED — active dev HEAD 0c0309a147b96bdae32bd158464147be22be5c75; immutable multi-arch image digest sha256:4837cfad...; CI/native tests/CodeQL/publish successful; full build reproducibility and exact Deck runtime acceptance incomplete** |
| PF-07 | Service/image dependencies | Resolve the ChromaDB image blocker and verify every required image against current security/advisory evidence before any pull | **BLOCKED for ChromaDB 1.5.9; Stage 1 excludes ChromaDB and SearXNG, so neither is required for the bootstrap** |
| PF-08 | Initial feature profile | User-reviewed enable/defer/disable decisions; shared admission and worker-lifecycle requirements for every enabled producer | **STAGE 1 LIMITED PROFILE DEFINED — core UI/auth bootstrap only; no model egress, providers, MCP, ChromaDB, SearXNG, shell/Python or unattended integrations. Later feature admission remains undecided** |
| PF-09 | Audit and authorization | User explicitly authorized staged installation on 2026-12-16; technical gates remain open and constrain enabled features | **AUTHORIZATION GRANTED — staged implementation; not a gate PASS** |

PF-00 is a documentation reconciliation only. It is not host evidence and does not count as a runtime test. No PF-01 through PF-09 host-side activity has been represented as executed by this document.

### 8.2.1 Initial host/runtime evidence — 2026-12-12

The user supplied a read-only terminal capture from the Steam Deck host:

- SteamOS 3.9.8, build `20261208.2`, stable branch.
- Kernel `7.2.15-valve1-nofrl-1-neptune-72-g904927b2f2ed`, x86_64.
- Podman 6.0.2; rootless mode true; service local; remote socket at the user's runtime socket.
- OCI runtime crun 1.28; cgroup v2 managed by systemd.
- Network backend Netavark 2.0.0; rootless network command pasta.
- Storage driver overlay; graph root `/home/deck/.local/share/containers/storage`; backing filesystem reported as extfs.
- Podman reports six containers (one running, five stopped) and seven images. Graph-root allocated/used counters are not a substitute for current free-byte and free-inode measurements.
- Podman security metadata reports seccomp enabled, AppArmor disabled and SELinux disabled. This is recorded as environment metadata only, not a deployment security acceptance result.

The supplied checkbox inventory reports the protected Pi-hole container running, with Pi-hole Distrobox exited; LocalAI, Shyrka and Stable-box containers exited; an existing stopped `odysseus-mount02-probe-20261109`; and a stopped `windows-pro-box`. The output labels the Odysseus deployment state "unknown". No resource was changed.

**Baseline drift:** prior recorded host notes identify SteamOS 3.9.5 and kernel `7.2.7-valve2-2-neptune-72-g31504582a073`; current evidence is SteamOS 3.9.8 and kernel `7.2.15-valve1-nofrl-1-neptune-72-g904927b2f2ed`. Treat the supplied current output as the current observation, but reconcile this environment change against the canonical audit and rerun any host-sensitive acceptance tests before relying on earlier results.

This capture supports PF-01/PF-02 evidence collection, not deployment approval. The checkbox output is partial PF-04 evidence only: image, volume and network inventories remain outstanding. PF-03 and PF-05 remain untested. The `odysseus-mount02-probe-20261109` container is a known historical test artifact; do not remove or start it during pre-flight.

### 8.2.2 Storage, existing resources and project-root evidence — 2026-12-12

The user supplied a read-only terminal capture for PF-03 through PF-05:

**PF-03 — storage capacity:** `/home` and the Podman graph root both resolve to `/dev/nvme0n1p8`, ext4, mounted at `/home` with `rw,relatime`. The filesystem reports 939 GiB total, 546 GiB used and 393 GiB available (59% used). It reports 15,454,208 inodes total, 799,900 used and 14,654,308 free (6% used). Both inspected paths share this same filesystem; the duplicate `df` rows are expected. This establishes current capacity metadata only, not a workload-derived deployment capacity or acceptance limit.

**PF-04 — existing resources:** the exact-name inventory found the stopped historical container `odysseus-mount02-probe-20261109` (Exited 137, reported as four weeks old), referencing local image ID `b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`. Read-only inspection confirmed that this is the cached `docker.io/library/python:3-alpine` image (`linux/amd64`), with repo digests `docker.io/library/python@sha256:c480059ce7dd8fc98f30e2a56cc3b54e559c3b3b66cc498a92f641237a47f288` and `docker.io/library/python@sha256:d44b1254cb92329418d164b22b20d86bbd3869d48e80e09e476531a409a728bb`. The probe has one read/write named-volume mount, `odysseus-mount02-data-20261109` at `/app/data`; volume metadata reports local driver and local scope. No matching Odysseus image repository/tag names or network names were returned. This is the retained audit-created MOUNT-02 probe, not an Odysseus application container. The supplied inventory and retrieved audit record do not evidence a separate production Odysseus application container. Preserve the probe, image and volume; do not start, remove, prune or alter them.

**PF-05 — project root:** the proposed `/home/deck/odysseus-box` path does not exist. No directory was created. This is an observed absence at the proposed path, not permission to create it; confirm the intended durable path before any later installation planning relies on it.

These results complete PF-03 evidence capture, establish the PF-05 path observation, and complete the scoped PF-04 resource-relationship identification. PF-04 does not imply that an Odysseus application image or production container exists. At the time of those observations, no installation authorization had been granted. The user's 2026-12-16 authorization now permits only the restricted Stage 1 actions in §§6.8–7; the historical inventory itself did not authorize them.
### 8.3 Read-only host inspection plan

When the user chooses to run the pre-flight inspection on the Steam Deck, use a small, reviewed command set. The command set must be checked against the current shared baseline and the live shell environment immediately before execution. It must:

- Report host release, kernel and architecture.
- Report Podman and OCI runtime identity without changing configuration.
- Report free bytes, free inodes and filesystem/mount identity for the intended project and container-storage locations.
- List only Odysseus-matching resource names and non-secret metadata. Do not inventory, inspect or interact with unrelated protected projects.
- Check whether the proposed project root already exists; never create it during pre-flight.
- Avoid full environment dumps, container inspection fields that may expose secrets, credential files, shell history and private key material.
- Avoid `sudo`, `podman pull`, `podman build`, `podman create`, `podman run`, `podman start`, `podman stop`, `podman rm`, `podman volume create`, `podman network create`, package managers and filesystem writes.

Capture the exact command and output in a dated report only after the report destination and write operation have been separately reviewed. Until then, present the output in the conversation with secrets and unrelated project details redacted. Do not infer a PASS from an exit code alone; assess each field against a stated acceptance criterion.

### 8.4 Pre-flight acceptance and stop conditions

Pre-flight may be marked **COMPLETE** only when PF-01 through PF-06 have current, attributable evidence, PF-07 has a reviewed non-blocked dependency decision (or the selected profile formally excludes that dependency), and PF-08 has explicit user-approved dispositions. Completion means the environment and plan are sufficiently characterized for the next planning/review step; it does **not** mean installation is authorized.

Stop and report without attempting repair if:

- The host/runtime differs materially from the audited environment.
- Existing Odysseus resources are found whose ownership or purpose is uncertain.
- A proposed project path already contains data or configuration not accounted for.
- Free storage or inode capacity cannot be established.
- The selected source, base image or dependency is mutable, unavailable, vulnerable or incompatible.
- A command would require a write, pull, build, install, service change or broader inspection.
- Any result conflicts with the canonical Phase 1.4 audit.

### 8.5 Authorized staged installation workflow

The user's installation authorization is active. The following sequence is the implementation framework; each stage must still satisfy its own technical prerequisites and must not enable capabilities whose security boundary is unresolved:

1. Backup and preservation of any pre-existing state.
2. Pull the published immutable multi-architecture image digest and verify its embedded source commit; do not clone the repository or install build tooling on SteamOS.
3. Do not build on the Steam Deck for Stage 1. A derived image or reproducible local build is a later decision if a required security feature needs it.
4. Reviewed deployment definition under /home/deck/odysseus-box/config/.
5. Creation of only the approved persistent storage paths/volumes.
6. Restricted runtime creation with approved identity, mounts, capabilities, namespaces, read-only root and network.
7. Operator-controlled, loopback-only first-admin bootstrap.
8. Acceptance tests for identity, mounts, network, API policy, Agent tool policy, persistence, lifecycle and logs.
9. Backup/restore test to a separate location.
10. Handover of exact versions/digests, commands, paths, endpoints, lifecycle and recovery procedures.

**Execution rule:** use only the Stage 1 digest, exact explicit UID/GID mappings, one approved persistent volume, bounded tmpfs overlays, an internal no-egress network and loopback-only publication. Commands must abort on unexpected existing resources or host/runtime drift. No host-side installation has yet been executed.

## 9. SteamOS update and binary repair procedure — future requirement

Before any production deployment, write and test a project-specific repair runbook that answers:

- Which binaries are host-side versus image-contained?
- What exact files and versions must be preserved?
- Which source commit and dependency locks reproduce them?
- Where are the build cache and staging directory?
- How is a known-good binary verified before replacement?
- How is the prior working version restored?
- Which Podman/runtime changes require revalidation after SteamOS updates?
- How is the application state protected independently of the binary repair?
- How are SSH, Pi-hole and other protected projects excluded from repair actions?

Expected pattern: inspect → preserve → rebuild in staging → verify → approve replacement → replace narrowly → verify → retain rollback. Do not assume this pattern has been tested for Odysseus yet.

## 10. Backup and recovery requirements

Separate these asset classes:

| Asset | Treatment |
|---|---|
| Source and build manifest | Preserve exact commit, submodules, patches and dependency locks |
| Host-side binaries/tools | Preserve known-good artifacts where appropriate; retain rebuild path |
| Container image | Record immutable digest and build provenance; recreate from pinned inputs |
| Deployment configuration | Keep under project root; exclude secrets |
| Application data | Back up consistently; restore separately from runtime |
| Credentials | Keep outside Git and application/Agent mounts; define independent secure recovery |
| Logs | Retain only required operational logs; redact secrets |
| Backups | Keep outside live data directories; verify integrity and test restoration |

A container is not a backup. A build recipe is not a backup of user data. A successful archive command is not proof of a usable restore.

## 11. Installation record — active staged implementation

When installation is eventually authorized and performed, record:

| Field | Record |
|---|---|
| Approval date and scope | PENDING |
| SteamOS version/kernel | PENDING |
| Podman / Netavark / OCI runtime | PENDING |
| Source repository and exact commit | PENDING |
| Build inputs and image digest | PENDING |
| Container name and ID | PENDING |
| UID/GID mapping | PENDING |
| Host path and container mount allowlist | PENDING |
| Network and published ports | PENDING |
| Capabilities / security options | PENDING |
| Persistent data location | PENDING |
| Backup verification | PENDING |
| Acceptance-test results | PENDING |
| Rollback location and procedure | PENDING |

Do not fill these fields from assumptions or historical observations. Use the actual approved installation evidence.

## 12. Change history

| Date | Change |
|---|---|
| 2026-12-16 | Added a concise host-versus-container filesystem table under §3.1, distinguishing the durable host project root, container `/app` filesystem, persistent `/app/data` named volume and Stage 1 tmpfs runtime paths. Documentation-only clarification consistent with DR-01/DR-02; no architecture, mount, ownership or feature decision changed. |
| 2026-12-16 | Clarified the Stage 1 named-volume ownership and host-access boundary: distinguished SteamOS host, Podman user-namespace and container views; documented safe read-only inspection and selected-file export; reiterated that the volume is not an Agent sandbox. Documentation-only clarification aligned with Phase 1.4 DR-01/DR-02; no architecture, mount, mapping, feature profile or gate status changed. |
| 2026-12-16 | Added the Stage 1 installer script with strict host preflight, immutable digest/source verification, explicit MAP-F identity, restricted rootless runtime, read-only data and bounded writable overlays, internal no-egress network, loopback-only publication, cgroup/mount/health/persistence checks and safe failure preservation. Script is committed but has not been run on the Deck. |
| 2026-12-16 | Refreshed PF-06 to upstream commit 0c0309a and immutable multi-arch image digest; defined Stage 1 restricted core-app bootstrap with explicit UID/GID map, bounded tmpfs, internal no-egress network and loopback-only access. Installation is authorized; runtime acceptance remains pending. |
| 2026-11-09 | Created as a separate future installation planning document. Captures durable /home/deck/odysseus-box/ layout, SteamOS update resilience, Distrobox dedicated-HOME reminder, security requirements inherited from Phase 1.4, approval gates and future recovery requirements. No installation commands authorized at the time of document creation. |
| 2026-12-12 | Reconciled the guide with Phase 1.4 audit v3.49. Corrected stale MOUNT-02 statements, recorded the current Gate 6/7 blockers and Chroma image prohibition, and added a proposed feature/admission matrix plus cross-path resource-lifecycle contract. The matrix is explicitly unapproved; no numeric limits, deployment actions or installation authorization were introduced.
| 2026-12-12 | Recorded PF-06 upstream source/build review: active `dev` head is 236 commits ahead of the historical pin; reproducibility, writable-path, Bubblewrap and Agent network-boundary gaps remain unresolved. Updated the architecture and Gate 6 mount discussion. No image was pulled/built and installation remained unauthorized at that time; superseded by the user's 2026-12-16 authorization. |
