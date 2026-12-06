# Odysseus — Project Owner's Governance & Deployment Readiness

> **Project-owner governance document · Second rebuild**
>
> **Document ID:** ODYSSEUS-PROJECT-OWNER-GOVERNANCE  
> **Version:** 1.0  
> **Record date:** 2026-12-06  
> **Status:** ACTIVE — GOVERNANCE / DEPLOYMENT READINESS; INSTALLATION NOT AUTHORIZED  
> **Canonical path:** `odysseus/docs/second.installation/ODYSSEUS-PROJECT-OWNER-GOVERNANCE-AND-DEPLOYMENT-READINESS.md`

---

## 0. Purpose, authority and relationship to technical records

This document translates the Odysseus project objectives, technical evidence, risks and constraints into project-owner requirements, decisions and deployment-readiness criteria.

It is the **project-owner governance record**. It does not replace the technical audit, reproduce its full evidence ledger, or authorize implementation.

### 0.1 Documentation hierarchy

| Document | Role | Authority |
|---|---|---|
| Project Owner's Governance & Deployment Readiness (this document) | Project intent, ownership, risk disposition, requirements, decisions and authorization criteria | Governs project-level acceptance and approval |
| [Phase 1.4 Deployment Feasibility & Security Audit](./2.audit/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT.md) | Technical source review, configuration/runtime evidence, test ledger, technical blockers and gate status | Authoritative technical evidence for Audit 2 |
| [Second Rebuild README](./README.md) | Directory map, workflow and continuity entry point | Navigation and cross-document coordination |
| [Future Installation & Deployment Guide](./3.installation/ODYSSEUS-INSTALLATION-GUIDE.md) | Future deployment procedure and operational instructions | Not executable or authorized until approved |
| [Deck Engineering & Security Baseline](../../../deck/docs/ENGINEERING-AND-SECURITY-BASELINE.md) | Shared cross-project engineering and security principles | Governing baseline |

If a governance statement and a technical finding appear inconsistent, do not silently reconcile them. Record the discrepancy, inspect the evidence and update the appropriate authority. Technical evidence must not be rewritten to fit a desired project decision.

### 0.2 Project-owner authority

The user is the project owner and final decision-maker. The assistant may research, inspect, analyze, propose requirements and prepare documentation. It must not infer authorization for a host change, resource creation/removal, installation, image pull, build, service/network/mount change or security-policy exception from a general request to continue analysis.

Approval must be explicit and scoped to the exact action or plan. A readiness recommendation is not authorization.

### 0.3 Status vocabulary

- **CONFIRMED:** supported by direct evidence for the stated scope.
- **ACCEPTED:** a project-owner design or retention decision has been made.
- **PROPOSED:** a candidate design or requirement not yet approved/implemented.
- **BLOCKED:** a known blocker prevents progression.
- **OPEN:** work or evidence remains outstanding.
- **NOT TESTED:** no execution evidence exists.
- **NOT AUTHORIZED:** the action is outside the current approval boundary.
- **SUPERSEDED:** replaced by a later decision while retained for history.

A source-code observation is not runtime proof. A successful test of one path, identity, image or configuration does not prove a broader property.

---

## 1. Project vision and governing principles

### 1.1 Mission

Build a useful local-agent environment on SteamOS while preserving the integrity, security and independent operation of the Steam Deck and its existing infrastructure.

The objective is not merely to make Odysseus run. It is to establish that its effective authority remains limited to explicitly approved capabilities, even when the Agent is manipulated, processes hostile content, invokes a faulty tool or behaves unexpectedly.

> **Odysseus may reason broadly, but it must act narrowly.**

### 1.2 Governing principles

1. **Owner authority:** the project owner retains control over scope, access, changes and acceptance.
2. **Host integrity first:** avoid modifying SteamOS system files and services where possible; prefer a project-contained deployment under `/home/deck/odysseus-box/`.
3. **Least authority:** grant only the files, data, network destinations, credentials and execution capabilities required for an explicitly approved role.
4. **Enforced boundaries:** do not rely on prompts, Agent instructions, application conventions or operator trust as security boundaries.
5. **Default deny:** prohibited access must fail at the operating-system, container, network or independently enforced broker boundary.
6. **Separation:** isolate application state, vector database state, credentials, temporary work, caches and operational logs according to their distinct trust and lifecycle needs.
7. **Manual lifecycle:** no automatic host autostart or unattended lifecycle changes unless separately designed and approved.
8. **Evidence before claims:** distinguish source inspection, configuration inspection and runtime demonstration.
9. **Recoverability:** persistent state must have a documented, independently recoverable backup path before production use.
10. **Minimal collateral impact:** protect existing host services, projects, data and user workflows; no broad cleanup or resource removal.

### 1.3 Explicit exclusions

Unless separately approved through a documented design and authorization:
- no broad host-home, source-tree or personal-data mount;
- no unrestricted Podman/Docker/container-management socket;
- no general LAN or Internet access for the Agent;
- no autonomous host shell, Python, Cookbook, MCP or equivalent execution authority;
- no host system-file modification as a convenience workaround;
- no automatic startup or background lifecycle;
- no cleanup of unrelated or protected containers, volumes, images, networks or services.

---

## 2. Ownership, responsibilities and approval boundaries

| Area | Project owner | Technical analysis / project support |
|---|---|---|
| Project scope and priorities | Decides | Explains trade-offs and records decisions |
| Security objectives and acceptable residual risk | Decides | Identifies threats, evidence gaps and consequences |
| Architecture selection | Approves | Compares options and documents constraints |
| Host/resource changes | Explicitly authorizes exact scope | Prepares bounded plan and preflight |
| Installation and deployment | Separately authorizes final reviewed plan | Prepares and verifies procedure |
| Test execution | Approves tests that create/change resources or carry material risk | Designs tests, states environment, risk, cleanup and evidence |
| Documentation | Owns project direction and acceptance | Maintains traceable technical/governance records |
| Gate closure | Accepts project-level disposition | Demonstrates evidence and reports unresolved blockers |

**Approval rule:** “Proceed” in an audit or documentation discussion means continue the agreed analysis/documentation work. It does not authorize unrelated host commands, runtime tests, image pulls, builds, installations or resource changes.

Before any non-read-only action, the proposal must state its exact target, purpose, environment, prerequisites, expected side effects, rollback/cleanup, evidence to collect and required approval.

---

## 3. Architecture and trust-boundary direction

The architecture remains subject to Phase 1.4 validation. The following are design directions and dispositions, not a declaration that deployment is ready.

| Component / boundary | Project direction | Current disposition |
|---|---|---|
| SteamOS host | Keep the host an infrastructure platform, not the Agent's workspace | Accepted principle |
| Odysseus application | Project-contained deployment rooted under `/home/deck/odysseus-box/`; fixed non-root runtime identity; read-only application root where compatible | Proposed; runtime compatibility not proven |
| Application persistent state | One dedicated RW named volume at `/app/data`, with one consistent data/database root | Design direction accepted; application compatibility and final ownership strategy remain open |
| Agent workspace and tools | Workspace is not a security sandbox; remove or hard-disable autonomous shell/Python/Cookbook/custom MCP and background execution unless separately brokered and approved | Required design constraint; implementation not built |
| Network | Private internal service communication only; no general Agent LAN/Internet access; narrowly reviewed ingress if required | Runtime probes support tested internal-network behavior; final policy remains open |
| ChromaDB | Retain as separate internal-only service, own `/data` named volume, no host-published port, independent backup/recovery | Retention architecture accepted; image candidate blocked |
| Credentials | Keep outside Agent-readable general data and source/workspace mounts; use a separately controlled broker or narrowly scoped interface | Proposed; not implemented |
| Temporary work | Explicit bounded temporary storage and worker-aware admission/cancellation | Required; design contract incomplete |
| Operational logs and detached jobs | Separate bounded storage and lifecycle policy; logs must not grow without control | Open |
| Backups and recovery | Independent backup/restore procedure for each persistent service and its data | Required; not validated |

The application volume is a persistence boundary, **not** an Agent authority boundary. If Agent tools can read or write the mounted data root, the volume alone does not protect secrets or sensitive state within it.

---

## 4. Risk register and owner-level consequences

The technical audit is the evidence source. This register states why each issue matters to the project and what must be resolved.

| Risk | Project consequence | Required disposition before deployment |
|---|---|---|
| Excessive Agent execution authority | Prompt injection, faulty tools or compromise could become host-impacting execution | Remove/hard-disable execution surfaces or place them behind independently enforced operator authorization |
| Broad filesystem access | Agent could expose or alter personal data, project files or credentials | Exact mount allowlist, access modes and negative tests; no broad host-home/source mount |
| Network egress or lateral access | Agent could reach host, LAN services or public destinations | Final ingress/egress policy and negative tests for IPv4/IPv6, DNS and peer paths |
| Mutable/unreviewed software inputs | Deployment could change without a deliberate review; vulnerable dependencies may be introduced | Immutable image digests, reviewed source pin, reproducible build inputs and release acceptance |
| Chroma image vulnerability | Memory exhaustion/DoS could undermine service availability | Find and review a non-blocked stable immutable image; do not pull/run blocked candidate |
| Temporary-storage exhaustion | Concurrent media/document tasks could exhaust tmpfs or memory and destabilize Odysseus | Shared admission, bounded queue, per-operation limits, aggregate budget and controlled exhaustion behavior |
| Cancellation leaves workers active | Resource reservations or temporary files may be released while worker/subprocess still uses them | Tie cancellation and cleanup to actual worker/process completion |
| Detached tasks outlive clients | Browser disconnect does not necessarily stop work; resource use can continue invisibly | Explicit job ownership, Stop semantics, process-wide limits and observable lifecycle |
| Unbounded logs/artifacts | Detached shell/Cookbook logs may consume persistent or temporary storage | Output caps, retention, cleanup, abandoned-job handling and backing-filesystem accounting |
| Persistent-volume exhaustion | Application/database state may fail or corrupt under storage pressure | Capacity budget, monitoring/alerts, controlled failure and recovery policy |
| Incomplete backup/recovery | Persistent data may be unrecoverable after failure or update | Independent backup and restore validation for app state and Chroma |
| Host lifecycle/collateral changes | Odysseus could interfere with protected services or SteamOS operation | Manual lifecycle, exact resource scope and explicit approval for host changes |

Risk severity and acceptance are not inferred solely from this table. The owner must explicitly accept any residual risk before deployment authorization.

---

## 5. Resource governance and workload safety

### 5.1 General rule

No resource limit may be selected arbitrarily. Limits must be derived from representative workload measurements under the exact reviewed image, runtime, configuration and security profile. The resource budget must account for aggregate effects across independent sessions and services, not merely per-request settings.

No current numeric concurrency or aggregate temporary-storage budget is approved by this document.

### 5.2 Temporary and media-processing work

The pinned-source review at `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4` identified temporary-file-producing work across multiple application paths, not just the Agent media tools.

Reviewed path families include:
- chat media ingress and Agent PDF/image/video processing;
- PDF attachment OCR in email polling and drafting flows;
- local speech-to-text upload/transcription;
- uploaded document/style-sample extraction;
- PDF memory import;
- document conversion, rendering and export;
- browser screenshot helper code (a live caller at the reviewed pin was not confirmed);
- detached shell/Cookbook logs, PID records and runner artifacts;
- subprocess output capture;
- workspace-local atomic staging and backups;
- persistent upload metadata staging and generated compose attachments;
- model/cache downloads, which are persistent cache assets rather than ordinary short-lived job temporaries.

The code uses multiple storage locations, including system temporary directories, `/app/data/tmp`, workspace-local directories and persistent application/compose storage. Therefore, a single `/tmp` tmpfs ceiling cannot represent the complete application storage budget.

### 5.3 Required workload/exhaustion contract

Before runtime workload validation, the technical design must provide:

1. One shared admission boundary for every enabled temporary-file-producing media/document path, covering all sessions and direct API/route entry points.
2. A process-wide active-job limit and bounded queue; work must be rejected or deferred before resource-intensive processing begins. If multiple application processes are used, admission must coordinate across them.
3. Per-operation limits for source bytes, page/frame counts, image dimensions/pixels, video duration, render dimensions and maximum temporary bytes.
4. An aggregate temporary-storage budget consistent with the actual tmpfs hard limit and container memory budget, including tmpfs pages and decoded/in-memory buffers.
5. Cancellation tied to worker completion: terminate and reap child processes; do not release worker slots/storage reservations or delete temporary directories while a worker still uses them.
6. Fail-closed exhaustion behavior: controlled error, no automatic retry storm, cleanup only after worker completion, and no new work until capacity is available.
7. A distinct policy for operational logs, detached job artifacts, browser/subprocess output, persistent caches and workspace-local staging; these are not all governed by the same `/tmp` budget.

The upload option named `max_concurrent_uploads=3` was found to count recent per-IP upload events in a 10-second window; it is not an in-flight upload count or global media-processing admission limit. Do not treat it as a workload governor.

The proposed 256 MiB `/tmp` ceiling remains **PROVISIONAL**, not a demonstrated safe capacity. It must not be enlarged or treated as adequate without measurements and owner review.

### 5.4 Persistent and cache storage

Application state, Chroma data, generated attachments, model caches, logs and workspace staging have different durability and cleanup requirements. Each must have:
- an explicit backing filesystem/mount;
- a capacity and peak-space model;
- ownership and access policy;
- retention/cleanup rules;
- failure behavior when capacity is exhausted;
- backup requirements where the data is durable or user-generated.

Temporary cleanup must never be used as a substitute for a persistent-data retention or backup policy.

---

## 6. Failure, cancellation and recovery requirements

Deployment readiness requires defined behavior for at least these conditions:

- application process crash or forced termination;
- Agent Stop or same-session run replacement;
- browser/SSE client disconnect while detached work continues;
- worker thread or subprocess that outlives its awaiting coroutine;
- ffmpeg, OCR, PDF conversion or transcription timeout/failure;
- `ENOSPC` or tmpfs/memory pressure;
- Chroma unavailable, full or corrupted;
- persistent-volume exhaustion or ownership mismatch;
- host reboot, SteamOS update or container runtime restart;
- interrupted backup, restore or application upgrade.

For each condition, the operational design must identify what stops, what continues, what state may be left behind, how it is detected, how cleanup is performed safely, and how service is restored.

**Worker lifecycle rule:** cancelling an asyncio coroutine that awaits `asyncio.to_thread` does not itself terminate the underlying blocking function. Any reservation, worker slot, child process and temporary directory must remain accounted for until the actual worker/process has completed or has been explicitly terminated and reaped.

**Recovery rule:** persistent application and vector-database data require independent backup and restore validation. A backup that has not been restored successfully is not a proven recovery path.

---

## 7. Decisions, accepted directions and unresolved matters

### 7.1 Accepted project directions

- Preserve the Agent's intended document/RAG/vector-memory capability through a separate Chroma service.
- Keep Chroma internal-only, with its own `/data` named volume and independent backup/recovery.
- Keep deployment assets and durable project state under the project root `/home/deck/odysseus-box/`, not mutable SteamOS system paths.
- Keep the Agent from receiving broad host authority; a mounted data volume is not itself a sandbox.
- Keep manual lifecycle and protect existing host services and unrelated resources.
- Continue source and documentation work without requiring a Git checkout on the Steam Deck.

### 7.2 Current blockers and open decisions

| Item | Status | Required next decision/evidence |
|---|---|---|
| Chroma image | BLOCKED | Review a non-blocked stable release and immutable digest; no pull/run of blocked pin |
| Temporary workload contract | OPEN | Complete path/call-graph/lifecycle/storage map and enforceable shared admission design |
| Numeric resource limits | NOT SET | Derive from representative worst-case workload; owner review required |
| Runtime tmpfs compatibility | OPEN | Validate exact mount options and application behavior only after image/profile prerequisites and separate approval |
| Browser screenshot path | INCONCLUSIVE | Identify live caller at pinned source revision or classify as dormant helper |
| Detached shell/Cookbook logs | OPEN | Trace output caps, retention, cleanup, abandoned jobs and backing filesystem |
| STT/email/memory/document route lifecycle | OPEN | Trace entry points, workers/subprocesses, cancellation and cleanup ownership |
| Persistent storage capacity | OPEN | Map actual mount destinations and peak usage across state, logs, caches and workspace |
| Backup/restore | NOT TESTED | Define and validate independent recovery procedures |
| Final network policy | OPEN | Complete policy and test coverage for all enabled paths |
| Installation plan | NOT AUTHORIZED | Prepare only after required gates close; separate owner approval required |

### 7.3 Rejected assumptions

- Sequential tool blocks within one Agent turn do not establish process-wide concurrency safety.
- Same-session run replacement does not limit independent sessions.
- A per-IP upload-event threshold is not a global in-flight media-processing limit.
- A 256 MiB `/tmp` ceiling is not proof of safe workload capacity.
- A tmpfs budget does not account for every temporary or persistent staging path.
- Coroutine cancellation does not guarantee that a worker thread or subprocess has stopped.
- A read-only root filesystem does not prove all application paths are safe or compatible.
- A successful disposable-container test does not prove application-image compatibility.
- A separate data volume does not protect secrets from Agent tools that can access that volume.
- A development/pre-release image is not an acceptable substitute for a reviewed stable release.

---

## 8. Deployment-readiness acceptance criteria

No installation recommendation may be made until the technical audit demonstrates, for the exact proposed deployment profile:

1. **Source and build integrity:** reviewed source pin, immutable image inputs, dependency/advisory disposition and reproducible build/release process.
2. **Identity and filesystem:** fixed non-root identity; proven volume ownership; explicit mount allowlist; read-only root; no broad host paths or runtime sockets.
3. **Agent authority:** prohibited execution routes and tools removed or hard-disabled at both route/API and Agent dispatch layers, with negative tests; any retained sensitive capability has an independent authorization boundary.
4. **Network:** final IPv4/IPv6, DNS, ingress, egress and peer-service policy; negative tests demonstrate prohibited reachability is blocked.
5. **Resource safety:** shared workload admission, bounded queue, per-operation and aggregate storage/memory limits, worker-aware cancellation, and controlled exhaustion behavior.
6. **Service lifecycle:** explicit start/stop/restart behavior, detached-job handling, bounded logs and artifacts, and no unintended autostart.
7. **Persistent data:** documented capacity, ownership, retention and separation for app state, Chroma, caches and generated user data.
8. **Backup/recovery:** successful restore tests for each durable service and a documented recovery sequence.
9. **Host protection:** no unintended host modifications; protected services/resources remain unaffected; all host-impacting actions are explicitly scoped.
10. **Operational documentation:** installation, configuration, lifecycle, update, rollback, backup, restore, monitoring and troubleshooting procedures reviewed.
11. **Residual risk:** all unresolved blockers closed or explicitly accepted by the owner; no unreviewed exception silently weakens the design.
12. **Final authorization:** exact installation plan reviewed and separately approved by the project owner.

A gate can be closed only on evidence appropriate to that gate. Documentation completion alone cannot convert an untested control into PASS.

---

## 9. Change management and revalidation

Revalidation is required when a change can affect a previously established security or compatibility property, including:
- source revision, dependency set, base image or image digest;
- container runtime, kernel, SteamOS release or relevant host security configuration;
- UID/GID mapping, mount paths/options, capabilities, seccomp profile or namespaces;
- network backend, IPv4/IPv6, DNS, ingress or egress policy;
- Agent tools, API routes, MCP integrations, background jobs or browser execution;
- media/document processing paths, worker model, concurrency or temporary storage;
- persistent-volume layout, database location, backup/restore method or ownership;
- lifecycle/autostart behavior or operational logging.

A new source revision invalidates source-specific conclusions until the relevant paths are rechecked. A changed deployment profile invalidates runtime conclusions outside the unchanged tested scope.

Every test and material decision must be recorded in the canonical Phase 1.4 audit. The audit's immediate-update, five-test checkpoint and archive rules remain authoritative.

---

## 10. Current project status and next work

**Record date:** 2026-12-06

| Area | Status |
|---|---|
| Project-owner governance | Established in this document; living record |
| Phase 1.4 technical audit | ACTIVE |
| Gate 6 | OPEN |
| Runtime-test accounting | 3/5 since unchanged v3.20 archive checkpoint |
| Chroma retention architecture | ACCEPTED |
| Chroma 1.5.9 image pin | BLOCKED — DO NOT PULL OR RUN |
| 256 MiB `/tmp` ceiling | PROVISIONAL |
| Shared media/document admission contract | OPEN |
| Installation | **NOT AUTHORIZED** |
| Gate 7 | BLOCKED until Gate 6 formally closes |

### Next technical work

Continue read-only pinned-source call-graph and lifecycle tracing for:
1. local STT;
2. email PDF attachment extraction;
3. uploaded style/document extraction;
4. PDF memory import;
5. document conversion/render/export;
6. shell/Cookbook detached logs and artifacts;
7. browser screenshot helper call sites;
8. subprocess output capture and workspace/persistent staging.

For each path, establish the entry point, worker/subprocess model, cancellation semantics, cleanup owner, actual storage destination and whether it belongs under the shared media admission governor or a separate operational/persistent-storage policy.

Do not choose numeric limits, run workload tests, pull images, build, install or modify host/container resources as part of this documentation record. Such actions require their own technical design, preflight and explicit approval.

### Current authorization statement

**Phase 1.4 remains an audit-only activity. Installation is NOT AUTHORIZED. Gate 6 remains OPEN. Gate 7 must not begin until Gate 6 formally closes.**

This document records project-owner requirements and the implications of current evidence. It does not close gates, accept residual risks on the owner's behalf, or authorize any deployment action.

---

## Change log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-06 | Initial project-owner governance and deployment-readiness document; separates owner-level requirements and decisions from Phase 1.4 technical evidence. |
