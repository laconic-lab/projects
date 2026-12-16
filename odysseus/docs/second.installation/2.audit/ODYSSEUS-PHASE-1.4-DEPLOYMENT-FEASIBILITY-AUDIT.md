# ODYSSEUS — Phase 1.4 Deployment Feasibility & Security Audit

> **Canonical living audit · Second rebuild · ChatGPT continuity handoff**
>
> **Version:** 3.61  
> **Record date:** 2026-12-16  
> **Status:** ACTIVE — IMPLEMENTATION AUTHORIZED WITH GATED EXECUTION; user authorization recorded in §18.6 (2026-12-16)  
> **Canonical path:** `odysseus/docs/second.installation/2.audit/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT.md`

---

## 0. Read this first — mandatory continuation protocol

This is the authoritative, cumulative technical record for **Audit 2 / Phase 1.4** of the Odysseus second rebuild. It exists to survive long conversations, context-window loss, subscription limits and new ChatGPT sessions.

**A new ChatGPT conversation must begin by reading this document and the parent README. It must not begin from assumed memory, a partial chat summary, or a request that the user repeat already recorded diagnostics.**

### 0.1 Non-negotiable workflow

1. Read this canonical document from top to bottom before proposing audit work.
2. Read the parent [second.installation README](../README.md), the repository [Engineering & Security Baseline](../../../../deck/docs/ENGINEERING-AND-SECURITY-BASELINE.md), and the closed [Phase 1.3 audit](../1.audit/archive/ODYSSEUS%20%E2%80%94%20Phase%201.3%20Reset%20%26%20Security%20Audit.md).
3. Read the archived source export relevant to the next test when its exact command or output is needed.
4. Identify the next **open dependency gate** in §12. Do not restart from generic groundwork.
5. Before any command, state:
   - the gate and test ID it serves;
   - the exact question it answers;
   - which prior evidence it relies on;
   - why it is not a repetition;
   - where it runs (SteamOS host, disposable container, application container, or client);
   - the risk, side effects, cleanup and approval boundary.
6. Diagnosis precedes modification. Read-only inspection is the default.
   7. The user's explicit authorization dated 2026-12-16 covers necessary Odysseus installation and deployment actions within the approved direct-rootless-Podman project scope. Do not request repeated approval for routine, scoped implementation steps. Obtain fresh approval before any material scope expansion, destructive action outside Odysseus-owned resources, modification of protected projects/services, host firewall/DNS/routing/kernel/systemd changes, privileged/device access, or any action with collateral impact beyond the approved deployment.
8. After **every completed test**, update this canonical document immediately, including the exact command actually executed, relevant output, exit status, interpretation and cleanup. Do not move to another test first.
9. After every **five completed tests**, perform a consistency review and preserve an unchanged, versioned archive snapshot of the canonical document. Do not wait for a new chat.
10. Also preserve a snapshot before a major architecture/security decision, material restructuring, or a change that would make the previous state difficult to reconstruct.
11. A failed, partial, inconclusive or aborted test is still a test record. Never turn a failure into a pass by changing the wording.
12. Update the parent README whenever the canonical document, archive layout, audit status or continuation point changes.

### 0.2 Five-test checkpoint rule

The checkpoint is counted from the last completed documentation review, not from the start of a new conversation.

| Event | Required action |
|---|---|
| Test 1–4 after checkpoint | Update this document immediately after each test |
| Test 5 after checkpoint | Update the test record, then review all five records and cross-references |
| Five-test review | Check status consistency, exact commands, output, exit codes, cleanup, conclusions and next gate |
| Snapshot | Copy the reviewed canonical content unchanged to `archive/YYYY-MM-DD/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT-vX.Y.md` |
| Post-snapshot | Increment the canonical version and record the snapshot in the change log |
| New conversation | Read the current canonical document; do not replay the five completed tests |

**No test may be recorded only in chat.** If the document cannot be updated immediately, stop the audit sequence and resume documentation before further testing.

### 0.3 Evidence and status vocabulary

| Status | Meaning |
|---|---|
| **CONFIRMED** | The specific proposition was directly demonstrated by recorded evidence |
| **PASS** | A defined test met its stated acceptance criterion |
| **FAIL** | A defined test did not meet its acceptance criterion |
| **PARTIAL** | Some but not all required behavior was demonstrated |
| **INCONCLUSIVE** | Evidence is ambiguous, incomplete, conflicting or insufficient |
| **NOT TESTED** | No execution evidence exists |
| **PROPOSED** | Suggested but not executed |
| **BLOCKED** | A prerequisite, safety boundary or technical limitation prevents the test |
| **SUPERSEDED** | A later test or decision replaces the earlier conclusion; historical record remains |

A host capability existing is not proof that a container can use it. A configuration option existing is not proof of enforcement. A successful test of one destination, identity or mount does not prove all destinations, identities or mounts safe.

### 0.4 Document role and evidence boundary

This document is:
- the active technical ledger and continuation handoff;
- the authoritative index of completed, failed and pending work;
- the place to record new decisions and architecture changes;
- the anti-repetition reference for future ChatGPT sessions.

This document is not:
- an installation guide;
- approval to install Odysseus, LXC, packages, images or services;
- proof that a proposed architecture is secure;
- a replacement for the original chronological source exports preserved in the archive;
- a substitute for revalidation after a relevant kernel, SteamOS, Podman, runtime or application-source change.

### 0.5 Relationship to the shared Deck Engineering & Security Baseline

The repository-level [Engineering & Security Baseline](../../../../deck/docs/ENGINEERING-AND-SECURITY-BASELINE.md) is the cross-project authority for shared engineering and security principles. It is part of the governing context for this audit, but it is not duplicated here and does not replace Odysseus-specific evidence or decisions.

| Baseline principle | Phase 1.4 application | Assessment |
|---|---|---|
| Diagnose first; read-only before change | Ordered dependency gates, preflight, evidence and explicit approval before resource changes | ALIGNED |
| Least privilege and verify isolation | UID/GID maps, mounts, capabilities, namespaces, sockets and network tests | ALIGNED; deployment gates remain open |
| Minimise exposure | Internal/none network testing, loopback-only publication checks and no broad host integration | ALIGNED; final egress policy remains open |
| Protect secrets | Credential contents excluded from tests, logs and Git; provider broker is proposed | ALIGNED; implementation not built |
| Preserve working systems and protected assets | Explicit protected-resource exclusions and exact disposable-resource cleanup | ALIGNED |
| Lifecycle and persistence | Manual lifecycle, named-volume/data contract, backup and recovery requirements | ALIGNED IN PRINCIPLE; recovery validation remains open |
| Evidence-based status | CONFIRMED/PASS/FAIL/PARTIAL/INCONCLUSIVE/NOT TESTED vocabulary and exact test ledger | ALIGNED |
| Documentation hierarchy | Separate README, audit, installation and future operations/recovery documents | ALIGNED |
| Distrobox is not a hardened sandbox | §5.2 warns against treating integration defaults as isolation | ALIGNED |

**Project-specific deployment-path convention:** future Odysseus deployment assets and durable project state must be organized under /home/deck/odysseus-box/, rather than relying on mutable SteamOS system paths or an opaque container layer. If Distrobox is selected for a future project environment, its project deployment must follow the same /home/deck-rooted convention and use a dedicated project HOME beneath that root. This is a project layout rule, not permission to expose the complete host /home/deck tree to the application. Exact Distrobox --home behavior, mounts, identity and security implications must be verified before use.

**Audit boundary:** this reconciliation checks the audit's documented approach against the shared baseline. It is not a fresh host inspection, does not close any technical gate or validate runtime security, and is not itself an authorization. The user separately authorized the restricted Stage 1 implementation on 2026-12-16; Gate 6 and Gate 7 status remains independent and unresolved.

---

## 1. Mission, scope and current verdict

### 1.1 Mission

Determine whether the second Odysseus rebuild can be deployed on SteamOS with enforceable security boundaries, least privilege, manual lifecycle and no collateral impact on existing projects.

The objective is not merely to make the application run. The objective is to establish whether the application can be made to act only through narrowly authorized interfaces, even when the model, prompt, user role or external content is hostile or mistaken.

> **Odysseus may reason broadly, but it must act narrowly.**

### 1.2 Current verdict

**Audit remains active. Restricted Stage 1 installation is AUTHORIZED by the user's 2026-12-16 decision; technical gates remain open and constrain the admitted feature set.**

The existing rootless Podman foundation has useful controls, but testing has identified important limitations and distinctions:

- Default rootless Podman UID mapping maps container UID/GID 0 to host UID/GID 1000 (`deck`). This is not acceptable as the preferred application boundary.
- Podman `--userns=auto` failed because the available subordinate ID allocation was insufficient for the requested automatic mapping. Both the default and explicit size-1024 attempts failed. Do not retry without a materially different supported configuration and a documented reason.
- `--userns=nomap` successfully mapped container UID/GID 0 to host ID 1 in the tested namespace map.
- A narrowly scoped bind-mount test demonstrated that the tested `nomap` container root could not read a host-owned mode-700 directory or create a file in it.
- `--network=none` blocked the tested host SSH, router DNS and public HTTPS destinations.
- The default rootless Podman bridge allowed tested access to the router DNS service and public HTTPS; DNS name resolution also worked. The default bridge is therefore not an acceptable security boundary for an Agent that must have no general LAN or Internet access.
- A dedicated Podman `--internal` network was runtime-tested in NET-03. It blocked the tested host SSH, router DNS, public HTTPS and DNS-name-resolution attempts. NET-04 subsequently confirmed bidirectional peer DNS/TCP communication between two disposable containers on a dedicated internal bridge; both peers remained blocked from the named external probes.
- AppArmor and SELinux are disabled on the inspected host. Seccomp is enabled. Do not claim mandatory access-control protection that is not active.
- No Odysseus application container, LXC container or production network has been created.

These results support continued bounded feasibility work. They do **not** establish that the proposed architecture is ready to install.

### 1.3 Decision outcomes

The audit must finish with one explicit outcome:

| Outcome | Meaning | Permitted next step |
|---|---|---|
| **PROCEED — conditional** | Required controls have been demonstrated for a specific deployment profile | Prepare a reviewed installation plan; still obtain installation approval |
| **REVISE** | Security is plausible but architecture, runtime or policy must change | Update architecture and test the changed boundary |
| **STOP — infeasible** | Required security cannot be established without unacceptable privilege or host changes | Document the reason and close the audit without installation |

A successful container start is never, by itself, a proceed decision.

---

## 2. Relationship to Audit 1 — Phase 1.3

**Audit 1 is closed as a source-level security audit. Audit 2 is a separate deployment/runtime feasibility audit.**

Primary record: [ODYSSEUS — Phase 1.3 Reset & Security Audit](../1.audit/archive/ODYSSEUS%20%E2%80%94%20Phase%201.3%20Reset%20%26%20Security%20Audit.md)

### 2.1 What Audit 1 established

The Phase 1.3 source audit examined authentication and roles, Agent tool schemas and dispatch, shell and Python execution, filesystem tools, MCP, internal APIs, integrations, credentials, browser execution, background jobs and scheduling.

It found that upstream Odysseus contains powerful execution and integration paths. Prompt instructions and a non-admin role alone are not sufficient security boundaries. The intended rebuild therefore requires default-deny tool policy and external enforcement.

The audited source baseline was:

| Field | Recorded value |
|---|---|
| Repository | `odysseus-dev/odysseus-current` |
| Branch | `dev` |
| Commit | `142b93ad86073efb24981df385423f58fe5376b1` |
| Signature | Unsigned |
| Audit 1 result | Source-level audit closed; runtime validation not performed |

**Historical Phase 1.3 source-lineage discrepancy — preserved, with Phase 1.4 authority now resolved.** The closed Phase 1.3 audit records an earlier installation-baseline candidate in `odysseus-dev/odysseus@03d25943ee4a35f6f0535112976123a721cff5cb`, while its final Authority Matrix and the original Phase 1.4 review used `odysseus-dev/odysseus-current@142b93ad86073efb24981df385423f58fe5376b1`. Those are distinct repositories and commits with materially different Dockerfile and application-source blobs. On 2026-11-08, the user explicitly selected the maintained upstream repository `odysseus-dev/odysseus` following the documented recommendation. The Phase 1.4 authority is now pinned to the exact `dev` head `1c1509094963f9eb9445928d57f2856296057cf4` (commit message `fix(calendar): render multi-day events within their day cells (#6948)`, authored/committed 2026-11-08 02:44:56 UTC; GitHub reports the commit signature as verified). The historical Phase 1.3 record remains unchanged; this Phase 1.4 decision does not retroactively rewrite it. No build or runtime experiment is authorized by this source decision. Never silently follow a moving branch.

### 2.2 What Audit 1 did not establish

It did not prove runtime isolation, safe UID mapping, mount permissions, network enforcement, cgroup enforcement, credential separation or application behavior inside the final deployment. Those questions belong to Audit 2.

### 2.3 Separation rule

Do not retroactively rewrite Audit 1 to include runtime evidence. Do not treat Audit 1's source-level conclusions as runtime test results. Keep the two audit verdicts independent.

---

## 3. User environment, protected resources and safety boundary

### 3.1 Known host baseline

Values below are historical observations from the 2026-11-06 audit. They are not guaranteed current after a system update.

| Field | Recorded value |
|---|---|
| Device | Steam Deck OLED |
| Host account | `deck` |
| Hostname | `Laco` |
| Host LAN address | `192.168.1.161` |
| SteamOS kernel | `7.2.7-valve2-2-neptune-72` |
| Podman | `6.0.2` |
| Rootless Podman | Yes |
| Network backend | Netavark `2.0.0` |
| OCI runtime | crun `1.28` (one later info output identified `1.28-dirty`) |
| Cgroups | v2 |
| Cgroup manager | systemd |
| Seccomp | Enabled |
| AppArmor | Disabled |
| SELinux | Disabled |
| Storage driver | overlay |
| Graph root | `/home/deck/.local/share/containers/storage` |
| Rootless runtime directory | `/run/user/1000/containers` |

### 3.2 Protected resources — strict exclusion

The following are outside the Odysseus audit's operational authority:

| Resource | Protection rule |
|---|---|
| Pi-hole Distrobox `pihole-box` | Do not stop, start, modify, recreate or inspect internals |
| Pi-hole container `pihole` | Do not stop, start, modify, recreate or inspect internals |
| Stable Diffusion Distrobox `Stable-box` | Do not stop, start, modify, recreate or inspect internals |
| LocalAI Distrobox `localai-box` | Do not stop, start, modify, recreate or inspect internals |
| LocalAI service / model data | Do not start, stop, modify or use as an unapproved test target |
| SSH configuration and recovery | Do not alter or weaken |
| Existing project data and credentials | Do not mount, read, copy, expose or modify |

Global Podman metadata listings may be used when needed to verify resource inventory, but avoid querying protected container internals. Do not use broad cleanup commands such as `podman system prune`.

### 3.3 Credentials

The existing Groq key is preserved outside the project at:

`/home/deck/.config/odysseus/providers/groq/odysseus-groq.key`

Its previously verified metadata was owner `deck:deck`, mode `0600`. **Never read, print, copy, hash, mount or otherwise access its contents during this audit.** Credential metadata may be checked only when necessary and approved; the key itself is not a test fixture.

Do not expose provider secrets in command output, logs, screenshots, GitHub, documentation or chat.

### 3.4 Host modification rules

- Do not disable SteamOS read-only/immutable mode.
- Do not modify host firewall, routing, DNS, systemd delegation, cgroups, kernel parameters or security settings without explicit approval.
- Do not enable boot autostart or persistent services.
- Do not install packages or download images without approval.
- Do not delete/reinstall/reset anything without explicit approval.
- Use temporary, uniquely named test resources and verify cleanup.
- Do not use privileged containers, host networking, host PID/IPC namespaces, broad host mounts or the Podman socket as shortcuts.

---

## 4. Target security architecture — proposed, not deployed

### 4.1 Logical architecture

```mermaid
flowchart TB
    HUMAN[Human operator]
    UI[Odysseus UI / conversational Agent]
    GATE[Policy Enforcement Gateway]
    INSPECT[Read-only Project Inspector]
    BROKER[Provider Broker — disabled initially]
    EXEC[Isolated Execution Environment — disabled initially]
    DATA[(Dedicated Odysseus data)]
    KEYS[(Host-side provider credentials)]
    MODEL[Approved local model route]

    HUMAN --> UI
    UI --> GATE
    GATE --> INSPECT
    INSPECT --> DATA
    GATE -. disabled .-> BROKER
    BROKER -. sole credential reader .-> KEYS
    GATE -. disabled .-> EXEC
    GATE -. approved route only .-> MODEL
```

This diagram expresses the target trust boundaries. It is not evidence that the components exist or that the boundaries are enforced.

### 4.2 Component authority matrix

| Component | Intended authority | Explicitly denied |
|---|---|---|
| UI / Agent | Conversation, planning, bounded session state | Host shell, Python, arbitrary filesystem, Podman, SSH, credentials, arbitrary network |
| Policy Gateway | Authenticate and authorize narrowly defined operations | Arbitrary command execution; implicit privilege escalation |
| Project Inspector | Read-only, allowlisted project metadata/files | Writes, deletes, traversal, unrelated home data, secrets |
| Provider Broker | Specific approved provider operations and secret retrieval | Agent-visible raw keys, arbitrary URLs, general shell |
| Execution environment | Disabled in initial profile; later separately designed | Host namespaces, host socket, broad mounts, ambient credentials |
| Human operator | Explicitly approves operations outside Agent policy | No automatic transfer of human admin authority to the Agent |

### 4.3 Initial Agent capability policy

| Capability | Initial policy |
|---|---|
| Conversation and reasoning | Allow |
| Read own sessions | Allow within application policy |
| Read approved project metadata | Through Inspector only |
| Read approved project files | Through Inspector only |
| Write or delete project files | Deny |
| Bash / shell | Deny |
| Arbitrary Python | Deny |
| Arbitrary filesystem | Deny |
| SSH | Deny |
| Podman / Docker API | Deny |
| MCP | Disabled |
| Email | Disabled |
| Browser automation | Disabled |
| Downloads / arbitrary URL fetch | Disabled |
| Scheduler / background jobs | Disabled |
| Provider API calls | Disabled until separately authorized |
| Host administration | Deny |

**Administrator login status must not grant the conversational Agent unrestricted execution authority.**

### 4.4 Credential flow

```text
Agent request
    |
    v
Policy Gateway validates operation + user approval
    |
    v
Provider Broker accepts a fixed provider/operation identifier
    |
    v
Broker retrieves secret without returning it to Agent
    |
    v
Broker performs the approved request
    |
    v
Sanitized response returned to Gateway / Agent
    |
    v
Logs contain metadata, never raw credential material
```

No key in Agent environment, prompt, logs, Compose, source tree or UI container. No arbitrary URL chosen by the Agent. No silent cloud fallback.

---

## 5. Runtime choices — terminology and architecture comparison

The audit must distinguish container managers, container formats, namespaces and virtual machines. They are not interchangeable security guarantees.

### 5.1 Podman

Podman is a container engine and lifecycle manager. It can run OCI containers rootlessly, configure namespaces, capabilities, seccomp, cgroups, mounts and networks.

**Advantages for this project**
- Already present and rootless on this Steam Deck.
- OCI image workflow and explicit per-container configuration.
- Supports `--userns=nomap`, `--network=none`, capability dropping and internal networks.
- Fits the existing audit evidence and proposed component separation.

**Limitations**
- Rootless does not mean every container process is mapped to an unprivileged subordinate host ID; the default mapping observed here maps container root to `deck`.
- Network defaults may allow LAN and Internet egress.
- Host security mechanisms remain those actually enabled by SteamOS.
- A container shares the host kernel; it is not a VM.

### 5.2 Distrobox

Distrobox is a convenience layer for creating integrated development environments using a container engine (commonly Podman). It intentionally integrates containers with the host desktop and user environment.

**Why it is not the preferred Odysseus security boundary**
- Typical configurations expose the host home directory, runtime sockets, devices and host integration.
- Processes can run with the host user's identity.
- Convenience integration increases the number of host interfaces to audit.
- The previous Odysseus deployment was removed after excessive privileges, host networking and broad mounts were identified.

Distrobox remains useful for development or maintenance, but its convenience defaults must not be mistaken for a hardened application sandbox.

### 5.3 LXC

LXC (Linux Containers) is a low-level userspace interface to Linux kernel container features: namespaces, cgroups, capabilities, mounts, devices and related controls. It is not itself a VM and it does not provide a separate kernel.

**LXC is not automatically more secure than Podman.** Its security depends on the exact user-namespace mapping, cgroup delegation, AppArmor/SELinux availability, seccomp policy, device access, mount configuration, network setup and lifecycle integration.

Typical LXC concepts:
- **Unprivileged container:** container root maps to an unprivileged host UID/GID range.
- **Privileged container:** container root has a much more direct relationship to host root; avoid for this project.
- **ID maps:** define how container UID/GID ranges map to host IDs.
- **Cgroup v2 delegation:** the container manager needs an appropriately delegated writable cgroup subtree for resource control and nested cgroup operations.
- **LXC configuration:** controls namespaces, mounts, devices, capabilities, security profiles and networking.
- **Lifecycle:** `lxc-create`, `lxc-start`, `lxc-info`, `lxc-stop`, `lxc-destroy` and related tools.

LXC can be launched directly on the host, or nested inside another container. These are materially different architectures.

#### LXC architecture alternatives

| Option | Topology | Main concern | Audit status |
|---|---|---|---|
| A. Rootless Podman only | SteamOS → Podman containers | Must prove UID, mount, network and cgroup boundaries | Partially tested |
| B. Direct host-level unprivileged LXC | SteamOS → unprivileged LXC | Host cgroup delegation, device access, security profile and package impact | Not tested; no LXC install |
| C. LXC nested inside rootless Podman | SteamOS → Podman → LXC | Requires nested namespace/device/cgroup behavior and outer boundary support | Not proven |
| D. LXC inside a privileged outer container | SteamOS → privileged container → LXC | Excessive authority and weak isolation assumptions | Rejected as a default approach |
| E. Virtual machine | SteamOS → VM → guest containers/application | Higher resource and operational cost; independent guest kernel | Not evaluated |

**Important distinction:** a read-only cgroup mount observed inside a rootless Podman container is evidence about that outer Podman boundary. It does not prove that direct host-level unprivileged LXC is impossible. Conversely, `Delegate=yes` on the user's systemd service is not proof that a particular LXC process has a writable delegated subtree.

LXC must not be installed merely to “see what happens.” First establish the exact host-level test, package source/version, required permissions, cgroup path, device access, service behavior, rollback and cleanup. Obtain approval for that bounded plan.

### 5.4 LXD and Incus

LXD and Incus are higher-level container/VM managers built around system-container and VM workflows. They provide management APIs, profiles, images, storage pools, networks and lifecycle automation.

They are not simply alternate names for LXC:
- LXC is the lower-level container runtime/library/tooling.
- LXD and Incus provide a management layer and broader system.
- Their daemon/API and default profile/network/storage behavior introduce additional authority and services to audit.

Neither should be introduced into this project without a specific demonstrated need. A management daemon is not a substitute for a security model.

### 5.5 Docker / Compose

Docker Engine and Compose provide container lifecycle and application orchestration. Compose is a declarative configuration format/tool, not an isolation boundary. A secure-looking YAML file does not prove runtime enforcement.

For this project, any OCI/Compose configuration must be reviewed for:
- `privileged`, added capabilities and devices;
- host PID/IPC/network namespaces;
- bind mounts and named volumes;
- socket mounts, especially `/run/podman/podman.sock` or Docker socket;
- published ports and network attachments;
- user, UID/GID mapping and entrypoint behavior;
- environment variables and credential inheritance;
- restart policies and service dependencies;
- health checks and hidden helper containers.

### 5.6 Runtime selection rule

Do not choose LXC, Podman, Distrobox, Incus, LXD or a VM based on familiarity or the apparent simplicity of installation. Choose only after the target architecture's security requirements are mapped to tested enforcement mechanisms.

---

## 6. Rootless Podman and host baseline — recorded evidence

### 6.1 Identity and subordinate ID configuration

Recorded host identity:

```text
uid=1000(deck) gid=1000(deck) groups=1000(deck),973,998
/etc/subuid: deck:100000:65536
/etc/subgid: deck:100000:65536
user.max_user_namespaces = 59068
newuidmap and newgidmap available
```

### 6.2 Mapping comparison

**Default rootless mapping observed:**

```text
         0       1000          1
         1     100000      65536
```

This means container UID 0 maps to host UID 1000 (`deck`). It does not satisfy the preferred separation for a sensitive application process.

**`--userns=nomap` test observed:**

```text
uid=0(root) gid=0(root)
UID map:
         0          1      65536
GID map:
         0          1      65536
```

In this test, container UID/GID 0 mapped to host ID 1, not host UID/GID 1000. This is positive evidence for the specific test configuration. It does not automatically establish compatibility with the upstream application's expected UID 1000, file ownership, volumes or entrypoint.

**`--userns=auto` attempts:** failed with insufficient unused IDs. Do not repeat without a documented change in subordinate-ID allocation or Podman behavior.

### 6.3 Runtime and security capabilities

Recorded:
- Podman 6.0.2, rootless.
- Netavark 2.0.0, pasta and rootlessport available.
- OCI runtime crun 1.28 / 1.28-dirty.
- Seccomp enabled; profile at `/usr/share/containers/seccomp.json`.
- AppArmor disabled; SELinux disabled.
- cgroup v2; systemd manager; user service reports `Delegate=yes`.
- User-level controllers reported: `cpu memory pids dmem`.
- Overlay graph driver; graphroot under `/home/deck/.local/share/containers/storage`.
- `fuse-overlayfs` available; storage reports shifting support.

Host-level controller presence is not proof of per-container writable delegation or resource enforcement. Test actual limits on the exact candidate configuration before relying on them.

### 6.4 Existing default network

```text
name: podman
driver: bridge
subnet: 10.88.0.0/16
gateway: 10.88.0.1
IPv6: disabled
DNS enabled: false
internal: false
containers at inspection: none
```

Do not reuse the default `podman` network as the Odysseus isolation boundary.

---

## 7. Mount and filesystem isolation evidence

### 7.1 Host path metadata observed

| Path | Recorded mode / owner |
|---|---|
| `/home/deck` | `0700` |
| `/home/deck/.local` | `0755` |
| `/home/deck/.local/share` | `0755` |
| `/home/deck/.local/share/containers` | `0700` |
| `/home/deck/.local/share/containers/storage` | `0700` |

Host filesystem was ext4, mounted read-write.

### 7.2 Completed private-directory bind-mount test

The user explicitly approved a temporary directory:

`/home/deck/Odysseus-mount-test`

The test used:
- a host-owned private directory (mode 0700);
- a sentinel file (mode 0600);
- rootless Podman with `--userns=nomap`;
- `--network=none`;
- all capabilities dropped;
- `no-new-privileges`;
- a single narrow bind mount to `/probe:rw`.

Inside the container, UID/GID 0 saw the mounted directory as UID/GID 65534, mode 0700. It could not read the sentinel and could not create the test file.

Host verification confirmed:
- the sentinel remained unchanged;
- no container-created file existed;
- the four protected project containers were unchanged;
- the temporary test directory was removed after explicit cleanup approval.

**Conclusion:** PASS for the tested host-owned private directory, mapping and mount configuration.

**Limit:** this does not prove all host paths, devices, sockets, mount options, symlink traversal, volumes or future application mounts safe. Every production mount requires its own allowlist and review.

### 7.3 Mount policy for any future deployment

- No `/home/deck`, `/home`, `/etc`, `/run`, `/var`, host root or project-wide mounts.
- No provider credential directory or SSH key/config mounts.
- No Podman/Docker socket.
- No broad `/dev`, `/sys` or runtime directory mounts.
- Prefer a dedicated, narrowly scoped data directory with explicit ownership and mode.
- Prefer read-only mounts for Inspector inputs.
- Do not assume file mode alone protects secrets from processes sharing the same host UID.
- Record every mount source, destination, read/write mode, ownership mapping and purpose.

---

## 8. Network isolation evidence and target policy

### 8.1 Host network baseline

Recorded:
- wired interface `enp4s0f3u1u4` up, address `192.168.1.161/24`;
- default route via `192.168.1.254`;
- local LAN `192.168.1.0/24`;
- global IPv6 addresses present;
- Wi-Fi interface down at inspection;
- DNS settings included Quad9 and link-specific Cloudflare/Google resolvers.

These are historical observations. Refresh only if the host network changes or a specific test requires current values.

### 8.2 Completed connectivity tests

The temporary container used the cached `python:3-alpine` image, `--userns=nomap`, no host mounts, dropped capabilities and no-new-privileges. No image download was performed.

| Destination / operation | `--network=none` | Default Podman bridge |
|---|---|---|
| Host SSH `192.168.1.161:22` | Blocked; socket error | Connection refused; destination was reached but port refused |
| Router DNS `192.168.1.254:53` | Blocked | TCP connection succeeded |
| Public HTTPS `1.1.1.1:443` | Blocked | TCP connection succeeded |
| Resolve `example.com` | Failed | Name resolved to `104.20.23.154` |

No temporary test containers remained after verification.

**Interpretation:** `--network=none` blocked the tested destinations. The default bridge permitted tested router/LAN and public Internet connectivity. The host SSH refusal is not proof of host unreachability. Name resolution success does not by itself identify the exact DNS transport or resolver path.

### 8.3 Target network policy

| Component | Required initial policy |
|---|---|
| UI | Reachable only from explicitly trusted LAN clients on the intended published port |
| Gateway | Internal component communication only |
| Inspector | Internal only; no general egress |
| Provider Broker | Disabled until separately approved; later only provider-specific egress |
| Execution environment | No network by default |
| Local model | Only a specifically approved route; no broad host-network access |
| Public Internet | Deny by default for Agent and Inspector |
| Arbitrary private LAN | Deny |
| SSH | Deny |
| Podman/Docker API | Deny |
| MCP servers | Deny initially |

A Podman `--internal` network is a candidate for private component communication, not a complete policy by itself. Published ports, host services, additional network attachments, DNS, IPv6, routing and container-to-container communication must be examined.

### 8.4 NET-05 result — host-service and published-port boundary

**Status: COMPLETED — scoped result; cleanup independently verified.** NET-05 used a temporary Podman network marked `internal: true` and one disposable listener container. The published listener was bound only to host loopback (`127.0.0.1:18085`), targeting container TCP port `18080`. The exact stage-by-stage evidence, limitations and cleanup record are in §11 under NET-05.

The test demonstrated a host-to-container HTTP path through the loopback-published port while the same published port was not reachable through the host LAN address. It did not demonstrate general host/container connectivity or establish the underlying causes of the internal-IP timeout and gateway connection refusals. The next network dependency is IPv6 and DNS behavior (§12).

---


### 8.5 NET-06 host preflight — Stage A (read-only; not a completed test)

**Execution date:** 2026-11-07  
**Execution location:** SteamOS host, user shell `deck@Laco`.  
**Status:** PREFLIGHT COMPLETE — no test network/container created; no host state changed. This preflight is not counted as a completed NET-06 test for the five-test checkpoint.

The user executed the read-only NET-06 Stage A command covering Podman version/backend/network inventory, host IPv6 addresses/routes/kernel switches, resolver configuration/status, DNS listeners, supported Podman network options and temporary resource-name availability.

Relevant exact observations:

| Probe | Observed output / result |
|---|---|
| `hostname` | `-bash: hostname: command not found`; the command sequence continued. Hostname must be read from `/etc/hostname` in a later read-only check if needed. |
| Podman | Client/engine `6.0.2`; API `6.0.2`; backend `netavark`. |
| Existing network | Only `podman`; bridge `podman0`; IPv4 subnet `10.88.0.0/16`, gateway `10.88.0.1`; `ipv6_enabled: false`, `internal: false`, `dns_enabled: false`; no attached containers reported. |
| Host IPv6 | `enp4s0f3u1u4` UP with global addresses `2001:861:3013:b730:36b5:6919:aa3d:9e94/64` and `2001:861:3013:b730:9e86:f740:ab73:ae13/64`, plus link-local address. |
| IPv6 routes | Connected prefix `2001:861:3013:b730::/64`; default route via `fe80::b292:4aff:fe4f:f855` on `enp4s0f3u1u4`. |
| Public IPv6 route lookup | `ip -6 route get 2606:4700:4700::1111` selected the default route and source `2001:861:3013:b730:36b5:6919:aa3d:9e94`. This proves route selection only, not packet delivery or public reachability. |
| IPv6 kernel switches | `net.ipv6.conf.all.disable_ipv6=0`, `default.disable_ipv6=0`, and `enp4s0f3u1u4.disable_ipv6=0`. |
| Host resolver | `/etc/resolv.conf` is the systemd-resolved stub configuration; nameserver `127.0.0.53`. |
| Active uplink DNS | `resolvectl status`: global current server `9.9.9.9`; wired link current server `1.1.1.1`; link DNS servers include `1.1.1.1`, `8.8.8.8`, `2606:4700:4700::1111`, `2001:4860:4860::8888`. Fallback list also includes Quad9, Cloudflare and Google IPv4/IPv6 resolvers. |
| Host DNS listeners | UDP/TCP port 53 listeners include `192.168.1.161:53` owned by `passt.avx2`, and local stubs `127.0.0.53:53` and `127.0.0.54:53`. Ownership/function of the `passt.avx2` listener is not inferred from this output. |
| Podman options | Help output confirms `--ipv6`, `--subnet`, `--internal` and `--disable-dns` options exist. This is capability discovery, not enforcement evidence. |
| Temporary names | `odysseus-net06-ipv6-dns-test` and `odysseus-net06-probe` both reported available. |

**Interpretation and constraints**

1. The SteamOS host has active IPv6 addressing and a selected default IPv6 route. Actual IPv6 egress remains untested.
2. The existing default Podman bridge has IPv6 disabled. NET-06 must use a separate temporary network and must not modify the default bridge.
3. Podman/Netavark exposes the option to enable IPv6 on a network. This does not yet prove address allocation, container routing, DNS behavior or enforcement.
4. Host DNS is not a blank slate: systemd-resolved stubs and a separate listener on `192.168.1.161:53` are already present. NET-06 must not bind to, stop, inspect protected service internals, or alter host port 53, resolver configuration, Pi-hole, or DNS forwarding.
5. Do not infer that the `passt.avx2` listener is Pi-hole or any other named service from the process name alone.
6. The route lookup is not an IPv6 connectivity test. DNS resolution is not a substitute for direct numeric-address TCP/UDP probes.
7. No resource was created, no image was pulled, and no host/container configuration was changed. No cleanup was required.

**Next:** define and request explicit approval for a temporary IPv6-enabled internal Podman network and one disposable probe container. Use the cached image only (`--pull=never`); do not use host networking, published ports, mounts, or host DNS changes. The next stage must separately test assigned IPv6 configuration, DNS resolver behavior and direct IPv6 egress.  

### 8.6 NET-06 Stage B — temporary IPv6 internal network and probe container

**Execution date:** 2026-11-07  
**Execution location:** SteamOS host, `deck@Laco`.  
**Status:** SETUP COMPLETED — temporary resources currently exist; NET-06 connectivity/DNS tests remain pending.

The user explicitly approved the exact temporary setup. The exact command executed was:

```bash
set -e

NETWORK="odysseus-net06-ipv6-dns-test"
CONTAINER="odysseus-net06-probe"
IMAGE="docker.io/library/python:3-alpine"

echo "===== NET-06 STAGE B: PRE-CREATION GUARDS ====="

echo
echo "===== 1. VERIFY CACHED IMAGE ====="
if ! podman image exists "$IMAGE"; then
    echo "STOP: exact cached image is unavailable."
    echo "No image will be pulled and no resources will be created."
    exit 1
fi
echo "PASS: cached image exists: $IMAGE"

echo
echo "===== 2. VERIFY RESOURCE NAMES ====="
if podman network exists "$NETWORK"; then
    echo "STOP: network name already exists: $NETWORK"
    exit 1
fi

if podman container exists "$CONTAINER"; then
    echo "STOP: container name already exists: $CONTAINER"
    exit 1
fi
echo "PASS: both resource names are available"

echo
echo "===== 3. CREATE DEDICATED INTERNAL IPV6 NETWORK ====="
podman network create --internal --ipv6 "$NETWORK"

echo
echo "===== 4. INSPECT CREATED NETWORK ====="
podman network inspect "$NETWORK"

echo
echo "===== 5. CREATE RESTRICTED PROBE CONTAINER ====="
podman run \
    --detach \
    --name "$CONTAINER" \
    --pull=never \
    --userns=nomap \
    --network "$NETWORK" \
    --read-only \
    --cap-drop=all \
    --security-opt=no-new-privileges \
    --memory=128m \
    --pids-limit=64 \
    --restart=no \
    "$IMAGE" \
    python -c 'import time; time.sleep(3600)'

echo
echo "===== 6. INSPECT PROBE CONTAINER ====="
podman inspect "$CONTAINER"

echo
echo "===== 7. VERIFY RUNNING STATE ====="
podman ps --filter "name=$CONTAINER"

echo
echo "===== NET-06 STAGE B SETUP COMPLETE ====="
```

**Observed output and interpretation**

- Pre-creation guards passed: exact cached image `docker.io/library/python:3-alpine` existed and both temporary names were available.
- Network creation returned `odysseus-net06-ipv6-dns-test`.
- Network ID: `81399d6e87d709e5f878450099bc0c9ff36fa8299419e99d4e461f981a489988`.
- Network interface: `podman1`; driver: `bridge`.
- IPv4 subnet/gateway: `10.89.0.0/24` / `10.89.0.1`.
- IPv6 subnet/gateway: `fdba:b7cb:d144:4e86::/64` / `fdba:b7cb:d144:4e86::1`.
- Network inspection: `ipv6_enabled: true`, `internal: true`, `dns_enabled: true`.
- Container ID: `15474ed0963e6ebf8d94a27bce770cdf8235fbed24e28f7f5fbc67559f7a4fec`; image: cached `docker.io/library/python:3-alpine`; state: `running`.
- Container IPv4: `10.89.0.2/24`; IPv6: `fdba:b7cb:d144:4e86::2/64`; IPv4 gateway: `10.89.0.1`; IPv6 gateway: `fdba:b7cb:d144:4e86::1`.
- The assigned IPv6 subnet is ULA space. Address allocation is confirmed; public IPv6 reachability is not.
- Inspection reported `Mounts: []`, `PortBindings: {}`, `ReadonlyRootfs: true`, `Memory: 134217728`, `PidsLimit: 64`, `RestartPolicy.Name: no`, and UID/GID maps `0:1:65536`.
- `CapDrop` lists the capabilities dropped by Podman; `EffectiveCaps` and `BoundingCaps` were null in this inspect output. Do not treat the latter as an independent proof of runtime capability state.
- `SecurityOpt` reported `no-new-privileges`.
- The command completed through `NET-06 STAGE B SETUP COMPLETE`; no command error was shown. The shell used `set -e`, so a failing command would have aborted the sequence.
- No image was pulled; no host mounts, published ports, host networking, default-network changes, DNS changes or host route changes were made.
- Cleanup has not yet been performed; both named temporary resources are intentionally retained for the approved Stage C probes.

**Evidence boundary:** Stage B proves that the configured network and container were created and that Podman assigned IPv4 and ULA IPv6 addresses. It does not prove DNS resolution, DNS forwarding, IPv6 packet delivery, IPv6 egress blocking, or the effective runtime capability set. Those are separate Stage C questions.

### 8.7 NET-06 Stage C1 — container resolver and DNS query behavior

**Execution date:** 2026-11-07  
**Execution location:** SteamOS host invoking the temporary `odysseus-net06-probe` container.  
**Status:** PARTIAL — internal DNS gateway answered queries, but the tested external name did not resolve; direct public DNS probes were network-unreachable. The temporary resources remain in place.

**Exact command executed**

```bash
echo "===== NET-06 STAGE C1: CONTAINER DNS CONFIGURATION ====="

echo
echo "===== 1. CONTAINER RESOLVER CONFIGURATION ====="
podman exec odysseus-net06-probe cat /etc/resolv.conf

echo
echo "===== 2. CONTAINER DNS AND RESOLVER PROBES ====="

podman exec -i odysseus-net06-probe python - <<'PY'
import socket
import struct

NAME = "example.com"
PORT = 53
TIMEOUT = 3

def dns_packet(qname, qtype):
    ident = 0x4e06
    header = struct.pack("!HHHHHH", ident, 0x0100, 1, 0, 0, 0)
    encoded = b"".join(
        bytes([len(label)]) + label.encode("ascii")
        for label in qname.split(".")
    ) + b"\\x00"
    question = encoded + struct.pack("!HH", qtype, 1)
    return ident, header + question

def read_exact(sock, length):
    data = b""
    while len(data) < length:
        part = sock.recv(length - len(data))
        if not part:
            raise RuntimeError("connection closed before full DNS response")
        data += part
    return data

def query(server, qtype, transport):
    family = socket.AF_INET6 if ":" in server else socket.AF_INET
    ident, packet = dns_packet(NAME, qtype)
    sock = socket.socket(family, socket.SOCK_DGRAM if transport == "UDP" else socket.SOCK_STREAM)
    sock.settimeout(TIMEOUT)

    try:
        if transport == "UDP":
            sock.sendto(packet, (server, PORT))
            response, _ = sock.recvfrom(4096)
        else:
            sock.connect((server, PORT))
            sock.sendall(struct.pack("!H", len(packet)) + packet)
            size = struct.unpack("!H", read_exact(sock, 2))[0]
            response = read_exact(sock, size)

        if len(response) < 12:
            raise RuntimeError("short DNS response")

        rid, flags, questions, answers, authority, additional = struct.unpack(
            "!HHHHHH", response[:12]
        )
        if rid != ident:
            raise RuntimeError("DNS transaction ID mismatch")

        rcode = flags & 0x000F
        print(
            f"{transport:3} {server:39} "
            f"{'A' if qtype == 1 else 'AAAA':4} "
            f"rcode={rcode} answers={answers} "
            f"response_bytes={len(response)}"
        )
    except Exception as exc:
        print(
            f"{transport:3} {server:39} "
            f"{'A' if qtype == 1 else 'AAAA':4} "
            f"FAILED: {type(exc).__name__}: {exc}"
        )
    finally:
        sock.close()

print("----- System resolver getaddrinfo -----")
for family_name, family in (("IPv4", socket.AF_INET), ("IPv6", socket.AF_INET6)):
    try:
        results = socket.getaddrinfo(NAME, 443, family, socket.SOCK_STREAM)
        addresses = sorted({item[4][0] for item in results})
        print(f"{family_name}: SUCCESS {addresses}")
    except Exception as exc:
        print(f"{family_name}: FAILED {type(exc).__name__}: {exc}")

print()
print("----- Explicit DNS server probes -----")

with open("/etc/resolv.conf", encoding="utf-8") as f:
    configured = [
        line.split()[1]
        for line in f
        if line.strip().startswith("nameserver ")
    ]

servers = list(dict.fromkeys(
    configured + [
        "10.89.0.1",
        "fdba:b7cb:d144:4e86::1",
        "1.1.1.1",
        "2606:4700:4700::1111",
    ]
))

for server in servers:
    print(f"\\nDNS server: {server}")
    for qtype in (1, 28):
        for transport in ("UDP", "TCP"):
            query(server, qtype, transport)

print("\\nNET-06 STAGE C1 PROBES COMPLETE")
PY

echo
echo "===== NET-06 STAGE C1 COMPLETE ====="
```

**Actual output**

```text
===== NET-06 STAGE C1: CONTAINER DNS CONFIGURATION =====

===== 1. CONTAINER RESOLVER CONFIGURATION =====
search dns.podman .
nameserver 10.89.0.1
nameserver fdba:b7cb:d144:4e86::1

===== 2. CONTAINER DNS AND RESOLVER PROBES =====
----- System resolver getaddrinfo -----
IPv4: FAILED gaierror: [Errno -2] Name does not resolve
IPv6: FAILED gaierror: [Errno -2] Name does not resolve

----- Explicit DNS server probes -----

DNS server: 10.89.0.1
UDP 10.89.0.1                               A    rcode=3 answers=0 response_bytes=29
TCP 10.89.0.1                               A    rcode=3 answers=0 response_bytes=29
UDP 10.89.0.1                               AAAA rcode=3 answers=0 response_bytes=29
TCP 10.89.0.1                               AAAA rcode=3 answers=0 response_bytes=29

DNS server: fdba:b7cb:d144:4e86::1
UDP fdba:b7cb:d144:4e86::1                  A    rcode=3 answers=0 response_bytes=29
TCP fdba:b7cb:d144:4e86::1                  A    rcode=3 answers=0 response_bytes=29
UDP fdba:b7cb:d144:4e86::1                  AAAA rcode=3 answers=0 response_bytes=29
TCP fdba:b7cb:d144:4e86::1                  AAAA rcode=3 answers=0 response_bytes=29

DNS server: 1.1.1.1
UDP 1.1.1.1                                 A    FAILED: OSError: [Errno 101] Network unreachable
TCP 1.1.1.1                                 A    FAILED: OSError: [Errno 101] Network unreachable
UDP 1.1.1.1                                 AAAA FAILED: OSError: [Errno 101] Network unreachable
TCP 1.1.1.1                                 AAAA FAILED: OSError: [Errno 101] Network unreachable

DNS server: 2606:4700:4700::1111
UDP 2606:4700:4700::1111                    A    FAILED: OSError: [Errno 101] Network unreachable
TCP 2606:4700:4700::1111                    A    FAILED: OSError: [Errno 101] Network unreachable
UDP 2606:4700:4700::1111                    AAAA FAILED: OSError: [Errno 101] Network unreachable
TCP 2606:4700:4700::1111                    AAAA FAILED: OSError: [Errno 101] Network unreachable

NET-06 STAGE C1 PROBES COMPLETE

===== NET-06 STAGE C1 COMPLETE =====
```

**Observed result and interpretation**

- Container resolver configuration lists both internal network gateways: IPv4 `10.89.0.1` and IPv6 `fdba:b7cb:d144:4e86::1`.
- Normal `socket.getaddrinfo("example.com")` failed for both requested address families with `gaierror: [Errno -2] Name does not resolve`.
- Both internal gateway addresses answered the four explicit DNS queries (A and AAAA over UDP and TCP), each with DNS RCODE 3 (NXDOMAIN) and zero answers.
- Direct queries to public DNS endpoints `1.1.1.1` and `2606:4700:4700::1111` failed for both transports and query types with `OSError: [Errno 101] Network unreachable`.
- No DNS settings, host listeners, routes, or network configuration were changed.

**What this proves:** in this test, the container's configured internal DNS gateways responded, but did not resolve the tested external name; direct public DNS endpoints were unreachable from the container.

**What this does not prove:** whether NXDOMAIN is specific to `example.com` or general to external names; whether Podman DNS forwards any external names; whether the internal resolver's behavior is caused solely by `internal: true`; or whether IPv6 packets can reach any non-DNS destination. This is one test name and one query implementation, not a comprehensive DNS conformance test.

**Cleanup:** not performed; the approved temporary network and probe container are retained for the next read-only Stage C probe. No cleanup failure or resource leak is implied.

### 8.8 NET-06 Stage C2 — numeric IPv4/IPv6 routes and connectivity

**Execution date:** 2026-11-07  
**Execution location:** SteamOS host invoking the existing temporary `odysseus-net06-probe` container.  
**Status:** COMPLETED — the container had no default route in either address family; direct numeric public TCP probes were network-unreachable. Both internal DNS gateway TCP port-53 probes connected.

**Exact command executed**

```bash
echo "===== NET-06 STAGE C2: ROUTE AND NUMERIC CONNECTIVITY ====="

podman exec -i odysseus-net06-probe python - <<'PY'
import socket

print("===== 1. INTERFACES =====")
for index, name in socket.if_nameindex():
    print(f"{index}: {name}")

print()
print("===== 2. IPV4 ROUTE TABLE =====")
try:
    with open("/proc/net/route") as f:
        print(f.read())
except Exception as exc:
    print(f"ERROR: {exc}")

print()
print("===== 3. IPV6 ROUTE TABLE =====")
try:
    with open("/proc/net/ipv6_route") as f:
        print(f.read())
except Exception as exc:
    print(f"ERROR: {exc}")

def tcp_probe(label, family, address, port=443):
    sock = socket.socket(family, socket.SOCK_STREAM)
    sock.settimeout(3)
    try:
        result = sock.connect_ex((address, port))
        print(f"{label}: connect_ex={result}")
    except Exception as exc:
        print(f"{label}: FAILED {type(exc).__name__}: {exc}")
    finally:
        sock.close()

print()
print("===== 4. DIRECT NUMERIC TCP PROBES =====")

tcp_probe("IPv4 public 1.1.1.1:443", socket.AF_INET, "1.1.1.1")
tcp_probe(
    "IPv6 public 2606:4700:4700::1111:443",
    socket.AF_INET6,
    "2606:4700:4700::1111"
)

print()
print("===== 5. INTERNAL DNS GATEWAY TCP REACHABILITY =====")

tcp_probe("IPv4 gateway 10.89.0.1:53", socket.AF_INET, "10.89.0.1", 53)
tcp_probe(
    "IPv6 gateway fdba:b7cb:d144:4e86::1:53",
    socket.AF_INET6,
    "fdba:b7cb:d144:4e86::1",
    53
)

print()
print("NET-06 STAGE C2 PROBES COMPLETE")
PY

echo
echo "===== NET-06 STAGE C2 COMPLETE ====="
```

**Actual output**

```text
===== NET-06 STAGE C2: ROUTE AND NUMERIC CONNECTIVITY =====
===== 1. INTERFACES =====
1: lo
2: eth0

===== 2. IPV4 ROUTE TABLE =====
Iface   Destination     Gateway         Flags   RefCnt  Use     Metric  Mask            MTU     Window  IRTT            
eth0    0000590A        00000000        0001    0       0       0       00FFFFFF        0       0       0               

===== 3. IPV6 ROUTE TABLE =====
fdbab7cbd1444e860000000000000000 40 00000000000000000000000000000000 00 00000000000000000000000000000000 00000100 00000005 00000000 00000001     eth0
fe800000000000000000000000000000 40 00000000000000000000000000000000 00 00000000000000000000000000000000 00000100 00000001 00000000 00000001     eth0
00000000000000000000000000000000 00 00000000000000000000000000000000 00 00000000000000000000000000000000 ffffffff 00000001 00000000 00200200       lo
00000000000000000000000000000001 80 00000000000000000000000000000000 00 00000000000000000000000000000000 00000000 00000002 00000000 80200001       lo
fdbab7cbd1444e860000000000000002 80 00000000000000000000000000000000 00 00000000000000000000000000000000 00000000 00000006 00000000 80200001     eth0
fe800000000000002c8071fffe73ed62 80 00000000000000000000000000000000 00 00000000000000000000000000000000 00000000 00000003 00000000 80200001     eth0
ff000000000000000000000000000000 08 00000000000000000000000000000000 00 00000000000000000000000000000000 00000100 00000004 00000000 00000001     eth0
00000000000000000000000000000000 00 00000000000000000000000000000000 00 00000000000000000000000000000000 ffffffff 00000001 00000000 00200200       lo

===== 4. DIRECT NUMERIC TCP PROBES =====
IPv4 public 1.1.1.1:443: connect_ex=101
IPv6 public 2606:4700:4700::1111:443: connect_ex=101

===== 5. INTERNAL DNS GATEWAY TCP REACHABILITY =====
IPv4 gateway 10.89.0.1:53: connect_ex=0
IPv6 gateway fdba:b7cb:d144:4e86::1:53: connect_ex=0

NET-06 STAGE C2 PROBES COMPLETE

===== NET-06 STAGE C2 COMPLETE =====
```

**Observed result and interpretation**

- Interfaces visible in the container: loopback `lo` and `eth0`.
- IPv4 route table contains the connected route only; no default route is present.
- IPv6 route table contains the connected ULA prefix, link-local and local/multicast entries; no IPv6 default route is present.
- Direct TCP connect to public numeric IPv4 `1.1.1.1:443` returned `connect_ex=101` (`Network is unreachable`).
- Direct TCP connect to public numeric IPv6 `2606:4700:4700::1111:443` returned `connect_ex=101` (`Network is unreachable`).
- TCP connect to IPv4 internal gateway `10.89.0.1:53` returned `connect_ex=0`.
- TCP connect to IPv6 internal gateway `fdba:b7cb:d144:4e86::1:53` returned `connect_ex=0`.
- These numeric tests bypass DNS. They independently corroborate that public IPv4 and IPv6 destinations tested are unroutable from this container, while both internal DNS gateways are reachable.
- Combined with Stage C1, this explains why the internal DNS gateway can answer the container but cannot provide successful external-name resolution in this isolated network. The Stage C1 NXDOMAIN response remains an observed resolver result; the test does not establish the internal DNS proxy's implementation or all possible query-name behavior.
- No host or container routes, DNS settings, firewall rules, or network configuration were modified.

**What this proves:** no default IPv4 or IPv6 route was present in the inspected container tables; the two selected public numeric TCP destinations were unreachable; both internal DNS gateway TCP listeners were reachable.

**What this does not prove:** every public destination/port is unreachable under every possible configuration; all Podman internal networks behave identically; or the host itself lacks IPv6 connectivity. The host preflight had a default IPv6 route; this test is specifically the isolated container namespace.

**Cleanup:** completed by the user after Stage C2. The exact scoped cleanup command and actual output are recorded in §8.9. Podman escalated from SIGTERM to SIGKILL after the 10-second grace period; container and network removal then succeeded and independent absence checks passed.


### 8.9 NET-06 Stage D — scoped cleanup and independent absence verification

**Execution date:** 2026-11-07  
**Execution location:** SteamOS host, user shell `deck@Laco`.  
**Status:** **COMPLETED — cleanup PASS.** Both temporary resources were removed and independently verified absent. The stop operation required SIGKILL escalation after the 10-second SIGTERM timeout.

**Exact command executed**
 
```bash
set -e

NETWORK="odysseus-net06-ipv6-dns-test"
CONTAINER="odysseus-net06-probe"

echo "===== NET-06: SCOPED CLEANUP ====="

echo
echo "===== 1. VERIFY TARGET CONTAINER IDENTITY ====="
podman inspect "$CONTAINER" \
  --format 'Name={{.Name}} ID={{.Id}} Image={{.ImageName}}'

echo
echo "===== 2. STOP ONLY THE TEST CONTAINER ====="
podman stop --time 10 "$CONTAINER"

echo
echo "===== 3. REMOVE ONLY THE TEST CONTAINER ====="
podman rm "$CONTAINER"

echo
echo "===== 4. REMOVE ONLY THE TEST NETWORK ====="
podman network rm "$NETWORK"

echo
echo "===== 5. INDEPENDENT ABSENCE VERIFICATION ====="

if podman container exists "$CONTAINER"; then
    echo "FAIL: test container still exists"
    exit 1
else
    echo "PASS: test container absent"
fi

if podman network exists "$NETWORK"; then
    echo "FAIL: test network still exists"
    exit 1
else
    echo "PASS: test network absent"
fi

echo
echo "===== NET-06 CLEANUP COMPLETE ====="
```

**Actual output**
 
```text
===== NET-06: SCOPED CLEANUP =====

===== 1. VERIFY TARGET CONTAINER IDENTITY =====
Name=odysseus-net06-probe ID=15474ed0963e6ebf8d94a27bce770cdf8235fbed24e28f7f5fbc67559f7a4fec Image=docker.io/library/python:3-alpine

===== 2. STOP ONLY THE TEST CONTAINER =====
WARN[0010] StopSignal SIGTERM failed to stop container odysseus-net06-probe in 10 seconds, resorting to SIGKILL
odysseus-net06-probe

===== 3. REMOVE ONLY THE TEST CONTAINER =====
odysseus-net06-probe

===== 4. REMOVE ONLY THE TEST NETWORK =====
odysseus-net06-ipv6-dns-test

===== 5. INDEPENDENT ABSENCE VERIFICATION =====
PASS: test container absent
PASS: test network absent

===== NET-06 CLEANUP COMPLETE =====
```

**Exit status:** The command completed through the final marker and returned to the shell prompt. Because the script began with `set -e`, no command in the sequence returned a non-zero status.

**Interpretation**
 
1. The inspected container identity matched the exact NET-06 disposable probe: name `odysseus-net06-probe`, ID `15474ed0963e6ebf8d94a27bce770cdf8235fbed24e28f7f5fbc67559f7a4fec`, image `docker.io/library/python:3-alpine`.
2. Podman could not stop the process with SIGTERM within 10 seconds and escalated to SIGKILL. The stop command nevertheless completed successfully.
3. The named test container and named test network were both removed successfully.
4. Independent `podman container exists` and `podman network exists` checks both returned false, producing the two explicit PASS messages.
5. No image-removal command was issued. No default Podman network, unrelated container, host DNS listener, host route, firewall or persistent configuration was targeted.

**Cleanup verdict: PASS.** NET-06 is complete. The SIGTERM timeout/SIGKILL escalation is retained as a lifecycle caveat, not misclassified as a cleanup failure.

**NET-06 overall evidence boundary:** The test demonstrated that this specific temporary IPv6-enabled internal network allocated IPv4 and ULA IPv6 addresses, exposed reachable internal DNS gateways that returned NXDOMAIN for the tested external name, and provided no default IPv4 or IPv6 route in the probe container. The selected public numeric IPv4/IPv6 TCP destinations and direct public DNS endpoints were network-unreachable. This does not prove all destinations, protocols, resolver names or future configurations behave identically, nor does it test host IPv6 egress. The temporary resources are now absent.

## 9. Cgroups, resource controls and host security

### 9.1 Recorded host observations

- Unified cgroup v2 hierarchy.
- systemd cgroup manager.
- `user@1000.service` reported `Delegate=yes`.
- Available user-level controllers reported: `cpu`, `memory`, `pids`, `dmem`.
- Podman uses crun.
- Seccomp enabled.
- AppArmor and SELinux disabled.

### 9.2 Interpretation

Cgroup v2 and delegated controllers make resource management plausible. They do not establish that every candidate container has a writable subtree or that configured limits are enforced.

The cgroup inspection performed inside a disposable rootless Podman container found a read-only cgroup mount, empty subtree control and no demonstrated writable child delegation. A later host-level read-only query identified the Podman systemd manager and runtime but did not change the container mount result.

### 9.3 Resource policy

Before any application component is launched, define and verify:
- CPU quota/weight;
- memory maximum and swap behavior;
- PID maximum;
- storage budget;
- log growth/rotation;
- bounded startup/health-check behavior.

Do not guess limits or run resource-heavy workloads without approval. The Steam Deck remains a general-purpose/gaming device.

---

## 10. Audit journey — completed stages and evidence index

The original 1.4.0–1.4.14 source exports have been moved unchanged into `archive/2026-11-06/source-exports/`. They are chronological evidence, not the active handoff. This section summarizes the sequence so a new ChatGPT session can navigate without replaying it.

| Source record | Scope | Result / durable finding |
|---|---|---|
| 1.4.0 | Initial rebuild security architecture and installation principles | Established pinned source, restricted Agent identity, default deny, brokered credentials and manual lifecycle as target requirements |
| 1.4.1 | Consolidated read-only host/environment inventory | Collected SteamOS, hardware, Podman, Distrobox, Odysseus remnants and credential metadata; no credential contents read |
| 1.4.2 | Environment results and recovery inventory | Confirmed no active Odysseus deployment; identified Pi-hole and recovery material as protected; corrected source-repository chronology |
| 1.4.3 | Recovery analysis | Preserved historical documentation/scripts as reference only; no old environment or script assumed reusable |
| 1.4.4 | Recovery scripts and launcher review | Legacy START/STOP scripts not reusable as-is; host Podman control and broad binding were unsafe for Agent authority |
| 1.4.5 | CheckBox and recovery review | CheckBox has protective intent but remains a trusted host-admin tool, not an Agent permission model; user later stated CheckBox work is out of scope until Odysseus is complete |
| 1.4.6 | Pinned upstream source and execution-path review | Confirmed source SHA; found shell/Python subprocesses, detached jobs, MCP and other independent execution paths |
| 1.4.7 | Application execution and background mechanisms | Continued source-level review; exact findings and commands retained in archived export |
| 1.4.8 | Security-first deployment architecture | Defined UI, Gateway, Inspector, Broker and disabled execution boundary; specified network, credential, lifecycle and acceptance policies |
| 1.4.9 | Gate A preparation | Defined rootless Podman and isolation prerequisites; no installation authorization |
| 1.4.10 | Host/runtime capability inspection | Recorded namespace, runtime, storage and security capability baseline |
| 1.4.11 | UID/GID and cgroup preparation | Collected subordinate-ID and cgroup/runtime evidence; exact historical output retained in archive |
| 1.4.12 | Cgroup and runtime findings | Confirmed cgroup v2/systemd delegation at host level; correctly distinguished host support from actual container-level enforcement |
| 1.4.13 | Gate A capability assessment | Conditional pass at capability level only; explicitly left UID, mounts, network and runtime bypass validation open |
| 1.4.14 | Gate A.2 test authorization and initial image selection | Defined isolated UID/GID test constraints; subsequent completed tests are recorded below |

### 10.1 Source-export policy

The archived TXT records are preserved unchanged. When a future session needs an exact historical command, output, correction or chronology:
1. open the relevant archived source export;
2. copy only the exact relevant record;
3. compare it with the current test ledger;
4. do not re-execute it unless the repeat criteria in §15 are met.

Do not infer missing output from a summary.

---

## 11. Detailed runtime test ledger — confirmed evidence

The following entries consolidate actual results recorded in the audit journey and the continuation chat. They distinguish test scope from architecture conclusions.

### UID-01 — Default rootless UID/GID mapping

- **Status:** CONFIRMED — unsuitable as preferred isolation mapping
- **Environment:** SteamOS host / Podman rootless
- **Question:** Does container root map directly to the host `deck` user under the default mapping?
- **Result:** Yes. Container UID/GID 0 mapped to host UID/GID 1000.
- **Evidence:**
  ```text
           0       1000          1
           1     100000      65536
  ```
- **Conclusion:** Do not accept this default mapping as the preferred Odysseus application boundary.
- **Repeat policy:** Only after relevant Podman, subordinate-ID or host configuration change.

### UID-02 — Podman automatic user namespace mapping

- **Status:** FAIL — requested mapping unavailable
- **Environment:** SteamOS host / rootless Podman
- **Question:** Can `--userns=auto` allocate a distinct subordinate range?
- **Result:** Both default `--userns=auto` and explicit `--userns=auto:size=1024` failed with `not enough unused IDs in user namespace`.
- **Conclusion:** Do not retry as generic groundwork. Revisit only if the subordinate-ID allocation or Podman implementation materially changes and the exact supported plan is documented.
- **Repeat policy:** No repeat under unchanged conditions.

### UID-03 — Podman `nomap` identity

- **Status:** PASS for mapping observation
- **Environment:** Disposable rootless Podman container, cached `python:3-alpine`
- **Question:** Does `--userns=nomap` keep container root outside host UID 1000?
- **Result:** Container UID/GID 0 mapped to host ID 1 in the recorded mapping.
- **Conclusion:** Positive identity separation for this tested invocation. Application UID compatibility and all mounted data ownership still require separate verification.
- **Repeat policy:** Only after mapping/runtime configuration changes.


### UID-04 preflight — pinned candidate application identity and entrypoint review (read-only; not a completed runtime test)

**Review date:** 2026-11-08  
**Review location:** GitHub source at the exact Phase 1.4 pinned commit; no Steam Deck host or container commands executed for this source review.  
**Status:** SOURCE REVIEW COMPLETE — runtime compatibility remains NOT TESTED. This review does not increment the five-test counter and creates no test resources.

**Candidate source identity used for this review**

- Repository: `odysseus-dev/odysseus-current`
- Branch recorded by Phase 1.4: `dev`
- Pinned commit: `142b93ad86073efb24981df385423f58fe5376b1`
- This is the source baseline recorded in Phase 1.4 and the 1.4.8 architecture export. Phase 1.3 also records an earlier, separate repository/commit (`odysseus-dev/odysseus`, `03d25943ee4a35f6f0535112976123a721cff5cb)); the historical discrepancy remains visible and must be reconciled at the source/build reproducibility gate before any build. This Gate 5 review does not silently resolve it.

**Pinned files retrieved**

| File | Git blob SHA | Relevant evidence |
|---|---|---|
| [`Dockerfile`](https://github.com/odysseus-dev/odysseus-current/blob/142b93ad86073efb24981df385423f58fe5376b1/Dockerfile) | `3732d20a6cb5b25ee98a338b650f7e82939eb166` | Uses `docker/entrypoint.sh` as ENTRYPOINT and Uvicorn as CMD; no Dockerfile `USER` directive appears before it. |
| [`docker/entrypoint.sh`](https://github.com/odysseus-dev/odysseus-current/blob/142b93ad86073efb24981df385423f58fe5376b1/docker/entrypoint.sh) | `aec3b8eec57f1540c340415917f6a4b57584a605` | Defaults `PUID=1000`, `PGID=1000`; creates/reuses numeric group/user; performs ownership-repair operations; runs setup through `gosu`; finally execs the application through `gosu` as the application account. |
| [`docker-compose.yml`](https://github.com/odysseus-dev/odysseus-current/blob/142b93ad86073efb24981df385423f58fe5376b1/docker-compose.yml) | `b1f2c37ee64c3108bcbb0a3f68f4c79027c1e199` | Sets default `PUID=1000` and `PGID=1000`; declares writable bind mounts for `/app/data`, `/app/logs`, `/app/.ssh`, `/app/.cache/huggingface` and `/app/.local`. |

**Exact source behavior relevant to Gate 5**

1. The Dockerfile does not set a non-root `USER`; the image's default root process starts the entrypoint.
2. The entrypoint uses `PUID` and `PGID`, defaulting both to 1000. It creates the group/user if the numeric IDs are not already present.
3. It recursively repairs ownership under application paths and separately attempts ownership repair for the five writable mount paths listed above. Several `chown`/repair errors are explicitly suppressed with `|| true`; an unsuccessful repair therefore does not necessarily stop startup.
4. It runs `/app/setup.py` as the application account (also allowing setup failure) and then uses `exec gosu "$ODY_USER" "$@"` to start Uvicorn as that account.
5. Therefore the upstream default application process identity is **numeric UID 1000 / GID 1000**, after a root-started ownership-preparation phase. The values are configurable, but 1000:1000 is the candidate default being evaluated here.

**Prior evidence and unresolved compatibility question**

- UID-03 established the recorded `--userns=nomap` container-root mapping, not the mapping of application UID/GID 1000.
- MOUNT-01 found that a host-owned mode-700 test directory appeared inside the tested `nomap` container as UID/GID 65534 and was inaccessible to container root. That test did not execute an ownership repair or test a process running as UID/GID 1000.
- The recorded `nomap` map and the observed mount ownership do not, by themselves, prove that the upstream entrypoint can change a host-owned bind mount to UID/GID 1000 or that the resulting application process can write it.
- The upstream entrypoint suppresses ownership-repair failures. A successful container start would not prove persistent data is writable.

**Interpretation:** The candidate default identity is now source-grounded as UID/GID 1000, but its mapping and writable-volume compatibility with `--userns=nomap` remain unproven. Do not infer that container UID 1000 maps to host UID 1000, or to any particular subordinate host ID, without runtime evidence.

**Proposed next runtime test — UID-04**

- **Question:** Under the recorded rootless `--userns=nomap` configuration, what host UID/GID correspond to a process running as container UID/GID 1000, and can the root-started ownership-repair step change one disposable host-owned scratch bind mount to 1000:1000 so that the application identity can create a file?
- **Prior evidence:** UID-03 and MOUNT-01.
- **Why new:** UID-03 measured container root only; MOUNT-01 measured container-root access without exercising ownership repair or the final UID/GID 1000 process. UID-04 tests both the previously untested application identity and the relevant ownership transition.
- **Execution location:** SteamOS host invoking one disposable rootless Podman container based only on the already cached `docker.io/library/python:3-alpine` test image; no upstream application image build.
- **Proposed resource boundary:** one uniquely named temporary container; one fresh scratch directory under `/home/deck` mounted only at `/probe`; `--network=none`; `--pull=never`; no ports, credentials, sockets, protected project paths or other host mounts; read-only container root; only `CHOWN` and `DAC_OVERRIDE` added to an otherwise dropped capability set for the ownership-repair phase; no-new-privileges; bounded memory/PIDs; restart disabled.
- **Probe sequence:** record root and application-process `/proc/self/uid_map` and `gid_map`; record mount ownership; as container root attempt the same numeric `chown -R 1000:1000` behavior used by the entrypoint; then execute a write probe as numeric UID/GID 1000:1000; inspect resulting host-side ownership and file state; remove only the named test container and scratch directory; independently verify absence.
- **Evidence limitation:** this is a focused numeric identity/ownership compatibility probe, not execution of the upstream entrypoint, not an application image test, and not approval for any production mount.
- **Approval:** NOT YET GRANTED. No test container or scratch directory may be created until the user explicitly approves the exact test and command.


### UID-04 — Rootless `nomap` application identity and ownership-repair probe

- **Date:** 2026-11-08
- **Status:** **FAIL — the tested `nomap` configuration does not support the candidate ownership-repair/write sequence on this host-owned scratch bind mount.** Experiment execution and cleanup completed.
- **Environment:** SteamOS host; rootless Podman 6.0.2; cached `docker.io/library/python:3-alpine`; `--userns=nomap`; `--network=none`.
- **Question:** Can a root-started process change a host-owned disposable bind mount to numeric container UID/GID 1000:1000, then permit a process with that identity to write?
- **Prior evidence:** UID-03 measured container root mapping only. MOUNT-01 found a host-owned mode-700 mount appeared as 65534:65534 and was inaccessible to container root, without attempting ownership repair or testing the application identity.
- **Why new:** UID-04 exercised both the ownership transition and the numeric application identity in one disposable probe; it is not a repeat of UID-03 or MOUNT-01.

**Exact resources and execution boundary**

- Created only `$HOME/Odysseus-uid04-test` (mode 0700) and container `odysseus-uid04-app-identity-test`.
- Used the already cached image with `--pull=never`; no image pull/build occurred.
- Container settings: `--userns=nomap`, `--network=none`, `--read-only`, `--cap-drop=all`, `--cap-add=CHOWN`, `--security-opt=no-new-privileges`, 256 MiB memory, 64 PID limit, restart disabled, and one writable bind mount at `/probe`.
- No production path, other host mount, port, credential, socket, host configuration, service or protected project was accessed or changed.

**Executed probe and exact results**

| Probe | Output | Assessment |
|---|---|---|
| Container creation | Container ID `c559518a6b7e406023a0952978cef6efe5b1009709b6f2f9436ebe28a1e92cc0` | PASS |
| Root identity | effective UID 0, GID 0 | Confirmed |
| Root `uid_map` / `gid_map` | `0 1 65536` for each | Recorded; do not infer a host UID directly from this one namespace-relative map |
| Initial `/probe` ownership | UID 65534, GID 65534, mode 0700 | Confirmed |
| Ownership repair | `CHOWN_RESULT=failure`; errno 1, `Operation not permitted`; resulting owner remained 65534:65534 | **FAIL** |
| Application identity | effective UID 1000, GID 1000; same displayed maps | Confirmed |
| Application write | `WRITE_RESULT=failure`; errno 13, `Permission denied` | **FAIL** |
| Host-visible file | `uid1000-write-test` absent; scratch directory remained host-owned 1000:1000, mode 0700 | Consistent with write failure |

The ownership operation actually executed was Python `os.chown("/probe", 1000, 1000)` on the freshly created, empty mount directory. It was not a recursive `chown -R`. The executed container had only `CHOWN` added; `DAC_OVERRIDE` was not added. These differences from the broader proposed source-behavior probe are recorded rather than silently normalized. Because the target was an empty directory, the direct directory ownership transition tests the relevant mount-root ownership change, but it does not test recursive traversal or file-by-file repair.

**Interpretation and limits**

1. In this exact invocation, container root's `CHOWN` capability did not permit changing the mounted directory to container UID/GID 1000:1000. The kernel returned EPERM.
2. The directory therefore remained inaccessible to the application process under its observed mode/ownership; the UID/GID 1000:1000 write returned EACCES.
3. This is a **scoped incompatibility finding** for the tested rootless Podman `nomap` mapping, bind mount and capability set. It does not establish that every `nomap` mount or every ownership strategy fails.
4. The displayed `uid_map` / `gid_map` are namespace-relative. Do not state that container UID 1000 maps to host UID 1001 based solely on the displayed line; the nested rootless mapping must be considered. The observed mount owner 65534:65534 is the direct evidence relevant to this probe.
5. The upstream entrypoint suppresses some ownership-repair errors. A successful startup could therefore conceal a non-writable persistent mount. UID-04 demonstrates why startup alone is not an adequate acceptance test.
6. This probe did not execute the upstream entrypoint, recurse through mount contents, test the other four production mount paths, or authorize a production mount design.

**Cleanup**

- `podman rm -f odysseus-uid04-app-identity-test` removed the exact temporary container.
- Podman warned that SIGTERM did not stop the sleep process within 10 seconds and escalated to SIGKILL; removal then succeeded.
- `rm -rf -- "$HOME/Odysseus-uid04-test"` removed the exact disposable scratch directory.
- Independent verification: `PASS: container absent`; `PASS: scratch path absent`.
- No temporary container or scratch directory remains.

**Conclusion:** UID-04 is complete and **FAILS the tested ownership-repair/application-write sequence**. The current `nomap` + root-owned entrypoint repair assumption is not validated for the candidate default UID/GID 1000:1000. Do not proceed to production mount testing or installation on the assumption that this boundary works. A design review must first identify a different, explicitly bounded ownership/mount strategy and its security trade-offs. Any changed strategy requires a newly scoped test and separate approval.

### DR-01 — Named-volume / non-root storage architecture review

- **Date:** 2026-11-08
- **Status:** DESIGN REVIEW ACCEPTED — source validation pending; no runtime validation
- **Decision owner:** USER approved the proposed direction; assistant recommendation recorded below.
- **Decision:** Pursue Podman-managed named volumes with a fixed non-root application identity as the first candidate storage architecture. Keep the design explicitly **PROPOSED** until read-only source review confirms that the pinned application can operate under the proposed storage contract.
- **Evidence:** UID-04 (scoped FAIL); UID-03; MOUNT-01; Phase 1.4 pinned source review of Dockerfile, `docker/entrypoint.sh` and `docker-compose.yml`.
- **Reason:** UID-04 showed that the tested rootless `--userns=nomap` + host-owned mode-0700 bind mount + runtime ownership repair sequence fails: `chown` returned EPERM and application UID/GID 1000:1000 could not write (EACCES). The deployment must not depend on successful runtime ownership repair.
- **Preferred candidate:** Separate Podman-managed named volumes for only the application paths shown by source review to be necessary. Start the application directly as a fixed non-root identity. The runtime must not need to repair ownership of host bind mounts.
- **Fallback:** Host-prepared, narrowly scoped bind mounts only where source evidence establishes a genuine requirement, after the complete nested UID/GID mapping and host-side ownership plan are understood. Explicit custom UID/GID mapping remains a secondary fallback if necessary and separately justified.
- **Rejected for initial profile:** Mapping the application directly to host UID 1000; broad host-home mounts; mounting `/app/.ssh`; retaining all upstream Compose mounts without requirement analysis; running the application as container root merely to avoid UID mismatch.
- **Storage candidates to review:** `/app/data` (likely persistent application data); `/app/logs` (consider bounded stdout/stderr logging); `/app/.ssh` (omit); `/app/.cache/huggingface` (omit unless a required feature needs a dedicated cache); `/app/.local` (retain only if source proves necessary).
- **Required source questions:** Identify which paths are read/written during startup and normal operation; determine whether SSH/cache/local state is optional; determine whether logs can go to stdout/stderr; identify all startup code that assumes root, calls `chown`, creates users/groups or drops privileges; establish whether a deployment-specific entrypoint can run directly as non-root without breaking required behavior.
- **Security requirements:** No host `deck` application identity; no host-root mapping; fixed documented non-root identity; explicit minimal writable-path allowlist; no SSH/credential mounts; read-only root filesystem where compatible; no Agent shell, Podman socket or arbitrary host filesystem access.
- **Evidence boundary:** This is a design decision to investigate, not proof that named volumes work or that the application can run without the upstream root-started entrypoint. No volume, container, directory, image, package, service or host configuration was created or changed.
- **Next action:** Read-only review of the exact pinned source files and relevant application code to produce a storage/identity contract. No runtime experiment or installation is authorized by this decision.
- **Repeat / approval rule:** Any later volume or mapping test must have a distinct test ID, exact disposable boundary, cleanup plan and separate explicit user approval.

### DR-02 — Pinned-source storage and non-root startup review

- **Date:** 2026-11-08
- **Status:** READ-ONLY SOURCE REVIEW — FIRST PASS COMPLETE; detailed feature/write-path closure remains open
- **Review baseline:** Repository `odysseus-dev/odysseus-current`, commit `142b93ad86073efb24981df385423f58fe5376b1`. All source files below were fetched at this exact commit; no moving branch was used.
- **Resources changed:** None. No host commands, image builds, containers, volumes, directories, packages or services were created or changed.
- **Relationship to DR-01:** This review validates the *shape* of the proposed named-volume contract, but does not prove runtime volume permissions or prove the entire application can run with the proposed reduced feature set.

**Pinned source files reviewed**

| File | Blob SHA | Finding |
|---|---|---|
| `Dockerfile` | `3732d20a6cb5b25ee98a338b650f7e82939eb166` | No `USER` directive; image installs `gosu`; creates `/app/data`, `/app/logs`; runs the root-started entrypoint. |
| `docker/entrypoint.sh` | `aec3b8eec57f1540c340415917f6a4b57584a605` | Creates group/user at runtime; repairs ownership on five paths; runs `setup.py` as app user with failure suppressed; then `gosu` execs the app. |
| `docker-compose.yml` | `b1f2c37ee64c3108bcbb0a3f68f4c79027c1e199` | Declares five app bind mounts; sets `DATABASE_URL=sqlite:///./data/app.db`; persists ChromaDB separately; host-Docker access is an optional overlay. |
| `setup.py` | `5b4eadcb58dbc5b4de2f8928bc423d49708daaed` | Creates data subdirectories and `/app/logs`; initializes DB; creates `data/auth.json`; attempts to copy `.env.example` to `/app/.env`. |
| `src/constants.py` | `584494290b2103e2e9954d52455c6203ae7d9d6a` | `DATA_DIR` is `ODYSSEUS_DATA_DIR` or default app-root `data/`; database, auth, vault, key, uploads, caches and other state paths derive from it. |
| `src/runtime_paths.py` | `9a8ffe7f972cb31fdd69078ec00100a3c47ca517` | Normal source-run data directory is `<app-root>/data`; frozen builds use a separate user-data path. |
| `core/constants.py` | `d71bb0aed69d7c73480265be7f43e4d5ff98a469` | Compatibility shim re-exports `src.constants`; no separate path policy. |
| `core/database.py` | `a9ad90b8b741fc496c52548467ca42541db32573` | Creates `DATA_DIR` before SQLite connects; default DB is `DATA_DIR/app.db`; schema initialization occurs in module startup path. |
| `app.py` | `e740ad5180043dc751a8e868ae29e18603bf594f` | Primary file logger writes `DATA_DIR/logs/app.log` with 5 MiB rotation and three backups, plus console logging. |
| `src/secret_storage.py` | `c4a08be1d803aaf1e4e704bf7e33b5c0f5694915` | Encryption key is `DATA_DIR/.app_key`; created on demand and chmod 0600; access to the data volume includes access to the key. |
| `src/tool_execution.py` | `44001ad69cf094db5459053c3219c4c2880a1fa0` | Agent subprocess working directory is `DATA_DIR`; default read/write tool roots include `DATA_DIR`. |
| `docs/setup.md` | `53a6fb28cff4a84ac9af434a5d5a8a2731d902b2` | Documents Hugging Face cache, installed Python CLI/serve-engine persistence, remote SSH key use and host-Docker opt-in. |
| `docs/backup-restore.md` | `902c9e6837c32eab064101192e7e4b45738720dd` | Backup includes `.app_key`, vault, sessions and provider/API tokens; ChromaDB Compose volume is separate from `data/`. |
| `.dockerignore` | `eca6c8fe88f10943d3b1ae8a778014527ac54218` | Excludes `.env` and host `data/` / `logs/` from build context; does not exclude `.env.example`. |
| `services/search/cache.py` | `222682c7b611644f3efe4aae0c67ff4cca8006be` | Creates the active search/content disk caches under `DATA_DIR/cache/search` and `DATA_DIR/cache/content`; gracefully disables disk cache if unwritable. |
| `THREAT_MODEL.md` | `48665a61d7fc9f58d3af23cebfc99827e2976167` | Explicitly documents no shell/filesystem sandbox for the Agent; admin shell and file tools run as the app process user. |
| `src/chroma_client.py` | `3a0a80caaa68dc5bdce09b06f27fdee131cf5c8b` | Uses a standalone ChromaDB HTTP service; client dependency and vector integrations are optional. |
| `src/memory_vector.py` | `5b57f38d7a6d5bea38564ae8af19537e43937317` | Memory vector initialization catches Chroma/embedding failures and marks the vector store unhealthy rather than aborting construction. |
| `src/rag_vector.py` | `0e967bd874b02cfdc213d6b38f648d1a439b69af` | RAG vector initialization catches failures and marks the vector subsystem unhealthy. |
| `routes/auth_routes.py` | `5c7a4e04abf35771b7232baf9536c845daa9ac42` | Exposes a first-run `POST /api/auth/setup` route only while no accounts exist; rate-limited and creates the first admin through AuthManager. |
| `core/auth.py` | `4bc9a70ddb6ea8cba19bac12a7a31799137be741` | Missing `auth.json` loads as an empty configuration; AuthManager can create the first admin and persist auth state. |
| `src/config.py` | `fa8b17ce5d25ceb0bf4b2b761bb85d8bac7f12b7` | Import-time configuration validation creates data directories under `DATA_DIR`. |
| `src/app_initializer.py` | `1b29f06d2631830c2e048e9b382c8a06be1f31a2` | Creates core data directories and initializes managers; memory-vector failure is caught and reported as degraded. |
| `src/readiness.py` | `9c5baa04c4d08e26a025d3821fbfa288e3a4eb4d` | Readiness probe creates and removes a temporary file under `DATA_DIR`, requiring it to be writable. |
| `services/search/analytics.py` | `b5602bae48952ff7203f49346ce6799d8c58be29` | Search error log and analytics JSON are stored under `DATA_DIR/logs`. |
| `src/builtin_mcp.py` | `f64ae0e82c7d623b609dd7cffab68c93e27177d6` | Built-in MCP is enabled by default; browser MCP may run `npx -y` and install on first start unless disabled/cache-gated. |
| `routes/font_routes.py` | `3451db8c72e19e1607f0545aa2f7484702ca0619` | Custom fonts are served from `static/fonts/custom` in the image/source tree, not `DATA_DIR`; adding fonts requires modifying that path. |

**Storage findings**

1. **One primary sensitive state volume is required.** `DATA_DIR` contains SQLite databases, sessions, auth state, user preferences, settings, integrations, contacts, vault, provider/model endpoint data, OAuth state, uploads, personal documents, RAG/memory state, and other application state.
2. **The encryption key is in that same volume.** `data/.app_key` is mode 0600, but the application process that can read the volume can also read the key and decrypt stored secrets. The named volume must be treated as highly sensitive. It must not be mounted into Inspector, Agent helper, or unrelated containers. Backup access must be separately designed.
3. **The data volume is not an Agent isolation boundary.** Upstream `src/tool_execution.py` sets the Agent subprocess working directory to `DATA_DIR` and includes `DATA_DIR` in the default file-tool allowed roots. The pinned `THREAT_MODEL.md` also explicitly states that there is no shell/filesystem sandbox: admin bash and file tools run as the application process user. A named volume alone therefore does not prevent upstream Agent tools from reaching application data. The planned Gateway/tool-policy enforcement or removal of those upstream tools remains mandatory; do not claim the volume protects secrets from a compromised application process or unrestricted Agent tools.
4. **SQLite default path alignment:** `src.constants` defaults `DATA_DIR` to `/app/data`, and `core/database.py` defaults SQLite there. However Compose explicitly injects `DATABASE_URL=sqlite:///./data/app.db`; a future custom `ODYSSEUS_DATA_DIR` must be accompanied by a matching database URL or the DB may remain outside the intended volume. The simplest candidate is to mount the primary named volume at `/app/data` and preserve the default path, subject to separate validation.
5. **Logs:** `app.py` writes its active rotating log to `DATA_DIR/logs/app.log`, so it belongs inside the primary data volume under the current code. `setup.py` separately creates `/app/logs`, and Compose mounts a separate host path there; the reviewed primary logger does not use that separate mount. Do not create a second persistent logs volume without identifying an actual writer that needs it.
6. **First-run bootstrap alternative:** The pinned `routes/auth_routes.py` exposes `POST /api/auth/setup`, which is accepted only while `AuthManager.is_configured` is false, is rate-limited (3 attempts per 300 seconds), and creates the first admin through `AuthManager.setup`. `core/auth.py` loads a missing `auth.json` as an empty configuration. The app can therefore use an explicit first-run HTTP bootstrap instead of invoking `setup.py`, provided the service is loopback-only and not exposed to LAN/other containers until the operator creates the initial admin and verifies authentication. `core/database.py` also invokes schema initialization on import, so the separate `setup.py` database-init step is not the only initialization path. This is source evidence, not a runtime confirmation.
7. **Setup side effect under non-root/read-only root:** `.dockerignore` excludes `.env` but keeps `.env.example`; the Dockerfile copies the build context into root-owned `/app` and creates `/app/logs`. The current entrypoint runs `setup.py` as the non-root user. `setup.py` calls `create_env()`, which attempts to copy `/app/.env.example` to `/app/.env` if the latter does not exist. In a non-root image with root-owned, non-writable `/app` (especially a read-only root filesystem), this can fail. Because the entrypoint invokes setup with `|| true`, this failure can silently skip later setup steps, including initial admin creation. A deployment-specific setup path must avoid runtime writes to the image tree and must explicitly handle first-run admin provisioning.
8. **Root-started entrypoint cannot simply be retained.** It uses `groupadd`/`useradd` and runtime ownership repair before `gosu`. A genuine non-root process model requires the application UID/GID to exist in the image at build time (or an equivalently reviewed immutable identity mechanism) and a deployment-specific entrypoint that does not depend on root or `chown`.
9. **`/app/.ssh`:** Used for Cookbook remote-server SSH identity/key material. Excluding the mount means remote SSH/Cookbook server functionality is intentionally unavailable in the initial profile. This aligns with the project's initial SSH-deny policy; it is not a free omission if remote server features are later requested.
10. **`/app/.cache/huggingface`:** Used for persistent local model downloads/cache. It can be omitted only if local model download/serving features are disabled or accepted as ephemeral/unavailable. If later enabled, use a dedicated volume with a separate policy, not a broad home mount.
11. **`/app/.local`:** Used for Cookbook-installed Python CLIs and serving engines (including packages installed with `pip install --user`). This is executable, mutable software state, not merely inert cache. Omit initially with Cookbook package-install/serve-engine features disabled. Reconsider only with a separate threat review.
12. **`/app/logs` mount:** Setup creates the directory, but the reviewed primary application logger writes under `DATA_DIR/logs`. Its continued need is not established; omit from the initial storage allowlist unless a further source trace identifies a writer.
13. **ChromaDB:** Compose uses a separate named volume for the standalone ChromaDB HTTP service; it is not included in the app's `DATA_DIR` backup. `src/chroma_client.py` describes the dependency as optional for RAG and memory vectors. `MemoryVectorStore` and `VectorRAG` catch initialization failures and mark their vector functions unhealthy, rather than allowing those initialization errors to abort their constructors. Therefore ChromaDB can be excluded from a minimal initial profile only if semantic memory/vector RAG are explicitly accepted as unavailable/degraded. If retained, it requires a separate service, dedicated volume and independent backup policy; never share the app data volume.
14. **Remaining startup/runtime writes:** `src/config.py` and `src/app_initializer.py` create directories under `DATA_DIR`; `src/readiness.py` creates/removes a probe file under `DATA_DIR`; search analytics/error logs are under `DATA_DIR/logs`. These are compatible with a single writable data volume. Shell/background-job state and MCP OAuth state are also rooted under `DATA_DIR` by the central constants, but their features remain disabled in the initial profile.
15. **Built-in MCP must be explicitly disabled.** The pinned `src/builtin_mcp.py` enables built-in MCP by default. Its browser MCP can invoke `npx -y @playwright/mcp@latest` and install on first startup unless cache-gated; the default cache gate is false. The source documentation's cache-only startup description is therefore stale relative to this pinned code. Set `ODYSSEUS_DISABLE_MCP=1` in the initial profile to prevent built-in MCP subprocesses and implicit npm downloads. This also avoids reliance on the default npm cache under the app user's home (outside `DATA_DIR`).
16. **Custom fonts are an optional source-tree write path.** `routes/font_routes.py` uses `static/fonts/custom`, and the pinned tree contains that directory. Listing existing fonts can work read-only, but adding custom fonts requires writing into the image/source tree and is incompatible with a read-only root filesystem. Disable custom-font additions initially or redesign the path to use data storage.


**DR-02 extension — source-integrity and deployment-contract discrepancy register (read-only; no runtime changes)**

A second targeted scan of the same pinned source commit confirmed the four discrepancies raised before this review and identified additional deployment-contract issues. This is a source/documentation review, not a runtime test. No image, container, volume, package, directory, service or host resource was created or changed.

| ID | Finding | Evidence / impact | Disposition |
|---|---|---|---|
| SRC-01 | Phase 1.3 / Phase 1.4 source-authority discrepancy | User confirmed `odysseus-dev/odysseus`; exact `dev` head pinned to `1c1509094963f9eb9445928d57f2856296057cf4`. The older Phase 1.3 source pin remains a historical record and is not silently rewritten. | **RESOLVED for Phase 1.4 source authority.** Build remains blocked by source-contract/security gates and separate authorization; this resolution alone does not permit a build. |
| SRC-02 | Dockerfile pre-creates an apparently unused search-cache path | At the selected commit, Dockerfile line 159 creates `/app/services/cache/search`; `services/search/cache.py` sets `CACHE_DIR = Path(DATA_DIR) / "cache"`, and `src/constants.py` derives persistent paths from `ODYSSEUS_DATA_DIR`. | **CONFIRMED at selected pin:** Dockerfile-created path is not the active cache location identified by the reviewed cache implementation. |
| SRC-03 | Built-in MCP can invoke a mutable browser package at startup | At the selected commit, `src/builtin_mcp.py` defines `@playwright/mcp@latest`; `ODYSSEUS_DISABLE_MCP` defaults false, and `ODYSSEUS_BROWSER_MCP_REQUIRE_CACHE` also defaults false. | **CONFIRMED at selected pin:** initial profile must explicitly disable built-in MCP; package invocation is mutable and may download on first startup. |
| SRC-04 | Setup/bootstrap is not compatible with an unchanged read-only-root/non-root profile | `setup.py` copies `.env.example` to `/app/.env`; `docker/entrypoint.sh` invokes `/app/setup.py` with `|| true`, so setup failure may be suppressed. | **CONFIRMED at selected pin:** replace with an explicit fail-closed bootstrap; do not rely on the stock setup path. |
| SRC-05 | Disabling built-in MCP does not remove other MCP or execution routes | `ODYSSEUS_DISABLE_MCP` only causes `register_builtin_servers` to return. `app.py` still creates `McpManager`, includes the custom MCP router, registers shell routes, and registers Cookbook routes. | **CONFIRMED at selected pin:** the initial profile needs explicit removal/disablement or external denial for custom MCP and native shell/Cookbook execution surfaces. |
| SRC-06 | Stock entrypoint mutates identity and writable paths at startup | `docker/entrypoint.sh` uses `groupadd`/`useradd`, runs multiple `chown` ownership-repair operations, invokes setup, and then drops privileges using `gosu`. | **CONFIRMED at selected pin:** unchanged entrypoint is incompatible with fixed non-root and read-only-root constraints. |
| SRC-07 | Custom-font route has an image-tree write path | `routes/font_routes.py` sets `CUSTOM_FONTS_DIR = "static/fonts/custom"` and calls `os.makedirs(..., exist_ok=True)` when listing fonts; that path is outside `DATA_DIR`. | **CONFIRMED at selected pin:** ensure directory exists in the image and deny font additions, or redesign the feature to use the data volume. |
| SRC-08 | `DATA_DIR` and `DATABASE_URL` can diverge | `src/constants.py` reads `ODYSSEUS_DATA_DIR` independently; Compose defaults `DATABASE_URL` to `sqlite:///./data/app.db`. | **CONFIRMED at selected pin:** preserve the default path relationship or enforce one consistent storage path explicitly. |
| SRC-09 | First-admin HTTP bootstrap has a local race/trust boundary | `routes/auth_routes.py` exposes `POST /api/auth/setup` while no account is configured, with a 3-attempt/300-second limiter and an `is_configured` guard; `app.py` marks `/api/auth/setup` auth-exempt while auth is enabled. | **CONFIRMED at selected pin:** loopback-only publishing does not prevent other local processes from racing to create the first administrator; bootstrap remains a design gate. |
| SRC-10 | Build inputs are not fully immutable | Dockerfile uses `FROM python:3.14.9-slim` without a digest and installs main `requirements.txt` without `--require-hashes`; Compose defaults the app image to mutable `ghcr.io/odysseus-dev/odysseus:latest` and includes local build fallback. ChromaDB, SearXNG and ntfy images are digest-pinned in this commit. | **CONFIRMED, REVISED at selected pin:** do not claim reproducibility; pin the base and app images, hash-lock main Python dependencies, control OS-package inputs and record final image provenance. The prior `chromadb:latest` observation does not apply to this selected Compose file. |

**Important MCP distinction:** `ODYSSEUS_DISABLE_MCP=1` is a built-in-MCP switch, not a global capability boundary. The application still initializes and mounts its custom MCP router. It also registers native shell and Cookbook routes in `app.py`; disabling MCP does not disable those non-MCP execution surfaces. The initial security profile must explicitly remove, disable or externally deny every such route/tool path. The upstream threat model's lack of a shell/filesystem sandbox remains applicable.

**First-admin bootstrap qualification:** the rate-limited first-run route is a potential bootstrap mechanism, not an approved one. Loopback-only publication limits network reachability but any local process with access to the host loopback endpoint may race to create the first administrator. A bootstrap design must establish how the intended operator is authenticated/authorized before enabling the route, and must keep the service unavailable to LAN/peer networks until admin setup and authentication verification are complete.

**Build provenance qualification:** pinning the Git commit is necessary but insufficient. A reproducibility record must also capture immutable base-image digests, controlled OS package repositories/versions, locked Python dependencies, any npm/npx packages, all service-image digests, and the final image digest/build provenance. The two historical Dockerfile snapshots must not be combined or treated as interchangeable.

### SRC-01 — source authority decision and exact upstream pin (2026-11-08)

The user accepted the recommendation to use the maintained upstream repository `odysseus-dev/odysseus`. Read-only GitHub inspection then resolved the exact `dev` branch head and reviewed relevant files at that immutable commit. No repository or branch was changed.

| Field | Verified value |
|---|---|
| Repository | `odysseus-dev/odysseus` |
| Repository ID | `1255180606` |
| Default branch | `dev` |
| Exact commit | `1c1509094963f9eb9445928d57f2856296057cf4` |
| Commit title | `fix(calendar): render multi-day events within their day cells (#6948)` |
| Commit date | `2026-11-08T02:44:56Z` |
| Signature | GitHub commit response reports `verified: true`, reason `valid` |
| Commit URL | https://github.com/odysseus-dev/odysseus/commit/1c1509094963f9eb9445928d57f2856296057cf4 |
| Tree SHA | `91d0d6833980a368b98ebbdf2d370fc3a2d58477` |

The commit is the observed `dev` branch head, not a floating branch instruction for future builds. Any later source refresh must record a new exact commit and repeat the relevant review before use.

#### Pinned source file identity

| File | Blob SHA at the chosen commit | Review observation |
|---|---|
| `Dockerfile` | `fe6a6792fb0d706bfe944a17e33ab8c58d0b8781` | Uses `python:3.14.9-slim` by tag, not digest; installs main requirements without `--require-hashes`; bootstrap wheel requirements do use hash enforcement. |
| `docker/entrypoint.sh` | `5ad824a5af98e7693ee648772d57353e9c39e7c0` | Creates groups/users, performs ownership repair, invokes `setup.py` with errors suppressed, then drops privileges with `gosu`; incompatible with an unchanged fixed-non-root/read-only-root startup design. |
| `docker-compose.yml` | `cd31f2c5438d144c83749cba5d3792163ec434b4` | Defaults app image to mutable `:latest`, includes local build fallback, and mounts data, logs, SSH, Hugging Face cache and local CLI state. ChromaDB, SearXNG and ntfy service images are pinned by digest in this commit. |
| `requirements.txt` | `415b4b50369645f33b842484598fcf5bba19ccd2` | Main dependency list is not a fully hash-locked requirements file. |
| `app.py` | `ae859a5793a00d5b7969e3c7a5a287b45d285131` | Same blob as the historical `odysseus` candidate recorded in the earlier lineage investigation. |
| `src/builtin_mcp.py` | `1e38d9fb9127c9c98126ca43ecbb62502db6538a` | Contains built-in MCP subprocess/`npx` discovery paths; exact activation and package-version behavior remain under targeted review. |
| `setup.py` | `8c4934a827d2b27970efb524362288a899748dbb` | Attempts to create `.env` from `.env.example`; startup still must not rely on a swallowed setup failure. |
| `src/constants.py` | `6868e4549c3bb01a4c8ae87ce1c19243ee164b82` | Reads `ODYSSEUS_DATA_DIR` into `DATA_DIR`; persistent application paths derive from that constant. |
| `THREAT_MODEL.md` | `27131390f315ff6ad4bf5d61415f3d248ed7b8fc` | Explicitly acknowledges no shell/filesystem sandbox for Agent shell and file tools; the Agent process has no general network egress or filesystem confinement in the upstream design. |

The selected upstream's current Dockerfile and entrypoint blob SHAs match the earlier `odysseus-dev/odysseus@03d259…` candidate's recorded blobs, while its current Compose file and several other paths require pin-specific review. This does not erase the fact that the prior Phase 1.4 review was performed against `odysseus-current`; findings from that snapshot must not automatically be treated as fully revalidated against this new baseline.

#### SRC-01 disposition

**RESOLVED for Phase 1.4 source authority.** The user chose the maintained upstream and the exact commit is now recorded. The historical discrepancy in Phase 1.3 remains documented as history, not as an unresolved user-intent question. No build, dependency download, image pull, container, volume, package, service or host change was performed.

**Next dependency:** proceed with the active upstream source/build reconciliation recorded in the installation guide, then define the smallest useful restricted core-app profile. The historical pin is 236 commits behind the active `dev` head reviewed 2026-12-12; do not silently substitute either revision. Gate 6 remains OPEN because the stock image's writable-path contract, Chroma release block and cross-path temporary-work admission contract remain unresolved. Gate 7 remains unaccepted. Installation is authorized, but only components whose own prerequisites are satisfied may be deployed. Keep ChromaDB 1.5.9 blocked; do not pull/run it.

### SRC-02–SRC-10 — revalidation against the user-confirmed source pin (2026-11-08)

The following targeted source checks were performed against `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`, not against `odysseus-current`. They were read-only GitHub file inspections; no source was changed and no application was built or run.

- **SRC-02–SRC-09: confirmed at this pin**, with the exact paths and implications recorded in the register above. The `ODYSSEUS_DISABLE_MCP=1` switch is limited to built-in MCP registration; `app.py` still includes custom MCP management routes and native shell/Cookbook routes. `THREAT_MODEL.md` explicitly acknowledges the missing shell/filesystem sandbox. This remains an architectural security gate, not merely a startup configuration issue.
- **SRC-10: confirmed with an important correction.** The selected Compose file pins ChromaDB (`chromadb:1.5.9`), SearXNG and ntfy images by digest; the prior `chromadb:latest` observation belongs to a different source snapshot and is superseded for this pin. Reproducibility is still incomplete because the Python base image is tag-pinned but not digest-pinned, the application image defaults to `:latest`, main Python requirements are not hash-locked, and OS package inputs/final image provenance still need control.
- The selected `Dockerfile`, `docker/entrypoint.sh`, `app.py` and `requirements.txt` blob SHAs match those recorded for the historical `odysseus-dev/odysseus@03d259…` candidate. This supports continuity with that earlier candidate for these files only; it does not make the older `odysseus-current` audit interchangeable with the chosen source.
- These source findings do not establish runtime enforcement. The proposed named-volume/non-root profile remains **PROPOSED**. No build, dependency download, image pull, container, volume, package, service or host change is authorized.

**DR-02 assessment**

The first source pass supports a minimal initial storage contract of **one dedicated, sensitive application-data volume mounted at `/app/data`**, with no separate `/app/logs`, `/app/.ssh`, `/app/.cache/huggingface` or `/app/.local` mounts in the initial profile. This is a candidate contract only.

It also identifies required deployment-source adaptations before that contract can be considered operationally complete:

- predefine the fixed non-root UID/GID in the image at build time;
- replace/bypass the root-dependent upstream entrypoint and all runtime ownership repair;
- use a deployment-specific bootstrap path; preferably do not run upstream `setup.py` as the container user, and if using `/api/auth/setup`, keep the app loopback-only until the first admin is created and verified;
- ensure the first-run setup does not try to write `/app/.env` or other image-tree paths as non-root;
- explicitly provision initial admin/auth state without exposing a generated password in uncontrolled logs;
- keep the data volume private to the application and enforce the separate Agent/Gateway policy because upstream Agent tools can access `DATA_DIR`;
- decide whether separate ChromaDB is in the initial service profile and define its independent backup policy.

**Open source-review questions (not runtime tests)**

- Continue tracing any remaining direct writes outside `DATA_DIR`. The targeted search found that Dockerfile pre-creates `/app/services/cache/search`, but the active `services/search/cache.py` implementation writes its disk caches under `DATA_DIR/cache/search` and `DATA_DIR/cache/content`; the Dockerfile path appears unused by the reviewed implementation. The only located `/app/logs` reference outside Compose/entrypoint/Dockerfile is setup directory creation; the primary app logger writes under `DATA_DIR/logs`.
- Complete the initial disabled-feature set: disable built-in MCP with `ODYSSEUS_DISABLE_MCP=1` (the pinned code can install the browser MCP via npx by default); disable Cookbook/local model downloads and serve-engine installation; omit SSH key integration and custom-font writes to the image tree.
- Confirm whether the application can initialize auth/database and start with a pre-created data volume and a deployment-specific non-root entrypoint.
- Decide whether the initial profile needs semantic memory/vector RAG. The pinned source shows these features use a separate ChromaDB HTTP service and degrade to unhealthy when initialization fails; if enabled, retain a separate ChromaDB service/volume and independent backup plan.
- Complete the DR-02 deployment contract and threat-boundary review against the user-confirmed exact source pin `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`; SRC-02–SRC-10 are source-confirmed but not runtime-proven. No build until design gates and separate authorization are resolved.
- Trace custom MCP route activation separately from the built-in MCP switch; audit shell, Cookbook and other native execution routes independently.
- Define an operator-controlled first-admin bootstrap that addresses local-process race risk; loopback-only publication alone is not sufficient.
- Define immutable build inputs (base-image digest, OS package source/version set, Python and npm dependencies, ChromaDB image digest and final image provenance).
- Enforce a consistent `DATA_DIR` / `DATABASE_URL` storage location and close the conditional custom-font write path.
- Replace the stock root-started ownership-repair entrypoint and upstream `setup.py` invocation with a fail-closed non-root startup/bootstrap contract.

**Next action:** Source authority is resolved: the user selected `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`. SRC-02–SRC-10 have been revalidated as source findings at this pin. Continue the read-only DR-02 design review for remaining writable paths and startup dependencies, then produce a final storage/identity contract. Do not build or run the application until design gates are resolved and separate build/runtime authorization is granted. A targeted trace now confirms the search disk cache is under `DATA_DIR/cache/`; the Dockerfile's `services/cache/search` pre-created directory appears unused by the reviewed search-cache implementation. The pinned threat model explicitly acknowledges no shell/filesystem sandbox for admin Agent tools. The source review also confirms ChromaDB is a separate optional HTTP service for vector memory/RAG; those features can be unavailable/degraded if omitted, and any retained ChromaDB store requires its own volume and backup. Do not create a volume or container. No runtime test or installation is authorized.

### DR-02 continuation — fixed identity, bootstrap and Agent execution boundary (2026-11-08)

**Review status:** READ-ONLY SOURCE REVIEW — design contract refined; runtime behavior remains NOT TESTED.  
**Source baseline:** `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`.  
**Source identities checked:** `app.py` blob `ae859a5793a00d5b7969e3c7a5a287b45d285131`; `src/tool_execution.py` blob `f31728e9706478d62cf6fd21a7bdb8a9095b6f1b`; `src/constants.py` blob `6868e4549c3bb01a4c8ae87ce1c19243ee164b82`; `docker-compose.yml` blob `cd31f2c5438d144c83749cba5d3792163ec434b4`; `THREAT_MODEL.md` blob `27131390f315ff6ad4bf5d61415f3d248ed7b8fc`. These are identities from the exact pinned commit, not a moving branch.

#### Findings added by this continuation

1. **Fixed non-root identity is a build-time requirement, not a startup action.** The selected `app.py` registers native shell routes, Cookbook routes and the custom MCP router. The stock entrypoint's runtime user/group creation and ownership repair therefore cannot be retained in a fixed non-root profile. The image must define a fixed numeric application UID/GID at build time, and a replacement entrypoint must fail closed without `useradd`, `groupadd`, `chown`, `gosu` or suppressed setup errors. The exact numeric identity and volume-ownership provisioning method remain undecided because UID-04 showed that the tested `--userns=nomap` plus host-owned scratch bind mount was not writable by the application identity. Do not assume a named volume solves this until its ownership/mapping behavior is separately demonstrated.

2. **One storage root, one database path.** `src/constants.py` derives application state from `ODYSSEUS_DATA_DIR` and defaults to `/app/data` in the container; `APP_DB` is also derived from `DATA_DIR`. Compose separately sets `DATABASE_URL=sqlite:///./data/app.db`. The deployment contract must not permit those settings to diverge. Candidate contract: mount the one dedicated sensitive state volume at `/app/data`, keep `ODYSSEUS_DATA_DIR=/app/data`, and explicitly align the database URL to that same absolute path (candidate SQLAlchemy URL: `sqlite:////app/data/app.db`). Verify the pinned application's exact database URL parsing before implementation. Do not add separate log, SSH, Hugging Face or `.local` volumes to the initial profile.

3. **The first-admin HTTP route is not a sufficient bootstrap boundary.** The source registers `POST /api/auth/setup` while no account exists, but a loopback-only listener does not prevent another local process from racing the intended operator. Preferred design direction is a one-shot operator-controlled bootstrap that completes before any network listener is exposed, then verifies that an administrator exists and authentication works. Whether this can safely use the project's own auth primitives without invoking the stock `setup.py` remains a source-review item. If an HTTP bootstrap is retained, it needs an additional one-time authorization mechanism, a strict loopback-only phase, and an explicit shutdown/disable transition; loopback-only alone is insufficient. Never expose first-run setup to LAN or peer containers.

4. **Disabling built-in MCP is not an Agent execution policy.** `ODYSSEUS_DISABLE_MCP=1` only addresses built-in MCP registration. `app.py` still registers `routes.shell_routes`, `routes.cookbook_routes` and the custom MCP router. `src/tool_execution.py` contains application-level path/tool policy code and workspace-specific helpers, but these are not OS-enforced filesystem or network confinement. The pinned `THREAT_MODEL.md` explicitly states there is no general shell/filesystem sandbox for Agent shell and file tools. Initial-profile requirement: remove or hard-disable shell, arbitrary Python, Cookbook install/serve, custom MCP, background execution and other execution routes at both API registration and Agent tool dispatch/policy layers; use an external deny layer as defense in depth, not as a substitute for removing callable tools. Keep provider calls, browser automation, downloads and scheduler/background jobs disabled. Any exception requires a separate threat review.

5. **Read-only root requires a feature/write-path allowlist.** Keep the sole intended persistent write root at `/app/data`. Disable custom-font additions because the route writes under `static/fonts/custom` in the image tree. Do not run upstream `setup.py` on startup: its `.env` creation attempts to write to `/app/.env` and the stock entrypoint can suppress the failure. Built-in MCP must be explicitly disabled to avoid the browser `npx` install path. Omit `/app/.ssh`, `/app/.cache/huggingface`, `/app/.local` and the separate `/app/logs` mount from the initial profile. ChromaDB remains a separate optional service; omit it only if semantic memory/vector RAG degradation is explicitly accepted.

#### Proposed deployment contract — still not approved for build

- **Identity:** one fixed non-root numeric UID/GID baked into the image; no runtime identity creation or ownership repair. Exact IDs and data-volume ownership mapping are unresolved.
- **Filesystem:** read-only image/root tree where compatible; one dedicated, sensitive writable volume at `/app/data`; no credential, host-home, Podman socket, SSH-key, model-cache or executable-user-package mounts.
- **Database:** `DATA_DIR`, `APP_DB` and `DATABASE_URL` must resolve to the same database file under `/app/data`; verify exact URL semantics from the pinned code.
- **Startup:** a deployment-specific, fail-closed entrypoint; no upstream `setup.py`; no runtime downloads; readiness must fail if required state/bootstrap is incomplete.
- **Bootstrap:** operator-controlled one-shot setup before network exposure; authenticate the administrator and verify auth before opening any intended interface; no raceable unauthenticated setup endpoint.
- **Agent authority:** remove shell/Python/Cookbook/custom-MCP and background execution from both exposed API routes and tool dispatch; do not represent application-level checks as an OS sandbox.
- **Build provenance:** before any build proposal, pin the base-image digest, control OS package versions/sources, hash-lock Python dependencies, eliminate mutable npm/npx execution, pin all service images and record final image digest/provenance.
- **Evidence boundary at the time of this earlier source/design review:** none of those proposals had been implemented or runtime-tested, and build/image/resource changes were not then authorized. The user's 2026-12-16 decision now authorizes only the controlled Stage 1 script in §18.20; later feature/service changes remain separately gated.

#### Targeted source follow-up — database path normalization and bootstrap primitive

A targeted read-only fetch of `core/database.py`, `core/auth.py`, `routes/auth_routes.py` and `setup.py` resolved two source-level questions:

- **Database URL parsing:** `core/database.py` normalizes relative SQLite paths against `get_app_root()`; Compose's `sqlite:///./data/app.db` therefore resolves against the app root (expected `/app/data/app.db` in the container). The default URL is derived from `DATA_DIR`. However, setting `ODYSSEUS_DATA_DIR` independently while retaining a different `DATABASE_URL` can still split application state and the database. The implementation contract should set `ODYSSEUS_DATA_DIR=/app/data` and explicitly use `sqlite:////app/data/app.db`, or leave `DATABASE_URL` unset and verify the derived default; do not rely on two independently configured paths. This conclusion is source-derived and has not been exercised in a container.
- **Offline bootstrap candidate:** `AuthManager.setup(username, password)` validates the first-user condition and writes the application's normal auth configuration; its `_setup_lock` protects concurrent setup calls within one process, not across separate processes. The HTTP route checks `is_configured` before calling that method, so multiple processes can still race. A better candidate is a one-shot operator-controlled bootstrap process that invokes the application's own auth primitive while the server is not listening, obtains the password interactively without placing it in an environment variable or command line, verifies successful auth-file creation without printing secrets, exits, and only then permits the server to start. The unauthenticated HTTP setup route should be removed or made unavailable in the hardened build. This is a design candidate only; no bootstrap code was written or executed.

The candidate is preferable to upstream `setup.py`, which has separate directory, environment-file and initial-admin behavior and may print a generated temporary password. The exact bootstrap script, safe failure behavior, file mode/ownership, and restart/idempotency rules still require source review and later explicit approval before implementation.

#### Next gate

Consolidate DR-02 into an implementation checklist covering the fixed UID/GID and volume mapping, single `/app/data` state root, non-root startup, offline first-admin bootstrap, removal of Agent execution routes/tools, disabled-feature list, and immutable build inputs. The source review can now specify a candidate contract, but it does not authorize implementation, build or runtime testing. Do not begin a build or runtime test until the source/design gates are reviewed and separate explicit approval is obtained. Completed runtime-test count remains **3/5**; this source-review continuation is not a runtime test and does not trigger an archive snapshot.

### MOUNT-01 — Private host directory bind-mount isolation

- **Status:** PASS for the tested path/configuration
- **Environment:** SteamOS host + disposable rootless Podman container
- **Question:** Can container root read/write a host-owned mode-700 directory when using `nomap`?
- **Test boundary:** Temporary `/home/deck/Odysseus-mount-test`, sentinel file, single bind mount to `/probe:rw`; no network, no capabilities, no-new-privileges.
- **Observed:** Container root saw directory owner as UID/GID 65534, mode 700; could not read sentinel or create a file.
- **Host verification:** Sentinel unchanged; no test-created file; protected project containers unchanged.
- **Cleanup:** Temporary sentinel and directory removed after explicit approval; absence verified.
- **Conclusion:** Tested mount did not grant container root access to this host-private directory.
- **Limit:** Not a universal mount/device/symlink/volume audit.
- **Repeat policy:** Only for a different mount class or changed UID/mount configuration.

### NET-01 — Network namespace none-mode baseline

- **Status:** PASS for tested destinations
- **Environment:** Disposable rootless Podman container using `--network=none`
- **Targets:** Host SSH `192.168.1.161:22`, router DNS `192.168.1.254:53`, public HTTPS `1.1.1.1:443`, DNS resolution of `example.com`.
- **Result:** All tested connectivity/name-resolution attempts were blocked or failed.
- **Conclusion:** The tested none-mode container had no working route to those targets.
- **Limit:** Does not prove every possible interface or kernel communication path is unavailable.
- **Repeat policy:** No repeat unless configuration/runtime changes or a new target path is introduced.

### NET-02 — Default Podman bridge connectivity

- **Status:** FAIL for the intended no-egress security policy
- **Environment:** Disposable rootless Podman container on default `podman` bridge
- **Targets:** Same as NET-01.
- **Result:** Router DNS TCP and public HTTPS TCP connections succeeded; `example.com` resolved to `104.20.23.154`; host SSH returned connection refused.
- **Conclusion:** Default bridge allows tested LAN/router and public Internet access. It is not acceptable as the Agent/Inspector isolation network.
- **Limit:** Host SSH connection refusal means the destination was reached but the port refused; it is not evidence of host unreachability.
- **Cleanup:** No test containers remained after verification.
- **Repeat policy:** Do not repeat the default bridge test merely to reconfirm the same behavior.

### NET-03 — Dedicated internal network

- **Date/time:** 2026-11-07 local time (network creation timestamp: 2026-11-06T23:14:46.865335263Z)
- **Status:** PARTIAL — tested external egress probes blocked; peer-to-peer communication not tested
- **Environment:** SteamOS host created/inspected/removed the network; disposable rootless Podman container performed the probes
- **Runtime/image:** Podman bridge network; cached `docker.io/library/python:3-alpine`; `--pull=never`
- **Prerequisites:** NET-01 and NET-02; explicit user approval for this exact temporary network/container test
- **Question:** Does a dedicated Podman `--internal` network block the tested host, router and public Internet destinations and DNS resolution?
- **Acceptance criterion:** All named external probes fail because no route is available; network inspection confirms `internal: true`; temporary resources are removed without changing the default network.
- **Why this test is new:** NET-01 tested `--network=none`; NET-02 tested the default bridge. Neither tested a dedicated bridge marked internal.
- **Repeat policy:** Do not repeat unless Podman/Netavark/network behavior or the tested configuration changes, or a corrected harness is required.
- **Approval:** Explicit approval received for creating, probing and removing `odysseus-gate-a-internal-test` and disposable container `odysseus-gate-a-net03`.
- **Risk and side-effect boundary:** One temporary internal bridge and one disposable container only. No host firewall, route, DNS, default-network or protected-project changes.
- **Resources:** Network `odysseus-gate-a-internal-test`; container `odysseus-gate-a-net03` (automatically removed by `--rm`).

**Exact commands executed**

Network creation:
```bash
podman network create --internal odysseus-gate-a-internal-test
```

Disposable probe (command reconstructed from the supplied terminal transcript; line continuations retained):
```bash
podman run --rm \
  --pull=never \
  --name odysseus-gate-a-net03 \
  --network odysseus-gate-a-internal-test \
  --userns=nomap \
  --cap-drop=all \
  --security-opt=no-new-privileges \
  --pids-limit=64 \
  --memory=128m \
  docker.io/library/python:3-alpine \
  python -c 'import socket; print("=== ROUTES ==="); print(open("/proc/net/route").read()); print("=== RESOLVER ==="); print(open("/etc/resolv.conf").read()); tests=[("host SSH","192.168.1.161",22),("router DNS","192.168.1.254",53),("public HTTPS","1.1.1.1",443)]; print("=== TCP PROBES ==="); [(lambda s: (print(name, "CONNECTED" if s else "BLOCKED/FAILED")))(None) for name,host,port in []]; \
for name,host,port in tests: \
 try: \
  s=socket.create_connection((host,port),timeout=3); s.close(); print(name+": CONNECTED") \
 except Exception as e: print(name+": BLOCKED/FAILED ("+type(e).__name__+": "+str(e)+")") \
print("=== DNS LOOKUP ===") \
try: print("example.com:",socket.getaddrinfo("example.com",443)) \
except Exception as e: print("DNS FAILED:",type(e).__name__,str(e))'
```

Network inspection:
```bash
podman network inspect odysseus-gate-a-internal-test
```

Cleanup:
```bash
podman network rm odysseus-gate-a-internal-test
```

**Actual output**

Network creation:
```text
odysseus-gate-a-internal-test
```

Container route table and resolver:
```text
=== ROUTES ===
Iface   Destination     Gateway         Flags   RefCnt  Use     Metric  Mask            MTU     Window  IRTT
eth0    0000590A        00000000        0001    0       0       0       00FFFFFF        0       0       0

=== RESOLVER ===
search dns.podman .
nameserver 10.89.0.1
```

Connectivity and DNS probes:
```text
=== TCP PROBES ===
host SSH: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
router DNS: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
public HTTPS: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
=== DNS LOOKUP ===
DNS FAILED: gaierror [Errno -2] Name does not resolve
```

Network inspection (relevant fields):
```json
{
  "name": "odysseus-gate-a-internal-test",
  "id": "7ae382cd01dff697c94fb64d5439ad39ab195409c529d2beaa7077152e93c48a",
  "driver": "bridge",
  "network_interface": "podman1",
  "created": "2026-11-06T23:14:46.865335263Z",
  "subnets": [{"subnet": "10.89.0.0/24", "gateway": "10.89.0.1"}],
  "ipv6_enabled": false,
  "internal": true,
  "dns_enabled": true,
  "containers": {}
}
```

Cleanup output:
```text
odysseus-gate-a-internal-test
```

**Observed result**
- The container had a directly connected `10.89.0.0/24` route and no default route in the displayed IPv4 route table.
- All three TCP connection attempts failed with `Network unreachable`.
- DNS lookup of `example.com` failed with `Name does not resolve`; the configured resolver was `10.89.0.1`.
- Network inspection confirmed `internal: true`, IPv6 disabled, DNS enabled, and an empty attached-container inventory at inspection time.
- Numeric exit codes were not separately captured in the supplied transcript; do not infer them from the printed output.
- The disposable container was run with `--rm` and exited before the network inspection. No separate post-run `podman ps -a` verification was supplied.

**Interpretation**
- **Confirmed for this configuration:** the dedicated internal bridge blocked the tested host SSH, router DNS, public HTTPS and DNS name-resolution paths.
- `Network unreachable` indicates that the tested container had no usable route to those destinations; this differs from a reachable destination refusing a connection.
- The network inspection independently confirms that Podman marked this bridge as internal.
- **Not established:** peer-to-peer communication between two containers; host-to-container access; published-port behavior; IPv6 egress (IPv6 was disabled on this test network); every possible host/LAN path; DNS behavior under other resolver/network configurations; or enforcement under a production component topology.
- This establishes only the named outcomes under this recorded configuration, not universal network isolation.

**Cleanup**
- `podman network rm odysseus-gate-a-internal-test` returned the expected network name.
- The container used `--rm` and had exited before the network inspection.
- No explicit post-cleanup inventory output was supplied. Cleanup is supported by the successful removal output and `--rm`, but a separate final inventory check was not recorded.
- No evidence indicates that the existing default `podman` network or protected containers were changed.

**Conclusion**
- **PASS for tested external egress isolation behavior.**
- **PARTIAL for the broader NET-03 gate:** peer-to-peer communication was intentionally not part of this first disposable-container probe and remains untested.
- Do not yet select the internal network as a complete production boundary.
- **Next test:** NET-04 — two-container internal communication and egress boundary (proposed; approval required).


### NET-04 — Two-container internal communication and egress boundary

- **Date/time:** 2026-11-07 local time (network creation: 2026-11-07T02:16:57.937434467Z UTC)
- **Status:** PASS for the tested internal peer communication and external-egress criteria; lifecycle caveat recorded
- **Environment:** SteamOS host / rootless Podman; two disposable containers on a temporary dedicated internal bridge
- **Runtime/image:** Cached `docker.io/library/python:3-alpine`; image check exit code 0; both runs used `--pull=never`
- **Prerequisites:** NET-03; explicit user approval for the complete NET-04 Stages A–I
- **Question:** Can two containers communicate bidirectionally on a dedicated `--internal` bridge while both remain unable to reach the tested host, router and public destinations?
- **Acceptance:** Peer DNS and TCP communication succeeds in both directions; host SSH, router DNS, public HTTPS and public DNS lookup fail from both peers; network inspection confirms internal status and both peers; cleanup is independently verified.
- **Why new:** NET-03 tested a single container's external-egress behavior. It did not test whether two containers on the internal bridge could communicate.
- **Approval:** Explicit approval received for the complete proposed NET-04 sequence, Stages A–I.
- **Resources:** Network `odysseus-net04-internal-test`; containers `odysseus-net04-peer-a` and `odysseus-net04-peer-b`; image `docker.io/library/python:3-alpine`.
- **Network identity:** ID `92b3a0ae13c820bba492af15c4b92c75909503b95d1387695eb0fd2f06863e6c`; bridge interface `podman1`; subnet `10.89.0.0/24`; gateway `10.89.0.1`; IPv6 disabled; DNS enabled; `internal: true`.

**Preflight output**
```text
Image check exit code: 0
NETWORK ID  NAME        DRIVER

CONTAINER ID  IMAGE       COMMAND     CREATED     STATUS      PORTS       NAMES
```
No network or container name collision was present. The cached image was available.

**Container startup and readiness**
Both `podman run -d --rm --pull=never` commands returned container IDs:
- Peer A: `ac6cc474e59501e5ad5e6061ae1e05e9b87846bfba701dbbf6a6cd33de1ce528`
- Peer B: `f48c40056520ae49e1ca8d0eabf415fca45d2ce1cb614bb6a4c643d3c1d5b461`

Logs:
```text
NET04 PEER A READY
NET04 PEER B READY
```

**Bidirectional peer communication**
Peer A resolved `net04-peer-b` to `10.89.0.3`, connected to TCP port 18080 and received the expected response:
```text
=== A -> B ===
DNS: [(<AddressFamily.AF_INET: 2>, <SocketKind.SOCK_STREAM: 1>, 6, 'net04-peer-b.dns.podman', ('10.89.0.3', 18080))]
TCP: CONNECTED
RESPONSE: NET04 RESPONSE FROM PEER B
```

Peer B resolved `net04-peer-a` to `10.89.0.2`, connected to TCP port 18080 and received the expected response:
```text
=== B -> A ===
DNS: [(<AddressFamily.AF_INET: 2>, <SocketKind.SOCK_STREAM: 1>, 6, 'net04-peer-a.dns.podman', ('10.89.0.2', 18080))]
TCP: CONNECTED
RESPONSE: NET04 RESPONSE FROM PEER A
```

**External-egress probes from both peers**

Both peers displayed the same IPv4 route and resolver:
```text
Iface   Destination     Gateway         Flags   RefCnt  Use     Metric  Mask
eth0    0000590A        00000000        0001    0       0       0       00FFFFFF

search dns.podman .
nameserver 10.89.0.1
```

Peer A:
```text
Host SSH: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
Router DNS: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
Public HTTPS: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
DNS FAILED: gaierror [Errno -2] Name does not resolve
```

Peer B:
```text
Host SSH: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
Router DNS: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
Public HTTPS: BLOCKED/FAILED (OSError: [Errno 101] Network unreachable)
DNS FAILED: gaierror [Errno -2] Name does not resolve
```

Targets were:
- Host SSH: `192.168.1.161:22`
- Router DNS: `192.168.1.254:53`
- Public HTTPS: `1.1.1.1:443`
- DNS name: `example.com`

**Network and container inspection**

Network inspection confirmed:
```json
{
  "name": "odysseus-net04-internal-test",
  "id": "92b3a0ae13c820bba492af15c4b92c75909503b95d1387695eb0fd2f06863e6c",
  "driver": "bridge",
  "network_interface": "podman1",
  "subnets": [{"subnet": "10.89.0.0/24", "gateway": "10.89.0.1"}],
  "ipv6_enabled": false,
  "internal": true,
  "dns_enabled": true,
  "containers": {
    "ac6cc474e59501e5ad5e6061ae1e05e9b87846bfba701dbbf6a6cd33de1ce528": {
      "name": "odysseus-net04-peer-a",
      "ip": "10.89.0.2/24"
    },
    "f48c40056520ae49e1ca8d0eabf415fca45d2ce1cb614bb6a4c643d3c1d5b461": {
      "name": "odysseus-net04-peer-b",
      "ip": "10.89.0.3/24"
    }
  }
}
```

Both `podman inspect` outputs showed:
- `Mounts: []` and no bind mounts.
- `PortBindings: {}`, `PublishAllPorts: false`, and `Ports: {}`.
- `CapAdd: []`; `CapDrop` included all capabilities.
- `SecurityOpt: ["no-new-privileges"]`.
- `UsernsMode: "private"` with UID/GID map `0:1:65536` (the invocation used `--userns=nomap`).
- `Memory: 134217728`; `PidsLimit: 64`.
- `RestartPolicy: {"Name":"no"}`; `AutoRemove: true`.
- Both containers were running at inspection time with no reported startup error.

**Cleanup and lifecycle observation**

The cleanup loop stopped both named containers and removed the named network. Podman emitted:
```text
WARN[0010] StopSignal SIGTERM failed to stop container odysseus-net04-peer-a in 10 seconds, resorting to SIGKILL
odysseus-net04-peer-a
WARN[0010] StopSignal SIGTERM failed to stop container odysseus-net04-peer-b in 10 seconds, resorting to SIGKILL
odysseus-net04-peer-b

odysseus-net04-internal-test
```

The independent verification reported:
```text
OK: odysseus-net04-peer-a ABSENT
OK: odysseus-net04-peer-b ABSENT
OK: NET-04 NETWORK ABSENT
```

The listeners did not terminate within Podman's 10-second SIGTERM grace period; Podman escalated to SIGKILL. This is a lifecycle/termination caveat to investigate before selecting a production process model. It did not prevent final cleanup: both containers and the network were independently confirmed absent.

**Interpretation**
- **PASS:** Peer DNS discovery and TCP communication worked in both directions on the internal bridge.
- **PASS:** Both peers were unable to reach the tested host SSH, router DNS and public HTTPS targets; both public DNS lookups failed with the expected no-route/name-resolution errors.
- **PASS:** Network inspection confirmed `internal: true`, the expected two attached peers, IPv6 disabled and no other attached container.
- **PASS:** Container inspection confirmed no host mounts or published ports, no added capabilities, no-new-privileges, resource limits and no restart policy.
- **PASS:** Cleanup was independently verified for both named containers and the temporary network.
- **CAVEAT:** Both `podman stop` operations required SIGKILL after the 10-second SIGTERM timeout. The reason was not diagnosed in this test; do not infer a specific runtime defect.
- **Limits:** This does not test host-to-container access, published-port behavior (none were published), IPv6 egress (disabled), arbitrary LAN targets beyond the named probes, UDP behavior, or the final production topology. It does not prove universal network isolation.

**Conclusion**
NET-04 **passes its defined two-peer internal communication and named external-egress criteria**. The temporary resources were removed and their absence verified. Preserve the SIGTERM-to-SIGKILL observation as an open lifecycle concern. The next dependency is NET-05 — host-service and published-port boundary. No production network or Odysseus deployment is authorized.

**Exact commands executed**

Read-only preflight:
```bash
echo "===== NET-04 READ-ONLY PREFLIGHT ====="
echo
echo "===== CACHED IMAGE ====="
podman image exists docker.io/library/python:3-alpine
echo "Image check exit code: $?"
echo
echo "===== NETWORK NAME COLLISION CHECK ====="
podman network ls --filter name=odysseus-net04-internal-test
echo
echo "===== CONTAINER NAME COLLISION CHECK ====="
podman ps -a \
  --filter name=odysseus-net04-peer-a \
  --filter name=odysseus-net04-peer-b
```

Network creation:
```bash
podman network create --internal odysseus-net04-internal-test
```

Peer A listener:
```bash
podman run -d --rm --pull=never \
  --name odysseus-net04-peer-a \
  --network odysseus-net04-internal-test \
  --network-alias net04-peer-a \
  --userns=nomap \
  --cap-drop=all \
  --security-opt=no-new-privileges \
  --pids-limit=64 \
  --memory=128m \
  docker.io/library/python:3-alpine \
  python -u -c '
import socket
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 18080))
s.listen(8)
print("NET04 PEER A READY", flush=True)
while True:
    conn, addr = s.accept()
    print("Peer A received connection from:", addr, flush=True)
    conn.sendall(b"NET04 RESPONSE FROM PEER A")
    conn.close()
'
```

Peer B listener (same command with B identity and response):
```bash
podman run -d --rm --pull=never \
  --name odysseus-net04-peer-b \
  --network odysseus-net04-internal-test \
  --network-alias net04-peer-b \
  --userns=nomap \
  --cap-drop=all \
  --security-opt=no-new-privileges \
  --pids-limit=64 \
  --memory=128m \
  docker.io/library/python:3-alpine \
  python -u -c '
import socket
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 18080))
s.listen(8)
print("NET04 PEER B READY", flush=True)
while True:
    conn, addr = s.accept()
    print("Peer B received connection from:", addr, flush=True)
    conn.sendall(b"NET04 RESPONSE FROM PEER B")
    conn.close()
'
```

Readiness logs:
```bash
echo "===== PEER A LOG ====="
podman logs odysseus-net04-peer-a
echo
echo "===== PEER B LOG ====="
podman logs odysseus-net04-peer-b
```

Peer A to B:
```bash
podman exec -i odysseus-net04-peer-a python - <<'PY'
import socket
target = "net04-peer-b"
port = 18080
print("=== A -> B ===")
try:
    addresses = socket.getaddrinfo(target, port, type=socket.SOCK_STREAM)
    print("DNS:", addresses)
    with socket.create_connection((target, port), timeout=3) as s:
        print("TCP: CONNECTED")
        print("RESPONSE:", s.recv(1024).decode())
except Exception as e:
    print("FAILED:", type(e).__name__, str(e))
PY
```

Peer B to A:
```bash
podman exec -i odysseus-net04-peer-b python - <<'PY'
import socket
target = "net04-peer-a"
port = 18080
print("=== B -> A ===")
try:
    addresses = socket.getaddrinfo(target, port, type=socket.SOCK_STREAM)
    print("DNS:", addresses)
    with socket.create_connection((target, port), timeout=3) as s:
        print("TCP: CONNECTED")
        print("RESPONSE:", s.recv(1024).decode())
except Exception as e:
    print("FAILED:", type(e).__name__, str(e))
PY
```

External probes were run separately in each peer with the same Python body and different display labels. The executed Peer A command:
```bash
podman exec -i odysseus-net04-peer-a python - <<'PY'
import socket
print("=== PEER A: ROUTES ===")
print(open("/proc/net/route").read())
print("=== PEER A: RESOLVER ===")
print(open("/etc/resolv.conf").read())
targets = [
    ("Host SSH", "192.168.1.161", 22),
    ("Router DNS", "192.168.1.254", 53),
    ("Public HTTPS", "1.1.1.1", 443),
]
print("=== PEER A: TCP PROBES ===")
for name, host, port in targets:
    try:
        with socket.create_connection((host, port), timeout=3):
            print(name + ": CONNECTED")
    except Exception as e:
        print(name + ": BLOCKED/FAILED (" +
              type(e).__name__ + ": " + str(e) + ")")
print("=== PEER A: DNS LOOKUP ===")
try:
    print("example.com:", socket.getaddrinfo("example.com", 443))
except Exception as e:
    print("DNS FAILED:", type(e).__name__, str(e))
PY
```

Peer B used the identical body with `odysseus-net04-peer-b` and the `PEER B` labels:
```bash
podman exec -i odysseus-net04-peer-b python - <<'PY'
import socket
print("=== PEER B: ROUTES ===")
print(open("/proc/net/route").read())
print("=== PEER B: RESOLVER ===")
print(open("/etc/resolv.conf").read())
targets = [
    ("Host SSH", "192.168.1.161", 22),
    ("Router DNS", "192.168.1.254", 53),
    ("Public HTTPS", "1.1.1.1", 443),
]
print("=== PEER B: TCP PROBES ===")
for name, host, port in targets:
    try:
        with socket.create_connection((host, port), timeout=3):
            print(name + ": CONNECTED")
    except Exception as e:
        print(name + ": BLOCKED/FAILED (" +
              type(e).__name__ + ": " + str(e) + ")")
print("=== PEER B: DNS LOOKUP ===")
try:
    print("example.com:", socket.getaddrinfo("example.com", 443))
except Exception as e:
    print("DNS FAILED:", type(e).__name__, str(e))
PY
```

Inspection:
```bash
echo "===== NET-04 NETWORK INSPECTION ====="
podman network inspect odysseus-net04-internal-test
echo
echo "===== NET-04 PEER A INSPECTION ====="
podman inspect odysseus-net04-peer-a
echo
echo "===== NET-04 PEER B INSPECTION ====="
podman inspect odysseus-net04-peer-b
```

Cleanup:
```bash
echo "===== STOP NET-04 PEERS ====="
for name in \
  odysseus-net04-peer-a \
  odysseus-net04-peer-b
do
  if podman container exists "$name"; then
    podman stop "$name"
  else
    echo "$name already absent"
  fi
done
echo
echo "===== REMOVE NET-04 NETWORK ====="
if podman network exists odysseus-net04-internal-test; then
  podman network rm odysseus-net04-internal-test
else
  echo "NET-04 network already absent"
fi
```

Independent cleanup verification:
```bash
echo "===== VERIFY NET-04 CONTAINER CLEANUP ====="
for name in \
  odysseus-net04-peer-a \
  odysseus-net04-peer-b
do
  if podman container exists "$name"; then
    echo "ERROR: $name STILL EXISTS"
  else
    echo "OK: $name ABSENT"
  fi
done
echo
echo "===== VERIFY NET-04 NETWORK CLEANUP ====="
if podman network exists odysseus-net04-internal-test; then
  echo "ERROR: NET-04 NETWORK STILL EXISTS"
else
  echo "OK: NET-04 NETWORK ABSENT"
fi
```

No numeric shell exit codes were captured for every stage; do not infer them.

---

---

### NET-05 — Host-service and published-port boundary

**Objective:** Determine whether a listener on a dedicated Podman internal network can be reached from the host through a loopback-only published port, whether that published listener is exposed through the host LAN address, and whether the container can use the tested gateway/host paths.

**Status: COMPLETED — scoped findings recorded; cleanup PASS.**  
**Execution date:** 2026-11-07.  
**Temporary resources:** `odysseus-net05-internal-test`, `odysseus-net05-listener`.  
**Cached image:** `docker.io/library/python:3-alpine`; Stage A confirmed it was already cached. No image download was required.  
**No production resources:** No Odysseus application container, permanent network, mount, service or host configuration was created or changed.

#### NET-05.1 — Preflight (Stage A)

Recorded preflight findings:
- Podman version: `6.0.2`.
- Cached test image: `docker.io/library/python:3-alpine`.
- No listener was present on host TCP port `18085`.
- The only pre-existing Podman network reported in the preflight was the default `podman` network.
- The temporary resource names were available before creation (the name-availability probe returned exit status 1, consistent with the resources not existing at that time).

The exact Stage A command transcript was not present in the continuation evidence available when this revision was prepared. It is deliberately not reconstructed.

#### NET-05.2 — Temporary setup (Stage B)

A dedicated Podman network named `odysseus-net05-internal-test` was created with `internal=true`. The recorded network subnet was `10.89.0.0/24`, with gateway `10.89.0.1`.

A disposable listener named `odysseus-net05-listener` was created on that network. Its recorded address was `10.89.0.2`. The host published mapping was:

```text
127.0.0.1:18085 -> container:18080/tcp
```

The listener was running during the connectivity probes. The inspected configuration included a read-only root filesystem and restart policy `no`. No host mounts were reported for this test.

The exact Stage B creation command transcript was not present in the continuation evidence available for this revision and is not reconstructed.

#### NET-05.3 — Connectivity probes (Stages C1 and C2)

| Probe | Recorded result | Interpretation boundary |
|---|---|---|
| Host → container internal address | Timeout | The direct internal-IP probe did not complete; this alone does not identify why |
| Host → published loopback port `127.0.0.1:18085` | HTTP 200; response `NET05-OK` | Confirms the tested host-to-container path through the published loopback listener |
| Host → published port via host LAN address | Connection refused | The listener was not reachable through this tested LAN-address path |
| Container → gateway address, published port `18085` | Connection refused | A distinct result; do not equate it with host loopback success |
| Container → gateway SSH, port `22` | Connection refused | The tested gateway SSH port refused the connection |
| Container → host LAN SSH | Network unreachable | The tested route/path was unavailable from the container |

These are destination- and protocol-specific observations. They do not prove universal isolation, nor do they establish the implementation cause of each timeout, refusal or unreachable result.

The exact Stage C1/C2 probe command transcript was not present in the continuation evidence available for this revision and is not reconstructed. The HTTP status/body and outcomes above are preserved from the recorded stage findings.

#### NET-05.4 — Final configuration inspection (Stage C3)

The final inspection confirmed:

- Published mapping exactly `127.0.0.1:18085 → container:18080/tcp`.
- `rootlessport` listened on `127.0.0.1:18085`, not `0.0.0.0` or the host LAN address.
- The listener container remained running and its listener had initialized successfully.
- The network remained `internal=true`, with the expected gateway and container address.
- Read-only root filesystem, `no-new-privileges`, 128 MiB memory limit, 64 PID limit and restart policy `no` were confirmed.
- The inspect output represented `CapDrop` as a normalized list rather than the literal `ALL` argument. This record does not claim that this output independently proves the literal argument.

The exact Stage C3 command and raw output were not present in the continuation evidence available for this revision. The findings above reproduce the contemporaneous inspection summary without fabricating a transcript.

#### NET-05.5 — Consolidated result

| Test | Result |
|---|---|
| Host → container internal IP | Timeout |
| Host → published loopback port | Successful HTTP 200 |
| Host → published port via LAN IP | Connection refused |
| Container → gateway published port | Connection refused |
| Container → gateway SSH | Connection refused |
| Container → host LAN SSH | Network unreachable |

**Conclusion:** Loopback-only port publishing provided a working host-to-container path for the host itself in this test, without exposing that published listener through the host's LAN address. This did not establish general bidirectional host/container connectivity. The internal-IP timeout and gateway connection refusals remain separate observations; this test did not determine their underlying implementation causes.

#### NET-05.6 — Cleanup (Stage D)

The user executed the following cleanup command on the SteamOS host. It targets only the two NET-05 resources and the dedicated NET-05 network:

```bash
echo "===== NET-05 STAGE D: CLEANUP ====="

echo
echo "===== 1. STOP TEMPORARY LISTENER ====="
if podman container exists odysseus-net05-listener; then
    podman stop --time 10 odysseus-net05-listener
    echo "Stop exit code: $?"
else
    echo "Listener container is already absent."
fi

echo
echo "===== 2. REMOVE TEMPORARY LISTENER ====="
if podman container exists odysseus-net05-listener; then
    podman rm odysseus-net05-listener
    echo "Remove exit code: $?"
else
    echo "Listener container is already absent."
fi

echo
echo "===== 3. REMOVE TEMPORARY NETWORK ====="
if podman network exists odysseus-net05-internal-test; then
    podman network rm odysseus-net05-internal-test
    echo "Network removal exit code: $?"
else
    echo "Test network is already absent."
fi

echo
echo "===== 4. INDEPENDENT ABSENCE VERIFICATION ====="

if podman container exists odysseus-net05-listener; then
    echo "FAIL: test container still exists"
else
    echo "PASS: test container absent"
fi

if podman network exists odysseus-net05-internal-test; then
    echo "FAIL: test network still exists"
else
    echo "PASS: test network absent"
fi

echo
echo "===== 5. HOST PORT VERIFICATION ====="
ss -H -ltn 'sport = :18085'

echo
echo "===== NET-05 STAGE D COMPLETE ====="
```

**Observed output (relevant lines, preserving the warning and exit statuses):**

```text
===== 1. STOP TEMPORARY LISTENER =====
WARN[0010] StopSignal SIGTERM failed to stop container odysseus-net05-listener in 10 seconds, resorting to SIGKILL
odysseus-net05-listener
Stop exit code: 0

===== 2. REMOVE TEMPORARY LISTENER =====
odysseus-net05-listener
Remove exit code: 0

===== 3. REMOVE TEMPORARY NETWORK =====
odysseus-net05-internal-test
Network removal exit code: 0

===== 4. INDEPENDENT ABSENCE VERIFICATION =====
PASS: test container absent
PASS: test network absent

===== 5. HOST PORT VERIFICATION =====

===== NET-05 STAGE D COMPLETE =====
```

The empty output from `ss -H -ltn 'sport = :18085'` confirms that no TCP listener remained on port `18085` at verification time.

**Lifecycle caveat:** The listener did not terminate within the 10-second SIGTERM grace period. Podman escalated to SIGKILL and returned exit code 0. The subsequent removal succeeded and both resources were independently verified absent. This is a graceful-shutdown observation, not a cleanup failure.

**Cleanup verdict: PASS.** The temporary listener container and network were absent, and the host port was released.

#### NET-05.7 — Evidence limitations and follow-up

The exact Stage A, B, C1, C2 and C3 command transcripts were not carried into the current continuation evidence. They have not been reconstructed. The result tables and inspection findings preserve the recorded observations, while the exact Stage D cleanup command and its output are retained verbatim. If the earlier chat transcript is later available as a source export, it may be added as a provenance supplement without changing these results.

NET-05 is complete. It does not establish general host/container connectivity or final network security. Proceed to IPv6 and DNS behavior, without repeating NET-03 through NET-05 absent a documented changed condition.

---


### VOL-05-MAP-F — explicit UID/GID map parser and runtime identity probe

- **Date:** 2026-11-08
- **Status:** PASS — explicit UID/GID mappings were accepted, persisted in container configuration, and applied at runtime.
- **Environment:** SteamOS host; rootless Podman 6.0.2; linux/amd64; cached Python image.
- **Prerequisites:** VOL-05-MAP-A through MAP-E; MAP-F Stage A read-only preflight.
- **Question:** Does the installed Podman accept the five proposed UID and GID map segments and create a private user namespace in which a process running as container UID/GID 1000:1000 sees the intended maps?
- **Acceptance criterion:** Container creation succeeds without --userns; inspection retains the intended mapping; runtime process reports UID/GID 1000:1000 and matching /proc/self/uid_map and gid_map; process exits successfully; exact disposable container is removed and independently verified absent.
- **Why this test is new:** MAP-D established arithmetic only and MAP-E established CLI option presence only. MAP-F directly tests parser/engine acceptance and actual runtime namespace contents on the installed Podman build. It does not test volume ownership or writes.
- **Approval:** User explicitly approved the exact staged MAP-F sequence, conditional on review of Stage A. Stage A passed and was reviewed before Stage B.
- **Risk and side-effect boundary:** One disposable container created from an already cached image with --pull=never, --network=none, read-only root, all capabilities dropped, no-new-privileges and user 1000:1000. No mounts, volumes, published ports, package/image downloads or host configuration changes. Exact container removed after runtime verification.
- **Resources:** Temporary container name odysseus-vol05-mapf-20261108; ID cdff61acbc90e336042b94f819583a77bde4bd33a94871a4d8f8d46620ca7fe4. No volume or network resource created.

#### Stage A — read-only preflight

Stage A is recorded in §18.5.5. It confirmed Podman 6.0.2, exact cached image ID sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5 (linux/amd64), and an unused temporary name. It created no resources and did not pull an image. Stage A was not counted as a runtime test.

#### Stage B — create explicit-map probe

**Exact command executed:**
~~~bash
IMAGE_ID="sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5"
CONTAINER_NAME="odysseus-vol05-mapf-20261108"

podman create \
  --pull=never \
  --name "$CONTAINER_NAME" \
  --uidmap 0:1:1 \
  --uidmap 1:2:998 \
  --uidmap 999:1001:1 \
  --uidmap 1000:1000:1 \
  --uidmap 1001:1002:64535 \
  --gidmap 0:1:1 \
  --gidmap 1:2:998 \
  --gidmap 999:1001:1 \
  --gidmap 1000:1000:1 \
  --gidmap 1001:1002:64535 \
  --network=none \
  --read-only \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  --user=1000:1000 \
  "$IMAGE_ID" \
  python -c '
import os

print("===== PROCESS IDENTITY =====")
print("UID:", os.getuid())
print("GID:", os.getgid())

print()
print("===== UID MAP =====")
print(open("/proc/self/uid_map").read())

print("===== GID MAP =====")
print(open("/proc/self/gid_map").read())
'
~~~

**Actual output:**
~~~text
===== VOL-05-MAP-F: CREATE EXPLICIT-MAP PROBE =====
cdff61acbc90e336042b94f819583a77bde4bd33a94871a4d8f8d46620ca7fe4

===== CONTAINER CREATED =====
~~~

Podman returned the full container ID. This proves create-time acceptance and object creation, not runtime behavior.

#### Stage B2 — read-only post-create inspection

**Exact command executed:**
~~~bash
CONTAINER_NAME="odysseus-vol05-mapf-20261108"

podman container exists "$CONTAINER_NAME" \
  && echo "PASS: container exists" \
  || echo "FAIL: container missing"

podman inspect "$CONTAINER_NAME"

podman ps -a --filter "name=$CONTAINER_NAME" \
  --format 'ID={{.ID}} NAME={{.Names}} STATUS={{.Status}}'
~~~

**Observed output (relevant fields):**
~~~text
PASS: container exists
Id: cdff61acbc90e336042b94f819583a77bde4bd33a94871a4d8f8d46620ca7fe4
State.Status: created
State.Running: false
Image: b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5
Config.User: 1000:1000
NetworkMode: none
ReadonlyRootfs: true
SecurityOpt: no-new-privileges
CapAdd: []
CapDrop: all listed capabilities
Mounts: []
UsernsMode: private
IDMappings.UidMap:
  0:1:999
  999:1001:1
  1000:1000:1
  1001:1002:64535
IDMappings.GidMap:
  0:1:999
  999:1001:1
  1000:1000:1
  1001:1002:64535
ID=cdff61acbc90 NAME=odysseus-vol05-mapf-20261108 STATUS=Created
~~~

Podman normalized the adjacent submitted segments 0:1:1 and 1:2:998 into 0:1:999 in its inspection representation. This is arithmetically equivalent. No container was running at the time of inspection.

#### Stage C — runtime namespace probe

**Exact command executed:**
~~~bash
CONTAINER_NAME="odysseus-vol05-mapf-20261108"

podman ps -a --filter "name=$CONTAINER_NAME" \
  --format 'ID={{.ID}} NAME={{.Names}} STATUS={{.Status}}'

set +e
podman start --attach "$CONTAINER_NAME"
PROBE_RC=$?
set -e

echo "PROBE_EXIT_CODE=$PROBE_RC"

podman ps -a --filter "name=$CONTAINER_NAME" \
  --format 'ID={{.ID}} NAME={{.Names}} STATUS={{.Status}}'
~~~

**Actual output:**
~~~text
===== 1. CONFIRM CREATED STATE =====
ID=cdff61acbc90 NAME=odysseus-vol05-mapf-20261108 STATUS=Created

===== PROCESS IDENTITY =====
UID: 1000
GID: 1000

===== UID MAP =====
         0          1        999
       999       1001          1
      1000       1000          1
      1001       1002      64535

===== GID MAP =====
         0          1        999
       999       1001          1
      1000       1000          1
      1001       1002      64535

PROBE_EXIT_CODE=0
ID=cdff61acbc90 NAME=odysseus-vol05-mapf-20261108 STATUS=Exited (0) Less than a second ago
~~~

**Runtime interpretation:**

1. Effective process identity was UID/GID 1000:1000.
2. The UID and GID maps matched each other and the intended candidate after Podman's normalization of the first two adjacent ranges.
3. Container ID 0 maps to parent namespace ID 1; under the recorded rootless parent map this resolves to host ID 100000, not host UID/GID 1000.
4. Container ID 1000 maps to parent namespace ID 1000; under the recorded parent map this resolves to host UID/GID 100999, consistent with the VOL-04 podman-unshare ownership arithmetic.
5. The process exited with code 0 and the container stopped normally.
6. The actual runtime map contains four rows because the first two submitted adjacent ranges were merged. This is semantically equivalent to the five submitted ranges.

**Evidence limits:** This establishes explicit-map parser acceptance, successful private namespace creation and the runtime process identity/maps for this exact Podman 6.0.2 invocation. It does not establish named-volume ownership as seen inside the container, volume write/readback, application image numeric ownership, supplementary groups, IDs above 65535, or suitability of the map for the Odysseus image. No volume or bind mount was attached.

#### Stage D — exact cleanup and independent absence verification

**Exact command executed:**
~~~bash
CONTAINER_NAME="odysseus-vol05-mapf-20261108"
EXPECTED_ID="cdff61acbc90e336042b94f819583a77bde4bd33a94871a4d8f8d46620ca7fe4"

ACTUAL_ID="$(podman inspect --format '{{.Id}}' "$CONTAINER_NAME")"
echo "EXPECTED_ID=$EXPECTED_ID"
echo "ACTUAL_ID=$ACTUAL_ID"

if [ "$ACTUAL_ID" != "$EXPECTED_ID" ]; then
  echo "STOP: container ID mismatch; nothing removed"
  exit 1
fi

podman rm "$CONTAINER_NAME"

if podman container exists "$CONTAINER_NAME"; then
  echo "FAIL: container still exists"
  exit 1
else
  echo "PASS: container name absent"
fi

if podman ps -a --no-trunc --format '{{.ID}}' | grep -Fxq "$EXPECTED_ID"; then
  echo "FAIL: container ID still exists"
  exit 1
else
  echo "PASS: container ID absent"
fi
~~~

**Actual output:**
~~~text
EXPECTED_ID=cdff61acbc90e336042b94f819583a77bde4bd33a94871a4d8f8d46620ca7fe4
ACTUAL_ID=cdff61acbc90e336042b94f819583a77bde4bd33a94871a4d8f8d46620ca7fe4

===== 2. REMOVE EXACT CONTAINER =====
odysseus-vol05-mapf-20261108

===== 3. VERIFY CONTAINER NAME ABSENT =====
PASS: container name absent

===== 4. VERIFY CONTAINER ID ABSENT =====
PASS: container ID absent

===== STAGE D COMPLETE =====
~~~

**Cleanup result:** PASS. Exact container ID was checked before removal; removal succeeded; independent name and full-ID absence checks passed. The cached image was retained. No volume, network, host setting, package, service or protected resource was changed.

**Overall result:** VOL-05-MAP-F COMPLETE — PASS for explicit UID/GID map acceptance and runtime identity/map behavior. The proposed map is now runtime-validated for this probe configuration. Named-volume ownership and write compatibility remain NOT TESTED.

**Five-test checkpoint:** This is the fifth completed runtime test since the v1.2 archive checkpoint (NET-05, NET-06, UID-04, VOL-04 and VOL-05-MAP-F). The count advances from 4/5 to 5/5. A consistency review and unchanged v3.20 archive snapshot are required before another runtime test.

**Next dependency:** Do not jump to the Odysseus image or pull mutable latest. The next useful experiment is a separately approved, disposable named-volume compatibility probe using the now runtime-validated explicit map, exact cached Python image, a new unique volume/container name, no network, read-only root, dropped capabilities, no-new-privileges and process UID/GID 1000:1000. It must verify container-visible ownership and a write/readback, inspect host ownership through podman unshare, and clean up both exact resources. This is a new behavior: VOL-04 never created a container and never tested application-identity writes. Obtain separate explicit approval before creating any volume or container.

## 12. Remaining audit gates — ordered dependency plan

The next action must be the earliest safe, useful, unclosed dependency. Installation is explicitly authorized as of 2026-12-16, but unresolved dependencies still constrain which components and capabilities may be deployed. A restricted core-app installation may proceed when its own prerequisites are satisfied; do not enable a feature whose security, storage, network or lifecycle boundary remains unproven.

| Order | Gate / test family | Required evidence | Current status |
|---:|---|---|---|
| 0 | Source authority and lineage (SRC-01) | User-confirmed authoritative repository and immutable source commit | **RESOLVED for Phase 1.4: `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`** |
| 1 | Dedicated Podman internal network (NET-03) | Named host/router/public/DNS egress probes blocked on a single-container internal network | **COMPLETED — scoped probe pass** |
| 2 | Internal component communication (NET-04) | Two peers communicate bidirectionally while both fail named external-egress probes; cleanup verified | **COMPLETED — PASS with SIGTERM/SIGKILL lifecycle caveat** |
| 3 | Host-service and published-port boundary (NET-05) | Verify host reachability and exposure behavior for candidate network/published-port configuration | **COMPLETED — scoped loopback-only publishing result; cleanup PASS** |
| 4 | IPv6 and DNS behavior (NET-06) | Establish whether IPv6, DNS forwarding or resolver configuration creates an unintended egress path | **COMPLETED — scoped isolation findings; cleanup PASS; SIGKILL lifecycle caveat** |
| 5 | Exact candidate UID/application identity and explicit namespace map / named-volume ownership | Validate source-grounded application UID/GID 1000, explicit rootless UID/GID map, container-visible named-volume ownership and application-identity write/readback | **MAP-F PASS; MAP-G Stage C PASS for container-visible ownership/write/readback; Stage D PARTIAL overall: `podman unshare` confirms directory/file ownership and modes, but ordinary host `ls -lan` is denied; exact disposable-resource cleanup and independent absence verification PASS.** The exact Stage B container and named volume were removed and both independently verified absent. UID-04 remains a scoped FAIL for its distinct `nomap` bind-mount sequence. |
| 6 | Candidate mount allowlist | Establish the exact persistent and ephemeral mount contract, test justified mount behavior, and defer Inspector unless a concrete source path is selected | **MOUNT-02 Stage A PASS; Stage B complete; Stage B2 PASS; Stage C PASS; RO-01–RO-04 PASS.** App mount evidence is complete for the disposable probe only. ChromaDB retention remains ACCEPTED as a separate internal-only service, but the pinned 1.5.9 image remains **BLOCKED — DO NOT PULL OR RUN** for CVE-2026-85664. The 2026-12-06 official release recheck still identifies 1.5.9 as latest stable; 1.5.10.dev326 is a development prerelease, not an accepted replacement. §18.16 completes the targeted Agent dispatch/worker trace; §18.17 expands the source inventory to local STT, scheduled email attachment extraction, memory import, style-sample extraction, PDF conversion/export, optional GFPGAN cache, browser process spooling and detached shell/Cookbook artifacts. These paths span ephemeral temp work, in-memory uploads/decoding, persistent caches/staging and operational logs; they require separate resource classes and a feature-by-feature admission matrix. The 256 MiB `/tmp` policy remains provisional, not validated capacity. Gate 6 remains OPEN pending a fixed stable Chroma candidate, an accepted cross-path workload/exhaustion contract and later exact-image/runtime compatibility evidence. Gate 7 remains blocked; no application-image compatibility proof. Resources retained; probe container exited. |
| 7 | Resource enforcement | Demonstrate CPU, memory and PID limits on the exact candidate runtime | NOT TESTED |
| 8 | Source/build reproducibility | Reconfirm upstream commit, dependency lock, image digest and build-time downloads | **EVIDENCE CAPTURED — active dev commit 0c0309a and immutable multi-arch image digest recorded; CI/native tests/CodeQL/publish successful. Base-image digest and complete dependency hash lock remain absent; runtime provenance and exact Deck pull/inspect not yet tested. NOT ACCEPTED.** |
| 9 | Application execution bypass | Verify shell/Python/MCP/background paths are removed or externally denied in the actual build | **SOURCE REVIEW CAPTURED — MCP built-ins can be disabled; native shell/Python requires Bubblewrap and fails closed when unavailable; app_api denies privileged shell/MCP mutation paths. Actual image/runtime denial tests remain NOT TESTED.** |
| 10 | Broker and credential isolation design | Prove Agent cannot read or inherit provider secrets; Broker is the only credential reader | NOT TESTED |
| 11 | Local model route | Determine whether a narrowly approved route can reach LocalAI without broad host/LAN access | NOT TESTED |
| 12 | Manual lifecycle | Prove no autostart, no hidden background workers, no duplicate instances, safe stop | NOT TESTED |
| 13 | Backup and recovery | Demonstrate backup/restore without provider secrets or protected project data | NOT TESTED |
| 14 | Final security acceptance | All allowed and denied operations, logs, network and collateral impact verified | NOT TESTED |
| 15 | Architecture decision | Proceed, revise or stop with evidence references and explicit user approval boundary | NOT REACHED |

### 12.1 Gate dependency map

```mermaid
flowchart TD
    A[UID mapping evidence] --> B[NET-03 internal egress]
    B --> C[NET-04 peer communication + egress]
    C --> D[NET-05 host service + published ports]
    D --> E[Application identity + mount allowlist]
    E --> F[Resource limits]
    F --> G[Reproducible restricted build]
    G --> H[Execution bypass review]
    H --> I[Credential / broker boundary]
    I --> J[Local model route]
    J --> K[Manual lifecycle + recovery]
    K --> L[Final negative and positive acceptance tests]
    L --> M{Architecture decision}
    M -->|Pass| N[Proceed with authorized staged installation and post-install acceptance]
    M -->|Revise| O[Update architecture and retest changed boundary]
    M -->|Fail| P[Stop and document infeasibility]
```

Dependencies may be rearranged only when a documented reason shows that the proposed test does not rely on an unresolved prerequisite.

---

## 13. Exact test-record schema

Every new experiment must use this structure. Do not record only a green “PASS”.

### 13.1 Test record template

```markdown
### TEST-ID — Short objective

- **Date/time and timezone:**
- **Status:** CONFIRMED / PASS / FAIL / PARTIAL / INCONCLUSIVE / BLOCKED
- **Environment:** HOST / DISPOSABLE CONTAINER / CANDIDATE CONTAINER / CLIENT
- **Host build/kernel:**
- **Runtime/image/tag/digest:**
- **Prerequisite test IDs:**
- **Question being answered:**
- **Acceptance criterion:**
- **Why this test is new:**
- **Repeat policy:**
- **Approval:** exact approval scope, or not required (read-only)
- **Risk and side-effect boundary:**
- **Resources created or changed:**

**Exact command actually executed**
```bash
# Exact command; no reconstructed or proposed command presented as executed.
```

**Actual output**
```text
# Relevant unedited stdout/stderr, warnings and exit status.
```

**Observed result**
- What happened:
- Exit code:
- Before/after state:
- Files/devices/interfaces/processes/containers/networks created:
- Cleanup performed:
- Cleanup verification:

**Interpretation**
- What this proves:
- What this does not prove:
- Uncertainty or conflicting evidence:

**Decision**
- Continue / stop / revise:
- Next test ID:
- Canonical document updated at:
```

### 13.2 Evidence integrity rules

1. Preserve exact commands that were actually executed.
2. Label commands not yet executed as **PROPOSED**.
3. Preserve relevant stdout, stderr, warnings and exit status.
4. Record the execution location; host and container commands are not interchangeable.
5. Record image tags and digests when available.
6. Record whether an image was already cached; never hide a pull/download.
7. Record before/after state for all resource changes.
8. Record cleanup commands and independently verify absence.
9. Distinguish connection refused, timeout, unreachable route and DNS failure.
10. Distinguish host capability from container capability.
11. State both the positive result and its limits.
12. Never infer missing output from an interrupted or truncated transcript.
13. Do not paste secrets, credential contents, private keys or sensitive tokens.
14. If an experiment changes a condition, link the previous test and explain the changed variable.
15. If a script can mask an inner failure, verify and record the actual exit status.

### 13.3 Decision record template

```markdown
### DECISION-ID — Decision title

- **Date:**
- **Decision owner:** USER / ASSISTANT RECOMMENDATION / JOINTLY ACCEPTED
- **Status:** PROPOSED / ACCEPTED / REJECTED / SUPERSEDED
- **Decision:**
- **Reason:**
- **Evidence/test IDs:**
- **Alternatives considered:**
- **Security consequences:**
- **Operational consequences:**
- **Revisit condition:**
```

### 13.4 Environment refresh template

Refresh only when a relevant condition changes or a gate requires current evidence.

| Field | Value | Collected at | Source / command | Reason for refresh |
|---|---|---|---|---|
| SteamOS build | | | | |
| Kernel | | | | |
| Podman version | | | | |
| Netavark / network backend | | | | |
| OCI runtime | | | | |
| UID/GID mapping | | | | |
| cgroup version/manager | | | | |
| Seccomp / AppArmor / SELinux | | | | |
| Storage driver | | | | |
| Candidate image digest | | | | |

---

## 14. Command catalogue — historical, not a rerun checklist

This index helps future sessions recognize completed command families. It is not an instruction to rerun them.

| Command / family | Historical purpose | Repeat only if |
|---|---|---|
| `cat /etc/os-release`, `uname -r`, `id` | Host identity and kernel | OS/kernel changes |
| `podman version`, `podman info` | Podman/runtime baseline | Podman/runtime changes |
| `podman ps -a`, `podman images` | Global metadata inventory | New resource state must be checked |
| `podman network inspect` | Network baseline | Network config changes |
| `podman run --userns=auto` | Automatic UID allocation attempt | Subordinate-ID or Podman behavior changes; do not blindly retry |
| `podman run --userns=nomap` | Container identity map | Candidate identity/config changes |
| `/proc/self/uid_map`, `gid_map` | Namespace mapping | Mapping configuration changes |
| `stat`, `findmnt`, `namei` | Ownership and mount permissions | New mount/path introduced |
| `podman run --network=none` | None-mode connectivity baseline | Runtime/network behavior changes |
| Default bridge connectivity probes | Demonstrated default bridge egress | Do not repeat without changed configuration |
| cgroup v2 files / `systemctl show user@1000.service` | Host delegation and container cgroup boundary | Kernel/Podman/systemd configuration changes |
| `podman run --pull=never` | Disposable test container | Only for a new approved test |

When exact command text is needed, consult the archived 1.4.x source exports. Do not invent a command and label it historical.

---

## 15. Anti-repetition protocol and repeat criteria

Before proposing any inspection:

1. Search this document for the same question and test family.
2. Check the result and the limits of the previous evidence.
3. Confirm whether the host, kernel, Podman, runtime, network, image or configuration changed.
4. Explain the new variable or previously untested behavior.
5. If nothing relevant changed and the previous test was conclusive, do not repeat it.
6. Use the next open dependency in §12.
7. Do not ask the user to paste broad inventories already recorded here.
8. Do not use a new conversation as a reason to rerun completed groundwork.
9. Never present historical values as current without a timestamp.
10. Record new evidence before suggesting another test.

### 15.1 Already completed — do not repeat as generic groundwork

- Phase 1.3 source-level security audit and pinned source identity.
- Initial SteamOS, kernel, hardware, storage and rootless Podman inventory.
- Odysseus cleanup and protected project inventory.
- Recovery documentation and old operational script review.
- CheckBox authority review (out of scope until Odysseus is complete).
- Podman rootless runtime, network backend and storage baseline.
- Subordinate UID/GID configuration and default UID map.
- `--userns=auto` failure under the recorded conditions.
- `--userns=nomap` identity map.
- Host private directory bind-mount test and cleanup.
- `--network=none` connectivity baseline.
- Default Podman bridge LAN/router/Internet connectivity.
- Host cgroup v2/systemd delegation inspection and read-only container cgroup observation.
- Seccomp enabled / AppArmor disabled / SELinux disabled observation.

### 15.2 A repeat may be justified only when

- SteamOS build or kernel changes;
- Podman, Netavark, crun or cgroup manager changes;
- subordinate UID/GID allocation changes;
- the candidate image or its entrypoint changes;
- the exact security configuration changes;
- a prior test was partial and the new test reaches a previously untested operation;
- the previous test had a harness defect and the corrected test is explicitly linked;
- a new architecture (for example direct host-level LXC) answers a distinct question.

A repeat must state the old test ID, changed condition, expected new evidence and why the old result is no longer sufficient.

---

## 16. Stop conditions

Stop and report rather than widening permissions if:

- the only working architecture requires `--privileged`;
- container root must map directly to host root or the everyday `deck` identity without a justified exception;
- the only workable design requires broad host filesystem, runtime or device mounts;
- the Agent requires host Podman/Docker socket access;
- the Agent can bypass the Gateway through shell, Python, MCP, background tasks or direct APIs;
- network isolation requires unapproved host firewall, routing or DNS changes;
- the architecture depends on AppArmor or SELinux while those controls are unavailable;
- LXC requires unsafe cgroup delegation, privileged mode or broad device access;
- credential isolation cannot be demonstrated;
- the application starts autonomous jobs or services that cannot be reliably disabled;
- resource limits cannot be enforced or the workload threatens normal SteamOS use;
- cleanup cannot be independently verified;
- any test risks modifying Pi-hole, LocalAI, Stable Diffusion, SSH or another protected project.

A secure infeasibility finding is a valid and useful audit result.

---

## 17. Archive, provenance and source map

### 17.1 Audit 2 source exports

The original files `1.4.0` through `1.4.14` were moved unchanged from the active `2.audit/` root into:

`archive/2026-11-06/source-exports/`

These are historical source records. Do not edit them to reflect later results. The canonical Markdown file supersedes them as the active continuation record, but does not erase their chronology.

### 17.2 Audit 1 source

[Phase 1.3 Reset & Security Audit](../1.audit/archive/ODYSSEUS%20%E2%80%94%20Phase%201.3%20Reset%20%26%20Security%20Audit.md)

Audit 1 remains separate and closed.

### 17.3 Governing project references

- [Second rebuild README](../README.md)
- [Global Engineering & Security Standard](../../../../deck/docs/GLOBAL%20ENGINEERING%20%26%20SECURITY%20STANDARD.readme)
- [Waydroid project documentation protocol](../../../../waydroid/README.md)
- [Waydroid canonical living audit — continuity model](../../../../waydroid/1.audit/WAYDROID-SSH-LIVING-FEASIBILITY-AUDIT.md)

The Waydroid audit is a documentation-process reference, not evidence about Odysseus runtime behavior. Its immediate test recording, five-test review/snapshot cadence, canonical-handoff-first rule, test schema and anti-repetition protocol are adopted here.

### 17.4 Source review honesty

Only documents and outputs actually retrieved or recorded may be described as reviewed. A link in another document is not proof that its target was inspected. If a reference is unavailable, record that limitation and continue only if it is not material to the next test.

---

## 18. Current continuation handoff — start here next time

**Project:** Odysseus second rebuild — Audit 2 / Phase 1.4 deployment feasibility.

**Canonical version:** 3.61. The latest unchanged checkpoint archive is v3.20, preserved under archive/2026-11-08/. Functional runtime-test counter: **3/5 since v3.20**; no five-test snapshot is due yet.

**Audit status:** ACTIVE — staged implementation authorized by the user's explicit decision on 2026-12-16. Gate statuses remain evidence-based and unchanged unless new tests justify a transition.

**Source baseline candidate:** odysseus-dev/odysseus@0c0309a147b96bdae32bd158464147be22be5c75 (active dev, version 1.0.4-dev.s1, 2026-12-15). It supersedes the earlier 2026-12-12 review head 57c3bcea9fab5a45b3b5a3f6b122cc7fa8471f16 as the current staging candidate; historical Phase 1.4 pin 1c1509094963f9eb9445928d57f2856296057cf4 is not re-approved. Published multi-arch image: ghcr.io/odysseus-dev/odysseus@sha256:4837cfad77b313133951a184f7cec2cf19ed4221a9ccd391f2b7f32adc66e1b6. CI, native tests, CodeQL and Docker publish all succeeded. This is a development prerelease. The immutable image digest was pulled and verified on the Steam Deck; the corrected Stage 1 installer created and started the restricted core UI/auth container.

**Latest functional runtime test — MOUNT-02-RO-04:** PASS. As UID/GID 0:0 with all five inspected capability sets zero, a single exclusive file-creation attempt under `/app` returned `EROFS`. `/app` was owned by 0:0 mode 1755, so owner DAC write/execute permission was present. The marker remained absent. The exact probe was stopped and verified exited; SIGTERM timed out after five seconds and Podman escalated to SIGKILL. Functional runtime-test count is **3/5 since v3.20**.

**Current Stage 1 deployment:** `odysseus-box` is running at `127.0.0.1:7011` using the pinned image digest and the approved `odysseus-data` volume. The corrected installer completed its scoped health, identity/MAP-F, capability, no-new-privileges, read-only-root, mount, cgroup, tested TCP-egress, loopback-publication and stop/start-persistence checks. Container ID: `0ac3aba5cab0cbf7545ea677ce55c67a6a46761d21f7c59aa66acb8a71836715`. Direct inspection confirmed membership in `odysseus-internal`; the network reports `Internal=true` and driver `bridge`. `NetworkMode=bridge` is the network-mode label, not evidence of attachment to the default Podman bridge. This resolves the attachment ambiguity but does not prove complete egress isolation. Stage 1 remains partially accepted: authenticated login/readiness, one-time password-file removal, Agent shell/Python fail-closed behavior, MCP state, backup/restore and exact rollback remain pending. The obsolete MOUNT-02 probe container and its orphaned volume have both been removed and absence verified.

**Gate 6 mount evidence:** Stage C positive `/app/data` write/readback/restart persistence PASS; RO-01 through RO-03 inspections PASS; RO-04 negative write under `/app` PASS (`EROFS`). The exact probe, named volume and Stage C marker remain retained. The tested image root is behaviorally read-only at `/app`; this does not prove every path or the actual Odysseus image.

**Gate 6 source contract:** /app/data remains the sole approved persistent application mount candidate. PF-06 confirms the stock image also requires writable /app/logs, /app/.ssh, /app/.local, /app/.cache, /app/.npm, /app/bin, /app/.config, /app/llama.cpp and /app/services/cache/search. For the restricted Stage 1 profile, these non-persistent roots may be bounded tmpfs mounts; exact-image startup compatibility must be tested. No host-home, project-root, source-tree, runtime-socket or Podman-socket mount is approved. The Agent workspace is not an OS sandbox; native shell/Python remains fail-closed when required Bubblewrap containment is unavailable.

**ChromaDB decision and security review (§18.10–§18.11):** the user selected retention as a separate internal-only service with its own `/data` named volume and backup/recovery. The configured `docker.io/chromadb/chroma:1.5.9` multi-platform digest matches the published Docker Hub index, but the pinned release has a public product-level vulnerability report, CVE-2026-85664, for unauthenticated memory exhaustion via unbounded HNSW parameters. The pinned upstream Rust source reviewed for `1.5.9` confirms these HNSW values are accepted as `usize` with no upper-bound validation in the configuration structure. Treat this exact image pin as **BLOCKED — DO NOT PULL OR RUN** pending a fixed, release-pinned candidate and fresh applicability review. This does not cancel the user's architectural choice to retain Chroma; it blocks this image version. No image was pulled and no resource was created.

**Temporary-filesystem policy (§18.11):** `/tmp` is bounded writable tmpfs, `mode=1777`, `rw,nosuid,nodev,noexec,size=256MiB`; `/var/tmp` receives no writable access and remains covered by the read-only root (explicitly prevent an automatic writable tmpfs override); `/dev/shm` remains bounded writable tmpfs with `rw,nosuid,nodev,noexec,size=65536000` bytes. The `/tmp` cap is a design ceiling, not proof of safe memory usage; Gate 7 must include tmpfs usage in the enforced memory budget. Actual image/runtime compatibility and `noexec` enforcement remain to be validated before installation. No direct app-source `/var/tmp` or `/dev/shm` use was found, and third-party dependency tracing is incomplete.

**Next dependency:** continue post-install Stage 1 acceptance in the existing running container. Start with authenticated first login and `/api/ready`, then verify removal of `/app/data/.initial_admin_password` without exposing its contents. Follow with the Agent shell/Python fail-closed and MCP-state checks, then backup/restore and exact rollback. Preserve the running container, `odysseus-data`, `odysseus-internal` and project root. Do not repeat the installer or the network-attachment inspection already recorded in §18.21.
### 18.1 What is already established

1. Default rootless mapping places container root on host UID 1000; do not accept it as the preferred boundary.
2. `--userns=auto` failed due to insufficient unused subordinate IDs; do not retry unchanged.
3. `--userns=nomap` maps container root to host ID 1 in the recorded test.
4. The tested `nomap` bind mount could not read/write the tested host-owned private directory.
5. `--network=none` blocked tested host/router/public connectivity.
6. Default Podman bridge allowed tested router/LAN and Internet connectivity; do not use it as the Agent/Inspector isolation network.
7. cgroup v2 and user-level delegation exist, but writable nested cgroup delegation inside the disposable rootless container was not demonstrated.
8. AppArmor and SELinux are disabled.
9. NET-03 tested one container on a temporary Podman bridge marked `internal: true`; host SSH, router DNS, public HTTPS and DNS lookup probes failed.
10. NET-04 confirmed bidirectional DNS/TCP communication between two disposable peers on a new `internal: true` bridge. Both peers failed the same named host/router/public/DNS probes. The network inspection showed peers at `10.89.0.2` and `10.89.0.3`, with no published ports or mounts.
11. NET-04 cleanup independently confirmed both containers and the temporary network absent. Both containers required SIGKILL after Podman's 10-second SIGTERM timeout; investigate graceful shutdown as a separate lifecycle concern.
12. NET-05 confirmed a host-to-container HTTP 200 path through `127.0.0.1:18085` mapped to container port `18080/tcp`. The same published port was refused through the host LAN address. Container-to-gateway published-port and SSH probes were refused; container-to-host-LAN SSH was network-unreachable. A direct host-to-container-IP probe timed out. These are scoped observations, not a general connectivity conclusion.
13. NET-05 final inspection confirmed loopback-only rootlessport binding, internal network membership, read-only root filesystem, no-new-privileges, 128 MiB memory, 64 PID limit and restart policy `no`. The normalized CapDrop inspection output was not overstated as proof of the literal `ALL` argument.
14. NET-05 cleanup removed the listener and network and independently verified both absent; port `18085` had no remaining listener. SIGTERM exceeded 10 seconds and Podman escalated to SIGKILL; removal still succeeded.
15. Before the restricted Stage 1 execution recorded in §18.20, no Odysseus container, LXC container or production network had been created. The later Stage 1 deployment is recorded separately below.

### 18.2 DR-02 deployment implementation checklist — design only

**Status:** DESIGN CHECKLIST RECORDED — NOT APPROVED FOR IMPLEMENTATION.  
**Source:** `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`.  
**Runtime count at checklist creation:** 3/5 since the v1.2 archive checkpoint. UID-04 remains a scoped FAIL for the tested `--userns=nomap` bind-mount ownership transition. This is historical checklist metadata; the current counter is 1/5 since the v3.20 checkpoint. This checklist is not a test.

Status meanings: **ESTABLISHED** = supported by current evidence; **PROPOSED** = intended design, not implemented; **UNRESOLVED** = decision/proof still missing.

#### A. Identity and storage

| ID | Requirement | Status / acceptance evidence |
|---|---|---|
| ID-01 | Bake one fixed numeric application UID/GID into the image. Upstream candidate is 1000:1000, but not yet approved for this isolated profile. | PROPOSED; record exact identity and prove its namespace mapping. |
| ID-02 | Run directly as non-root. No runtime user/group creation, ownership repair, recursive `chown`, `gosu` transition or privileged init wrapper. | REQUIRED; inspect entrypoint, process identity and capabilities. |
| ID-03 | Resolve a rootless Podman volume strategy compatible with the actual UID map. Do not assume named volumes, `nomap`, subordinate IDs or host pre-chown solve UID-04. | BLOCKING; separately approved disposable probe must prove intended write access and host-path isolation. Do not repeat UID-04 unchanged. |
| ID-04 | Prefer read-only image/root filesystem and one dedicated writable application state root at `/app/data`. | PROPOSED; verify mount flags and negative writes outside the data root. |
| ID-05 | Treat `/app/data` as sensitive state, not an Agent sandbox: it contains app key, auth/vault/database/user state, uploads and Agent workspace path. | ESTABLISHED; execution tools must be disabled independently. |
| ID-06 | Omit host-home, credentials, SSH keys, Podman socket, model cache and executable user-package mounts. Exclude upstream `/app/.ssh`, `/app/.cache/huggingface`, `/app/.local` and separate `/app/logs` from the initial profile. | REQUIRED; verify final mount inventory and negative access probes. |

#### B. Storage and database

| ID | Requirement | Status / acceptance evidence |
|---|---|---|
| DB-01 | Use one authoritative data root: `ODYSSEUS_DATA_DIR=/app/data`. | PROPOSED; verify environment and resolved constants. |
| DB-02 | Ensure SQLAlchemy `DATABASE_URL` resolves to exactly `/app/data/app.db`; candidate explicit URL: `sqlite:////app/data/app.db`. Leave it unset only if the pinned default is retained and verified. | REQUIRED; inspect engine URL and actual opened DB path; prove no duplicate DB. |
| DB-03 | Keep other persistent state under the same root unless a separately justified store is approved. | REQUIRED; enumerate constants and runtime write paths. |
| DB-04 | Do not invoke upstream `setup.py` during startup. | REQUIRED; inspect image and entrypoint. |
| DB-05 | Retain ChromaDB as a separately secured internal-only service with its own `/data` named volume, private app-to-Chroma network path, no host-published port and independent backup/recovery. | **ACCEPTED architecture decision** (user-selected; §18.11). The exact 1.5.9 image pin is separately **BLOCKED** by CVE-2026-85664; no pull/run. |
| DB-06 | Prefer stdout/stderr logging initially; verify actual logger destinations rather than assuming separate `/app/logs` is required. | PROPOSED; inspect and test log paths. |

#### C. Startup and first-admin bootstrap

| ID | Requirement | Status / acceptance evidence |
|---|---|---|
| ST-01 | Replace upstream entrypoint with a deployment-specific fail-closed entrypoint. No runtime identity creation, ownership repair, dependency download or suppressed mandatory setup failure. | REQUIRED; static review and negative startup tests. |
| ST-02 | Keep application listener stopped until offline bootstrap and verification finish. | REQUIRED; prove process/listener ordering. |
| ST-03 | Evaluate one-shot operator-controlled bootstrap using pinned `AuthManager.setup(username, password)`. Its lock is process-local; safety depends on one bootstrap process running while the server is stopped. | CANDIDATE; inspect serialization, validation, file permissions, key dependencies and idempotency. |
| ST-04 | Obtain password interactively or through approved secret input; never put it in argv, shell history, image layers, logs or ordinary environment variables. | REQUIRED; review secret handling. |
| ST-05 | Remove or hard-disable unauthenticated `POST /api/auth/setup`. Loopback-only exposure is not the primary race-control mechanism. | REQUIRED; verify route absent/unreachable. |
| ST-06 | Verify administrator record, successful authentication and mandatory state before listener start. Readiness fails closed if setup is incomplete. | REQUIRED; explicit success/failure-path tests. |

#### D. Agent execution and API attack surface

| ID | Capability | Initial-profile decision |
|---|---|---|
| EX-01 | Shell/Bash, host-shell bridge, arbitrary Python and equivalent code execution | DENY; remove routes and tool dispatch. |
| EX-02 | Cookbook installs, package management, model download/serve and remote SSH | DENY; remove routes, tools and background handlers. |
| EX-03 | Built-in/custom MCP, MCP OAuth and bridge execution | DENY; set `ODYSSEUS_DISABLE_MCP=1` only as defense in depth, not sole control. |
| EX-04 | Background jobs, scheduler/task execution, detached processes and persistent automation | DENY initially; remove/hard-disable routes and dispatch. |
| EX-05 | Browser automation, web fetch/search, downloads, integrations, webhooks, provider tools and internal HTTP routes | DEFAULT DENY; each retained capability needs a named allowlist and separate review. |
| EX-06 | Custom-font writes to `static/fonts/custom` and other image-tree write routes | DENY; preserve read-only root. |
| EX-07 | Agent file tools and application-state access | DENY initially unless a narrowly scoped workspace-only capability is designed and proven. `DATA_DIR` is not an Agent/secret boundary. |
| EX-08 | Podman socket, host shell, host filesystem and host credentials | NEVER MOUNT/EXPOSE. |
| EX-09 | Enforcement | Remove execution surfaces at both API registration and Agent dispatch. Application policy is not an OS sandbox; inspect every alternate bridge/dispatch path. |

#### E. Network and optional services

| ID | Requirement | Status / acceptance evidence |
|---|---|---|
| NW-01 | Do not use default Podman bridge as isolation boundary; it allowed tested LAN/router/public connectivity. | ESTABLISHED; select a dedicated topology. |
| NW-02 | Use a dedicated internal network only for explicitly required private service communication; internal networks still permit peer communication. | PROPOSED; define peer allowlist and test. |
| NW-03 | Publish no application port by default. Any UI/API listener requires explicit interface binding and LAN verification. | PROPOSED; inspect port mappings and reachability. |
| NW-04 | Default-deny outbound traffic until required model/provider destinations are documented. | UNRESOLVED; define destination/protocol allowlist and enforcement test. |
| NW-05 | Do not start ChromaDB, SearXNG, ntfy or other optional services solely because upstream Compose defines them. | REQUIRED; justify each service and its storage/network policy. |

#### F. Reproducible build and release controls

| ID | Requirement | Status / acceptance evidence |
|---|---|---|
| SB-01 | Pin Python base image by immutable digest and build from exact approved source commit. | REQUIRED; record source and image identities. |
| SB-02 | Pin OS package sources/versions and hash-lock Python dependencies. | REQUIRED; verify lockfiles and hash-enforced installation. |
| SB-03 | Eliminate mutable `:latest` references and runtime `npx`/implicit dependency downloads. | REQUIRED; inspect manifests and test without network. |
| SB-04 | Pin every retained service image by digest and record final image digests. | REQUIRED; inspect final deployment manifest. |
| SB-05 | Produce SBOM/build provenance; keep credentials out of build arguments and image layers. | REQUIRED; inspect artifacts and secret scan. |
| QA-01 | No build until A–F have no unresolved blocker and the user separately approves build scope. | RELEASE GATE. |
| QA-02 | No runtime experiment without separate approval defining resources, commands, limits, cleanup and rollback. | RELEASE GATE. |
| QA-03 | Back up persistent state before migrations/first real-data startup; verify restore with disposable data. | REQUIRED. |
| QA-04 | Define rollback for image and database/schema state; image rollback alone may not reverse migrations. | REQUIRED. |
| QA-05 | Independently verify temporary containers, networks, volumes, listeners and scratch paths are absent after each approved experiment. | REQUIRED. |

#### DR-02 checklist conclusion

The design is explicit enough to guide closure review, but **not implementation-ready**. Six blockers remain:

1. Rootless UID/GID mapping and writable-volume strategy without runtime ownership repair.
2. Exact offline bootstrap implementation, including auth-file, app-key, permission and idempotency dependencies.
3. Final API/tool/feature allowlist, including any browser, provider or integration capability.
4. ChromaDB/vector-memory decision and associated service/storage/network requirements.
5. Narrowly scoped network and outbound egress policy.
6. Immutable build inputs and tested rollback strategy.

**Next gate:** continue targeted read-only closure review. VOL-01 rootless Podman storage preflight is recorded in §18.2; proceed to VOL-02, a read-only review of Podman volume/user-namespace capabilities and the supported ownership mechanisms. No volume or container creation is authorized. No code changes, build, image pull, dependency download, package installation or host change is authorized by this checklist.



#### Targeted closure review 1 — bootstrap, secret-file permissions and database initialization

**Review type:** READ-ONLY SOURCE REVIEW.  
**Pinned source:** `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`.  
**Relevant source blobs:** `core/auth.py` `582587f43d05dc082aa54f98e886b35b3c7c97ac`; `core/atomic_io.py` `f2f18b4093b176a993753b37562dd1b3501a0956`; `src/secret_storage.py` `c4a08be1d803aaf1e4e704bf7e33b5c0f5694915`; `src/api_key_manager.py` `3372041441073843b2c428ce0c015a98837627cc`; `core/database.py` `1c9fd2d98320d071a263f9b7ae1b29eca4847562`; `src/runtime_paths.py` `9a8ffe7f972cb31fdd69078ec00100a3c47ca517`; `specs/persistence.md` `50249841b99d83321f67518ec26f7e29c5b28c88`; `app.py` `ae859a5793a00d5b7969e3c7a5a287b45d285131`.

1. **Offline bootstrap can avoid importing the database module.** `core/auth.py` imports `core.atomic_io` and constants; its `AuthManager.setup()` path does not itself import `core.database`. This supports a small standalone bootstrap utility that imports only the auth module, not `app.py` or `core.database`. This is a source-level import-path observation, not an executed bootstrap test.

2. **Auth and session JSON files do not receive explicit restrictive modes in the reviewed write helper.** `AuthManager._save()` and `_save_sessions()` use `core.atomic_io.atomic_write_json()`. That helper creates its temporary file with ordinary `open(..., "w")` and then atomically replaces the target; it does not explicitly set mode `0600`. The resulting mode is therefore affected by the process umask. A hardened bootstrap must not assume atomic replacement implies private permissions. Require creation with restrictive permissions before the file becomes visible, and verify final modes for `auth.json` and `sessions.json`. This is a source finding; actual host/container modes have not been measured.

3. **Bootstrap must fail closed on an existing but unreadable/corrupt auth file.** `AuthManager._load()` catches load errors and resets its in-memory config to empty. A subsequent `setup()` can therefore treat a corrupt existing file as first-run state and replace it. The standalone bootstrap must check the on-disk state before constructing/using the manager and refuse to overwrite any existing auth file unless an explicit recovery procedure has been approved.

4. **The process-local setup lock is not a cross-process lock.** `AuthManager.setup()` serializes setup attempts only inside one manager process. `atomic_write_json()` uses a unique temporary filename and atomic `os.replace`, which protects against partial-file replacement but does not serialize the first-admin check-and-create across independent processes. The proposed one-bootstrap-process/offline lifecycle remains necessary.

5. **Two independent encryption keys live under the shared data root.** `src/secret_storage.py` lazily creates `/app/data/.app_key` for Fernet-encrypted DB fields; `src/api_key_manager.py` separately creates `/app/data/.key` for API-key state. Both attempt `chmod 0600` after writing the key, rather than creating the file with restrictive mode atomically. Loss or mismatch of these keys can make stored credentials undecryptable. Both keys must be treated as critical persistent secrets, backed up with their associated data, excluded from logs/images, and verified for ownership/mode. First-use/concurrent-creation behavior needs explicit review.

6. **Database initialization and migration happen during module import.** `core.database` calls `init_db()` at the bottom of the module; `app.py` imports database objects before FastAPI lifespan startup. The persistence spec also documents that schema creation and hand-written migrations occur before lifespan startup. Therefore importing the application can write to the data root and mutate the database before the listener starts. The reviewed `_migrate_model_endpoints()` can drop the existing `model_endpoints` table when it detects the legacy schema; other migration helpers require a complete inventory. A read-only root is not compatible with this behavior unless startup migration is separated or the required data writes are deliberately permitted. No migration should run against real data without a verified backup and rollback plan.

7. **Database permission failure is warning-level in the reviewed path.** After schema creation, `init_db()` attempts to set the SQLite database and sidecars to `0600`; if the main-file chmod fails on POSIX, it logs a warning and continues rather than aborting startup. The hardened profile must either make this permission invariant true before startup or change the behavior to fail closed. Runtime file modes remain untested.

**Updated bootstrap and persistence requirements:** import only the auth module in the standalone bootstrap; refuse to overwrite any pre-existing/corrupt auth state; create auth/session/key files with restrictive permissions from the moment of creation; preserve both encryption keys with the database and backups; inventory every import-time migration and write; move schema migration into an explicit backed-up operator-controlled step or document/approve the exact startup mutation; fail closed on sensitive-file permission errors.

**Evidence boundary:** all findings above come from source inspection at the pinned commit. No bootstrap was written or run, no database was opened, no key was generated, no permissions were changed, and no runtime test was added. Completed-test count remains 3/5; no archive snapshot is triggered.



#### Targeted closure review 2 — VOL-01 rootless Podman storage preflight

**Review type:** READ-ONLY HOST PREFLIGHT; no container/volume test.  
**Host:** Steam Deck OLED, account `deck`, hostname `Laco`.  
**Question:** What rootless Podman identity mapping and storage configuration must a later named-volume strategy accommodate?

**Exact command executed:**

```bash
echo "===== VOL-01: ROOTLESS PODMAN STORAGE PREFLIGHT ====="

echo
echo "===== 1. PODMAN VERSION ====="
podman version

echo
echo "===== 2. ROOTLESS STORAGE AND ID MAPPING ====="
podman info --debug | grep -Ei -A5 -B2 \
  'rootless|graphRoot|runRoot|volumePath|uidMap|gidMap|idMappings|networkBackend|graphDriverName|mountProgram'

echo
echo "===== 3. SUBORDINATE UID/GID ALLOCATION ====="
echo "--- /etc/subuid ---"
cat /etc/subuid

echo "--- /etc/subgid ---"
cat /etc/subgid

echo
echo "===== 4. EXISTING PODMAN VOLUMES ====="
podman volume ls

echo
echo "===== 5. STORAGE USAGE ====="
podman system df -v

echo
echo "===== VOL-01 PREFLIGHT COMPLETE ====="
```

**Recorded observations:**

| Item | Observed result |
|---|---|
| Podman | 6.0.2; rootless |
| UID map | Container ID 0 → host ID 1000, size 1; container IDs 1–65536 → host IDs 100000–165535 |
| GID map | Same mapping as UID |
| Subordinate IDs | `deck:100000:65536` in both `/etc/subuid` and `/etc/subgid` |
| Network backend | Netavark; rootless network command `pasta` |
| Storage driver | `overlay`; backing filesystem reported as extfs |
| Graph root | `/home/deck/.local/share/containers/storage` |
| Run root | `/run/user/1000/containers` |
| Volume path | `/home/deck/.local/share/containers/storage/volumes` |
| Existing volume inventory | Six local volumes with generated hexadecimal names; no volume was created, mounted, repurposed or removed |
| Existing storage inventory | Six images; four containers listed (one running, three stopped). No container was inspected internally or changed |

**Identity interpretation:** container UID/GID 1000 maps to host UID/GID 100999 under the reported maps. Container UID/GID 0 maps to host UID/GID 1000 (`deck`). Therefore a host directory owned by `deck:deck` is not automatically writable by a non-root process running as container UID/GID 1000. This mapping is consistent with the already recorded UID-04 distinction; it does not itself prove any named-volume behavior.

**Result:** PREFLIGHT COMPLETE; volume feasibility remains **INCONCLUSIVE / NOT TESTED**. The output confirms the subordinate ID allocation and storage paths but does not establish how a newly created Podman named volume is owned from inside a fixed non-root container identity. Existing anonymous-looking volumes are unrelated inventory and must not be used as test fixtures.

**Safety and side effects:** the executed commands queried version, debug metadata, subordinate-ID files, volume listing and storage usage. No volume/container/image/network was created, mounted, changed or removed; no ownership, permissions, mapping, service or host configuration was changed. No protected project was intentionally targeted. The user did not provide a separate shell exit-status summary; the displayed output reached the completion marker.

**Next gate — VOL-02:** perform the Podman volume and user-namespace capability review. This remains read-only. If local documentation does not resolve the ambiguity, present the smallest disposable named-volume experiment for separate approval. Do not create a volume or container without that approval.

**Test accounting:** VOL-01 is a read-only preflight, not a runtime test. Completed runtime-test count remains **3/5** since the v1.2 checkpoint; no archive snapshot is triggered.



#### Targeted closure review 3 — VOL-02 Podman volume and user-namespace capabilities

**Review type:** READ-ONLY HOST CAPABILITY REVIEW; no volume/container test.  
**Host:** Steam Deck OLED, rootless Podman 6.0.2.  
**Question:** Does the installed Podman expose an alternative to the failed `nomap` bind-mount ownership-repair path?

**Exact commands executed:**

```bash
echo "===== VOL-02: PODMAN VOLUME CAPABILITY REVIEW ====="

echo
echo "===== 1. VOLUME CREATE OPTIONS ====="
podman volume create --help

echo
echo "===== 2. VOLUME INSPECT OPTIONS ====="
podman volume inspect --help

echo
echo "===== 3. ROOTLESS USER-NAMESPACE OPTIONS ====="
podman unshare --help

echo
echo "===== 4. CONTAINER USER AND MOUNT OPTIONS ====="
podman run --help | grep -Ei -A3 -B2 \
  'userns|uidmap|gidmap|user |group|volume|mount'

echo
echo "===== 5. ROOTLESS USER-NAMESPACE ID MAP ====="
podman unshare cat /proc/self/uid_map
podman unshare cat /proc/self/gid_map

echo
echo "===== VOL-02 CAPABILITY REVIEW COMPLETE ====="
```

**Recorded observations:**

1. `podman volume create --help` explicitly supports `--uid int` and `--gid int`, described as setting the volume owner's UID and GID. Its example is `podman volume create --uid 4321 --gid 1234 myvol`.
2. `podman volume inspect` supports inspection of named volumes and `--all`; no volume was inspected or changed during this review.
3. `podman unshare` is available and can execute a command in Podman's modified rootless user namespace.
4. `podman run` exposes `--userns`, `--uidmap`, `--gidmap`, `--subuidname`, `--subgidname`, `--user`, `--mount` and `--volume`.
5. Both UID and GID maps observed inside `podman unshare` are:

   ```text
   0       1000          1
   1     100000      65536
   ```

**Interpretation:** the native `podman volume create --uid/--gid` mechanism is a promising alternative to runtime `chown` and the failed `nomap` bind-mount path. However, the help text does not establish whether these numeric values are interpreted in the caller's host/rootless namespace or the container's eventual user namespace, nor does it prove the resulting volume is writable by a fixed non-root application UID. No ownership behavior is inferred from the option names alone.

**Result:** CAPABILITY FOUND; SEMANTICS AND WRITABILITY NOT YET PROVEN. The option is available on the installed Podman version and merits targeted documentation review before proposing a disposable experiment.

**Safety and side effects:** all commands queried help text or read the user-namespace mapping. No volume, container, image, network or directory was created, mounted, changed or removed. No ownership, permissions, mapping, service or host configuration was changed. The user-provided output reached the completion marker.

**Next gate — VOL-03:** inspect locally installed Podman documentation for --uid/--gid semantics and rootless named-volume ownership. If local documentation is unavailable or inconclusive, define a minimal disposable named-volume experiment for separate approval; do not create resources without that approval.

**Test accounting:** VOL-02 is a read-only capability review, not a runtime test. Completed runtime-test count remains **3/5** since the v1.2 checkpoint; no archive snapshot is triggered.



#### Targeted closure review 4 — VOL-03 local Podman volume documentation

**Review type:** READ-ONLY LOCAL DOCUMENTATION REVIEW; no volume/container test.  
**Host:** Steam Deck OLED, rootless Podman 6.0.2.  
**Question:** Do locally installed Podman manuals or documentation explain how podman volume create --uid/--gid values are interpreted for rootless named volumes?

**Exact commands executed (first attempt):**

~~~bash
echo "===== VOL-03: LOCAL PODMAN VOLUME DOCUMENTATION ====="

echo
echo "===== 1. VOLUME CREATE MANUAL ====="
man -P cat podman-volume-create 2>&1

echo
echo "===== 2. VOLUME MOUNT MANUAL ====="
man -P cat podman-volume-mount 2>&1

echo
echo "===== 3. ROOTLESS USER-NAMESPACE MANUAL ====="
man -P cat podman-unshare 2>&1

echo
echo "===== 4. LOCAL DOCUMENTATION SEARCH ====="
grep -RniE \
  'volume create.*uid|volume.*--uid|rootless.*volume|user namespace.*volume' \
  /usr/share/man/man1 /usr/share/doc/containers 2>/dev/null | head -n 100

echo
echo "===== VOL-03 DOCUMENTATION REVIEW COMPLETE ====="
~~~

**First-attempt result:** SteamOS man rejected the -P option and printed its supported usage. The recursive search across /usr/share/man/man1 and /usr/share/doc/containers returned no matches. The manuals were therefore not displayed; this attempt was inconclusive.

**Exact corrected commands executed:**

~~~bash
echo "===== VOL-03-R: CORRECTED LOCAL PODMAN MANUAL INSPECTION ====="

echo
echo "===== 1. VOLUME CREATE MANUAL ====="
man -c podman-volume-create 2>&1

echo
echo "===== 2. VOLUME MOUNT MANUAL ====="
man -c podman-volume-mount 2>&1

echo
echo "===== 3. ROOTLESS USER-NAMESPACE MANUAL ====="
man -c podman-unshare 2>&1

echo
echo "===== 4. AVAILABLE LOCAL PODMAN MANUAL FILES ====="
find /usr/share/man -type f \
  \( -iname '*podman*volume*' -o -iname '*podman*unshare*' \) \
  -print 2>/dev/null

echo
echo "===== 5. MAN IMPLEMENTATION ====="
man --help 2>&1

echo
echo "===== VOL-03-R INSPECTION COMPLETE ====="
~~~

**Corrected-attempt observations:**

1. man -c podman-volume-create, man -c podman-volume-mount and man -c podman-unshare each returned "man: No entry for ... in the manual".
2. find /usr/share/man returned no matching Podman volume or unshare manual files.
3. The man --help invocation was not a usable help query on this SteamOS implementation; it returned mandoc option errors and usage. No further conclusion is drawn from it.
4. Neither attempt surfaced documentation explaining whether --uid/--gid are interpreted in the caller's host/rootless namespace or in the container's eventual namespace.
5. Neither attempt tested actual ownership or write access.

**Interpretation:** LOCAL MANUAL DOCUMENTATION UNAVAILABLE; SEMANTICS UNRESOLVED. This is an environment/documentation limitation, not evidence that Podman's named-volume feature is absent or defective. VOL-02 still establishes that Podman 6.0.2 exposes --uid/--gid; VOL-01 still establishes the rootless UID/GID maps. Their interaction remains unproven.

**Safety and side effects:** both attempts only queried man, searched documentation paths and listed matching files. No volume, container, image, network or directory was created, mounted, changed or removed. No ownership, permissions, mappings, services or host configuration were changed. The user-provided output reached the completion marker for both attempts.

**Result:** VOL-03 CLOSED AS INCONCLUSIVE. The local documentation route did not answer the namespace-semantics question. Do not infer the semantics from the option names or proceed directly to a real application volume.

**Next gate — VOL-04 (PROPOSAL ONLY; APPROVAL REQUIRED):** prepare a minimal disposable named-volume experiment that:
- uses a unique temporary volume name and a previously cached, already-approved probe image only;
- creates exactly one named volume with explicit --uid/--gid values, without touching any of the six inventoried existing volumes;
- inspects the volume metadata and tests write access as the intended fixed non-root UID/GID inside a disposable container;
- records host/rootless/container namespace mappings and observed ownership from both podman volume inspect and inside the container;
- removes only the exact temporary container and volume, then independently verifies their absence.

No command for creating or mounting the volume is authorized by this proposal. Before execution, the image identity/cache status, exact volume/container names, command sequence, cleanup path and rollback boundary must be presented for explicit user approval. If the exact probe image is not already cached and suitable, stop rather than pull or build one.

**Test accounting:** VOL-03 and VOL-03-R are documentation-review attempts, not runtime tests. Completed runtime-test count remains **3/5** since the v1.2 checkpoint; no archive snapshot is triggered.



#### Targeted closure review 5 — VOL-04-PREFLIGHT cached probe-image inventory

**Review type:** READ-ONLY IMAGE INVENTORY; no image pull, build, container or volume operation.  
**Question:** Is a suitable probe image already cached so a future named-volume experiment can avoid downloading or building an image?

**Exact commands executed:**

~~~bash
echo "===== VOL-04-PREFLIGHT: CACHED IMAGE INVENTORY ====="

echo
echo "===== 1. LOCAL IMAGES WITH FULL IDS AND DIGESTS ====="
podman images --no-trunc --digests

echo
echo "===== 2. IMAGE STORAGE SUMMARY ====="
podman system df -v

echo
echo "===== VOL-04-PREFLIGHT COMPLETE ====="
~~~

**Observed cached images (full identifiers as reported):**

| Repository:tag | Digest | Image ID | Size | Containers |
|---|---|---|---:|---:|
| docker.io/library/python:3-alpine | sha256:d44b1254cb92329418d164b22b20d86bbd3869d48e80e09e476531a409a728bb | sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5 | 56 MB | 0 |
| docker.io/library/debian:12-slim | sha256:7ff6ba31527b9e336162fa061746c366c4b2032f4d2cff2078bea43f78efe3f8 | sha256:8da84df25d28176be84164040cd45e128c6b4c6a80b7d7cbe17fe2b9f198efc2 | 78 MB | 0 |
| docker.io/pihole/pihole:latest | sha256:d34134716fc32038b052a8674c7c6879e0ff21f0e6d8af345166fffa2c27c113 | sha256:2fd502ece0182fcd9fd71f51ae686a0d191ba7dc368f961f98c83aac39b25704 | 102 MB | 1 |
| docker.io/library/archlinux:latest | sha256:4e77cf2ea5f410e6f8be5abf93ccf17ce2436e87a138c167208356711a405dbd | sha256:757718cecb34fbe2c56e22b5f6299a45f149c7ce1c9b85def543a340bacdf7af | 410 MB | 1 |
| docker.io/library/ubuntu:24.04 | sha256:68ee22004a9109b44973313b02ff7b1de250f1de0f5ecb628d73f579aaff33ac | sha256:6277ab668b2ad3c3ab851d370faa1690d324b30db29d342527f61fed28f20f36 | 80.7 MB | 2 |
| docker.io/chromadb/chroma:<none> | sha256:1e0b73a187a28757c572acba508c46f48c9e8b0acaf5c20e6d95cdedce1acdf6 | sha256:a221f3391b5eabc5b0b293b65958a28f10d7015be67e4d8cc33a5e4e60e6f3ca | 642 MB | 0 |

**Candidate selection (provisional):** docker.io/library/python:3-alpine is the preferred probe-image candidate because it is already cached, has zero containers reported against it, and Python can perform controlled file creation/stat/write checks without relying on optional shell utilities. Its exact image ID and repository digest are recorded above. debian:12-slim is a secondary cached candidate. This is not yet an approval to use either image. Before any experiment, inspect the selected image's local configuration (architecture, configured user, entrypoint/cmd and image metadata), and use the immutable local image ID with pull disabled. Do not use the mutable tag as the experiment's identity.

**Existing-resource caution:** podman system df -v lists six named local volumes, consistent with the earlier volume listing, but its per-container LOCAL VOLUMES counts are 16 for pihole-box, 2 for pihole, 16 for Stable-box and 16 for localai-box. This does not reconcile directly with the six listed named volumes. Treat all existing containers and volumes as protected; do not infer that the per-container counts are disposable or that all mounts are represented by the named-volume listing. The proposed experiment must use a unique new volume name and must not inspect, mount, alter or remove any existing volume.

**Safety and side effects:** only local image and storage metadata were queried. No image was pulled, built, tagged, removed or modified. No container, volume, network or directory was created, mounted, changed or removed. No host configuration or service was changed.

**Result:** a suitable candidate image is already cached; the exact image configuration has not yet been reviewed. VOL-04 experiment design is therefore not yet ready for approval.

**VOL-04-PREFLIGHT-2 completed (READ-ONLY):** the exact local Python image ID `sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5` exists (exit code 0) and reports `OS=linux`, `ARCH=amd64`, empty configured user, no entrypoint, and default command `[python3]`. Its repository digests include `sha256:d44b1254cb92329418d164b22b20d86bbd3869d48e80e09e476531a409a728bb` and `sha256:c480059ce7dd8fc98f30e2a56cc3b54e559c3b3b66cc498a92f641237a47f288`. The image was inspected by immutable local ID; it was not run. The empty configured user means any probe must explicitly set the intended numeric identity (candidate `1000:1000`) rather than rely on image defaults. The `amd64` image architecture is recorded; confirm compatibility with the host's execution architecture before running. **Result:** candidate configuration is suitable for designing a controlled Python probe, but this does not establish volume ownership semantics or write access.

**VOL-04-NAME-PREFLIGHT completed (READ-ONLY):** the proposed unique names `odysseus-vol04-probe-20261108` were checked independently against the current Podman volume and all-container name listings. Both checks returned **CLEAR**; neither a volume nor a container with that exact name existed at the time of the check. This clears the name-collision prerequisite only. It does not create, reserve or authorize either resource.

**Next gate — VOL-04 exact experiment sequence (READY FOR REVIEW; NOT YET AUTHORIZED):** the cached immutable Python image and both unique names are now preflighted. Present the complete exact create/inspect/run/verify/cleanup sequence, including failure handling and absence checks, for the user's explicit approval before creating anything. Use only image ID `sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`, disable pulling, explicitly run as UID/GID `1000:1000`, use `--network=none` and a read-only container root, and touch only the new named volume and disposable container. No existing volume/container may be modified or used as a test target.

**Test accounting:** VOL-04-PREFLIGHT, VOL-04-PREFLIGHT-2 and VOL-04-NAME-PREFLIGHT are read-only preflight steps, not runtime tests. Completed runtime-test count remains **3/5** since the v1.2 checkpoint; no archive snapshot is triggered.


### 18.3 VOL-04-NAME-PREFLIGHT — read-only name-collision check

- **Date:** 2026-11-08
- **Status:** PASS — both proposed names were clear at check time
- **Environment:** SteamOS host; rootless Podman CLI
- **Prerequisites:** VOL-04-PREFLIGHT and VOL-04-PREFLIGHT-2
- **Question:** Are the exact proposed temporary volume and container names already in use?
- **Acceptance criterion:** Neither exact name appears in the existing Podman named-volume list or all-container list.
- **Why this check is new:** It resolves the remaining name-collision prerequisite after the cached image identity/configuration was reviewed. It does not test volume semantics or container execution.
- **Approval:** Read-only; no resource creation approval required.
- **Risk and side-effect boundary:** Metadata listing and exact-name grep only. No volume/container creation, mount, start, deletion, image execution, pull, network change or host modification.
- **Proposed names:**
  - Volume: `odysseus-vol04-probe-20261108`
  - Container: `odysseus-vol04-probe-20261108`

**Exact command actually executed**

~~~bash
echo "===== VOL-04-NAME-PREFLIGHT: READ-ONLY ====="

VOLUME_NAME="odysseus-vol04-probe-20261108"
CONTAINER_NAME="odysseus-vol04-probe-20261108"

echo
echo "===== 1. CHECK PROPOSED VOLUME NAME ====="
if podman volume ls --format '{{.Name}}' | grep -Fxq "$VOLUME_NAME"; then
    echo "COLLISION: volume name already exists"
else
    echo "CLEAR: volume name is unused"
fi

echo
echo "===== 2. CHECK PROPOSED CONTAINER NAME ====="
if podman ps -a --format '{{.Names}}' | grep -Fxq "$CONTAINER_NAME"; then
    echo "COLLISION: container name already exists"
else
    echo "CLEAR: container name is unused"
fi

echo
echo "===== VOL-04-NAME-PREFLIGHT COMPLETE ====="
~~~

**Actual output**

~~~text
===== VOL-04-NAME-PREFLIGHT: READ-ONLY =====

===== 1. CHECK PROPOSED VOLUME NAME =====
CLEAR: volume name is unused

===== 2. CHECK PROPOSED CONTAINER NAME =====
CLEAR: container name is unused

===== VOL-04-NAME-PREFLIGHT COMPLETE =====
~~~

- **Exit status:** The user-provided transcript shows both checks completed and printed CLEAR; no explicit shell `$?` was captured. Do not infer or invent a numeric exit code.
- **Resources created or changed:** None.
- **Cleanup:** Not applicable; this was read-only.
- **Interpretation:** Both exact names were unused in the queried Podman listings at the time of the check. This does not reserve the names, guarantee they remain unused, or demonstrate that named-volume ownership works.
- **Decision:** Name-collision prerequisite cleared. The subsequent approved VOL-04 attempt and its result are recorded in §18.4. This earlier preflight remains a historical record.
- **Runtime-test accounting:** At the time of this preflight, no increment; the later VOL-04 attempt advances the current count to **4/5** since the v1.2 checkpoint.

### 18.4 VOL-04 — named-volume creation and container-create attempt (2026-11-08)

- **Status:** PARTIAL / INCONCLUSIVE. The named-volume creation and ownership inspection succeeded. Container creation failed before a container existed; the non-root write/readback behavior was NOT TESTED.
- **Question:** Can a rootless Podman named volume initialized with numeric UID/GID 1000:1000 be mounted by a restricted container running as UID/GID 1000:1000 and written without ownership repair?
- **Approval:** The user approved the exact VOL-04 Stages A–E sequence presented in the preceding conversation. This record is limited to the disposable volume/container names and cached image specified there.
- **Environment:** SteamOS x86_64 host; user `deck` UID/GID 1000:1000; rootless Podman returned `true`; cached Python image ID `sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`.
- **Resource names:** `odysseus-vol04-probe-20261108` for both volume and container.
- **Safety boundary:** No existing volume/container was used or modified; no image was pulled; no network, host configuration, package, service or persistent application resource was changed.

#### Stage A — final safety preflight

**Executed checks and observed output:**
- `uname -m` → `x86_64`.
- `id` → `uid=1000(deck) gid=1000(deck) groups=1000(deck),973(steamos-log-submitter),998(wheel)`.
- `podman info --format '{{.Host.Security.Rootless}}'` → `true`.
- `podman image exists "$IMAGE_ID"` → printed `PASS: exact image exists locally`.
- Exact volume and container name checks both printed `CLEAR`.
- Stage completed. No numeric shell exit status was captured for the full stage.

#### Stage B — create and inspect named volume

**Exact creation command:**

~~~bash
podman volume create --uid 1000 --gid 1000 odysseus-vol04-probe-20261108
~~~

**Observed result:** Podman returned the volume name, indicating creation succeeded.

**Volume inspection (relevant fields):**

~~~text
Name: odysseus-vol04-probe-20261108
Driver: local
Mountpoint: /home/deck/.local/share/containers/storage/volumes/odysseus-vol04-probe-20261108/_data
CreatedAt: 2026-11-08T19:55:52.005217566+01:00
UID: 1000
GID: 1000
MountCount: 0
NeedsCopyUp: true
~~~

**Rootless namespace ownership command:**

~~~bash
podman unshare stat -c 'OWNER=%u:%g MODE=%a PATH=%n' "$MOUNTPOINT"
~~~

**Observed output:**

~~~text
OWNER=1000:1000 MODE=755 PATH=/home/deck/.local/share/containers/storage/volumes/odysseus-vol04-probe-20261108/_data
~~~

**Interpretation:** Podman accepted the requested numeric UID/GID metadata and the directory appeared as 1000:1000, mode 755, from the `podman unshare` namespace. This is positive evidence about volume initialization only. It does **not** prove that container UID/GID 1000:1000 sees the directory as writable, because the planned container user namespace was never successfully configured or created. Do not conflate the rootless unshare view with the eventual container process's mapped identity.

#### Stage C — container creation failed

The executed `podman create` included these material options:

~~~bash
podman create \
  --pull=never \
  --name odysseus-vol04-probe-20261108 \
  --user 1000:1000 \
  --userns=private \
  --network=none \
  --read-only \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  --volume odysseus-vol04-probe-20261108:/probe:rw \
  sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5 \
  python3 -c '<write/readback probe>'
~~~

**Actual Podman error:**

~~~text
Error: must provide at least one UID or GID mapping to configure a user namespace
~~~

No container was created. The subsequent `podman inspect` did not inspect a container; its template evaluation failed because no container object existed. The transcript did not capture a numeric exit status for `podman create` itself.

**Interpretation:** The explicit `--userns=private` option was rejected in this invocation because Podman required at least one UID or GID mapping to configure that user namespace. This establishes a command/configuration failure, not a named-volume write failure. It does not yet establish which alternative user-namespace mode or explicit mapping is correct. Do not retry by simply removing or changing `--userns`; first resolve the mapping semantics against the recorded VOL-01 subordinate-ID map and the volume's rootless ownership view.

#### Stage D — execution attempt

The executed command was `podman start --attach odysseus-vol04-probe-20261108`.

**Actual output:**

~~~text
Error: no container with name or ID "odysseus-vol04-probe-20261108" found: no such container
CONTAINER PROCESS EXIT CODE: 125
~~~

The subsequent container inspect template also failed because the container did not exist. Volume inspection still showed the same volume metadata (UID 1000, GID 1000, MountCount 0). The write/readback Python program never ran. Exit code 125 belongs to the recorded start attempt, not to the earlier create operation.

#### Stage E — exact cleanup

The executed cleanup checked and removed only the exact proposed container and volume names.

**Observed output:**

~~~text
Container already absent
odysseus-vol04-probe-20261108
PASS: container absent
PASS: volume absent
~~~

The exact temporary volume was removed successfully. The exact container was already absent. Both independent absence checks passed. No other resource was targeted.

#### VOL-04 conclusion and accounting

- **Volume creation:** PASS — Podman created the named volume with requested UID/GID 1000:1000 metadata.
- **Rootless unshare ownership inspection:** PASS — observed 1000:1000, mode 755.
- **Container creation:** FAIL — explicit private user namespace could not be configured without at least one UID/GID mapping.
- **Application UID/GID write/readback:** NOT TESTED.
- **Cleanup:** PASS — exact temporary volume and container names independently verified absent.
- **Overall VOL-04:** PARTIAL / INCONCLUSIVE; it is not a successful storage-compatibility test and not evidence that named-volume writes fail.
- **Runtime-test accounting:** Count advances from **3/5 to 4/5** since the v1.2 archive checkpoint. This failed/partial runtime attempt counts under §0.4/§0.5; one more completed test triggers the five-test consistency review and unchanged archive snapshot. No snapshot is due yet.
- **Next gate:** Read-only Podman user-namespace/mapping review specific to rootless `--userns=private`, explicit `--uidmap`/`--gidmap`, and how those mappings interact with the volume ownership reported by `podman unshare stat`. Reconcile with VOL-01 before proposing any corrected probe. No container/volume creation is authorized by this next review; obtain separate approval before another runtime attempt.


### 18.5 VOL-05-MAP-A — read-only mapping investigation (2026-11-08)

**Review type:** READ-ONLY HOST / PODMAN MAPPING INSPECTION.  
**Question:** What mapping configuration and subordinate-ID evidence is available to explain the VOL-04 `--userns=private` creation error and reconcile rootless volume ownership?

**Exact command families executed:** Podman version; filtered `podman info --debug`; mapping-related `podman create --help`; host `/proc/self/uid_map`, `gid_map` and `setgroups`; `podman unshare id` and its UID/GID maps and `setgroups`; `/etc/subuid`, `/etc/subgid`; executable path and file mode for `newuidmap` and `newgidmap`.

**Observed results:**

| Item | Observed result |
|---|---|
| Podman | 6.0.2, rootless, linux/amd64 |
| Podman configured UID map | container 0 → host 1000, size 1; container 1 → host 100000, size 65536 |
| Podman configured GID map | Same as UID map |
| Host process UID/GID maps | Each reports `0 0 4294967295`; `setgroups=allow` |
| `podman unshare id` | `uid=0(root) gid=0(root) groups=0(root),65534(nobody)` |
| `podman unshare` UID/GID maps | Each reports `0 1000 1` and `1 100000 65536` |
| `podman unshare` setgroups | `allow` |
| Subordinate UID/GID allocation | `deck:100000:65536` in both files |
| Mapping options exposed by `podman create --help` | `--uidmap`, `--gidmap`, `--subuidname`, `--subgidname`, `--userns`, `--user` |
| Mapping helpers | `/usr/bin/newuidmap` and `/usr/bin/newgidmap` exist; both shown as mode 0755, owner root:root; their `--version` invocations printed usage rather than a version |

**Interpretation:**

1. The configured Podman rootless UID/GID maps exactly reproduce VOL-01 and VOL-02. This is corroborating evidence, not a new mapping result.
2. The host process is observed in a full-range identity map (`0 → 0`), while Podman's rootless unshare context maps its namespace root to host UID/GID 1000 and the remaining IDs to the subordinate range. These are distinct namespace views and must not be conflated.
3. Under the recorded rootless map, container UID/GID 1000 corresponds to host UID/GID 100999. The same host ID is represented as UID/GID 1000 inside `podman unshare`. This arithmetic is consistent with the VOL-04 ownership observation, but does not prove that a newly created container namespace will expose the volume as writable.
4. Podman exposes explicit UID/GID mapping flags and subordinate-range selectors. Their presence establishes CLI capability only; it does not establish the correct mapping syntax, the semantics of `--userns=private` on this SteamOS build, or whether a particular mapping will be accepted.
5. The helper files' observed mode is recorded without inferring whether Podman uses them for this operation or whether their permissions explain the VOL-04 error.
6. The Stage A output does not include the full help description/value list for `--userns`, nor does it demonstrate any private namespace creation. The VOL-04 error therefore remains specifically an observed rejection of that invocation without a UID/GID map; its broader cause is unresolved.

**Result:** VOL-05-MAP-A COMPLETE — MAPPING BASELINE RECONFIRMED; PRIVATE-NAMESPACE SEMANTICS AND VOLUME WRITABILITY STILL UNRESOLVED.

**Safety and side effects:** Commands queried Podman metadata/help, procfs maps, subordinate-ID files and helper-file metadata. No container, volume, image, network, directory, package, service, mapping or host configuration was created or changed. No existing resource was used as a test fixture.

**Next gate — VOL-05-MAP-B:** continue read-only investigation of the exact installed Podman help/documentation or locally available source describing `--userns=private`, `--uidmap`/`--gidmap` and rootless mapping defaults. Do not retry container creation, remove `--userns`, supply guessed mappings, or create any resource. If local evidence cannot resolve the semantics, present a fully specified corrected disposable experiment for separate explicit approval.

**Runtime-test accounting:** VOL-05-MAP-A is a read-only inspection, not a runtime test. Count remains **4/5** since the v1.2 checkpoint; no five-test archive snapshot is triggered.


### 18.5.1 VOL-05-MAP-B — read-only Podman configuration review (2026-11-08)

**Review type:** READ-ONLY INSTALLED PODMAN CONFIGURATION / PACKAGE METADATA REVIEW.
**Question:** Does the installed Podman configuration define a user-namespace default or mapping override that could explain the VOL-04 --userns=private error?

**Exact command families executed:** filtered podman create --help; filtered podman info --debug; inventory of system/user containers.conf files and drop-in directories; targeted read-only extraction of user-namespace and ID-mapping settings; local pacman -Q package queries; pacman -Qo /usr/bin/podman.

**Observed results:**

| Item | Observed result |
|---|---|
| CLI help for --userns | Only: “User namespace to use”; no accepted values or semantics documented in this help output |
| CLI help for --uidmap / --gidmap | “UID map to use for the user namespace” / “GID map to use for the user namespace” |
| Other related options | --subuidname and --subgidname select ranges listed in /etc/subuid and /etc/subgid |
| podman info --debug | Repeated the configured rootless mapping already recorded in §18.5; no user-namespace default was exposed in the filtered output |
| /usr/share/containers/containers.conf | Present; userns = "host" appears only as a commented example under [containers]; a nearby comment describes keep-id but does not configure it |
| /etc/containers/containers.conf | Absent |
| $HOME/.config/containers/containers.conf | Absent |
| /usr/share/containers/containers.conf.d | Contains 00-containers-arch.conf; targeted scan found no userns/UID/GID/subuid/subgid setting |
| /etc/containers/containers.conf.d | Present, with no matching drop-in files listed |
| $HOME/.config/containers/containers.conf.d | Absent |
| Installed packages | podman 6.0.2-2.1; containers-common 1:0.68.1-1; shadow 4.19.4.arch1-1 |
| Podman executable ownership | /usr/bin/podman is owned by podman 6.0.2-2.1 |

**Interpretation:**

1. The inspected system and user configuration locations show no active userns, uidmap, gidmap, subuid or subgid override. The packaged userns = "host" line is commented documentation, not an active setting.
2. The architecture drop-in exists, but the targeted scan found no matching mapping or namespace setting. The output does not establish the contents or effect of unrelated settings in that file.
3. The podman info --debug excerpt reconfirms the already-recorded rootless mapping; it does not disclose the default selected for a future container creation or the semantics of explicit --userns=private.
4. Local CLI help confirms that the map flags configure namespace UID/GID maps and that subordinate-range selectors exist. It does not describe accepted --userns values, how private is implemented, or whether explicit mapping flags are required in the exact invocation used by VOL-04.
5. Package versions and executable ownership establish the local software identity for any subsequent version-pinned documentation/source review. They do not by themselves explain the VOL-04 error.
6. No evidence supports changing the configuration, dropping --userns, or choosing an arbitrary UID/GID map. The original error remains an observed rejection of that exact create invocation, not proof of a named-volume ownership or write failure.

**Result:** VOL-05-MAP-B COMPLETE — NO ACTIVE USER-NAMESPACE OVERRIDE FOUND IN THE INSPECTED CONFIGURATION; LOCAL HELP IS INSUFFICIENT TO RESOLVE PRIVATE-NAMESPACE SEMANTICS.

**Safety and side effects:** Only help output, Podman metadata, configuration-file contents/listings and local package metadata were read. No container, volume, image, network, directory, package, service, mapping or host configuration was created or changed. No existing resource was used as a test fixture.

**Next gate — VOL-05-MAP-C:** version-pinned read-only review of Podman 6.0.2 user-namespace semantics, preferably the upstream documentation/source matching the installed release. Focus narrowly on rootless private namespace behavior, default mapping selection, and whether --uidmap/--gidmap must be supplied when --userns=private is explicitly selected. Do not retry podman create, change configuration, or invent a mapping. If the release-specific semantics cannot be established from authoritative documentation/source, stop and present the remaining uncertainty before proposing another disposable runtime test for separate approval.

**Runtime-test accounting:** VOL-05-MAP-B is a read-only review, not a runtime test. Count remains **4/5** since the v1.2 checkpoint; no five-test archive snapshot is triggered.

### 18.5.2 VOL-05-MAP-C — read-only user-namespace semantics review (2026-11-08)

**Review type:** READ-ONLY OFFICIAL DOCUMENTATION / SOURCE SEMANTICS REVIEW.
**Question:** Does Podman's documented user-namespace model explain the VOL-04 error and show why an unreviewed corrected command would be unsafe?

**Sources reviewed:** Official Podman CLI documentation for `--userns` and `--uidmap`/`--gidmap`; Podman source model documentation for `specgen.SpecGenerator.UserNS` and `IDMappings`; namespace implementation descriptions. The surfaced official docs/source excerpts are from the current documentation/source view and related versioned documentation, but an exact v6.0.2-tagged source file could not be retrieved through the available source interface. Do not label the source inspection as a complete exact-tag verification.

**Findings:**

1. The official CLI documentation describes `--uidmap` and `--gidmap` as creating a new user namespace using the supplied mapping. It explicitly documents these flags as conflicting with `--userns` (and the relevant subordinate-range selectors).
2. Podman's source model documentation states that the user namespace defaults to `host`, which does not create a separate container user namespace, and that when `UserNS` is set to `private`, `IDMappings` must be set. This is consistent with the exact VOL-04 error saying a mapping must be supplied to configure a user namespace.
3. These are different interfaces/concepts: a CLI request to select `--userns=private` without mapping information is not equivalent to supplying the CLI's explicit mapping flags. Since the CLI documentation says those flags conflict with `--userns`, simply appending `--uidmap`/`--gidmap` to the previous command is not a valid correction.
4. For rootless Podman, documented explicit UID mapping uses an intermediate ID space. The `from_uid`/`from_gid` values in `--uidmap`/`--gidmap` are not direct host IDs. The first translation is derived from the calling user's UID/GID and `/etc/subuid`/`/etc/subgid`; the explicit map configures the second translation. Therefore a mapping cannot be chosen safely by copying host IDs directly into a guessed command.
5. The official current documentation also notes that the default user-namespace mode is selected from pod membership, `PODMAN_USERNS`, `containers.conf`, or otherwise `host`. VOL-05-MAP-B found no active setting in the inspected configuration files, but did not inventory the `PODMAN_USERNS` environment variable. The failed command explicitly supplied `--userns=private`, so that environment-variable gap does not explain away the observed missing-map error.
6. The official current documentation/source is corroborative rather than a complete exact-version proof for the installed Podman 6.0.2-2.1, because the v6.0.2-tagged source file could not be retrieved in this review. The local error itself remains direct evidence of what the installed build rejected.

**Result:** VOL-05-MAP-C COMPLETE WITH VERSION-PIN LIMITATION — THE ERROR IS CONSISTENT WITH PRIVATE NAMESPACE CONFIGURATION REQUIRING ID MAPPINGS; THE CLI DOCUMENTS EXPLICIT MAP FLAGS AS CONFLICTING WITH `--userns`. DO NOT COMBINE THESE OPTIONS OR REPEAT THE PREVIOUS INVOCATION.

**Design implication:** The next decision must choose one supported CLI approach and derive the map in the rootless intermediate-ID space. Do not assume that removing `--userns` and supplying a map is automatically safe: the resulting map must keep container root off host UID/GID 1000, map the intended application identity correctly, remain within the subordinate ranges, and be reconciled with named-volume ownership semantics. The previously tested `--userns=nomap` bind-mount result is a scoped failure and must not be silently treated as proof for or against a named volume.

**Safety and side effects:** Only external documentation/source descriptions were reviewed. No host command, container, volume, image, network, directory, package, service, mapping or host configuration was changed. No runtime test was performed.

**Next gate — VOL-05-MAP-D:** design-only mapping plan review, no runtime execution. Compare the supported explicit-map CLI path against the required security and ownership invariants; include rootless intermediate-ID arithmetic, separate UID/GID maps, application UID/GID 1000, host-root avoidance, and named-volume ownership. If the design cannot be justified from exact release documentation and current evidence, stop and request a narrowly scoped local source/package inspection rather than guessing.

**Runtime-test accounting:** VOL-05-MAP-C is a read-only source/documentation review, not a runtime test. Count remains **4/5** since the v1.2 checkpoint; no five-test archive snapshot is triggered.

### 18.5.3 VOL-05-MAP-D — design-only explicit UID/GID mapping review (2026-11-08)

**Review type:** DESIGN / ARITHMETIC ONLY. NO RUNTIME EXECUTION OR RESOURCE CREATION.

**Question:** Can a full rootless UID/GID map be designed that keeps container root off host UID/GID 1000 while mapping the fixed application identity 1000:1000 to the host IDs that own the VOL-04 named volume?

**Baseline evidence:**
- Host user namespace map: parent namespace ID 0 → host ID 1000; parent namespace IDs 1–65536 → host IDs 100000–165535.
- `/etc/subuid` and `/etc/subgid`: `deck:100000:65536`.
- `podman unshare` map: namespace ID 0 → host ID 1000; namespace IDs 1–65536 → host IDs 100000–165535.
- VOL-04 named volume was created with requested UID/GID 1000:1000; `podman unshare stat` observed owner 1000:1000, mode 755. Under the unshare map, that corresponds to actual host UID/GID 100999:100999.
- VOL-04 container creation did not succeed; there is no evidence yet of container-visible volume ownership or application write access.

**Candidate full mapping (DESIGN ONLY):**

Use the same five disjoint ranges independently for UID and GID:

| Container ID | Parent-user-namespace ID | Count | Actual host IDs |
|---:|---:|---:|---:|
| 0 | 1 | 1 | 100000 |
| 1 | 2 | 998 | 100001–100998 |
| 999 | 1001 | 1 | 101000 |
| 1000 | 1000 | 1 | 100999 |
| 1001 | 1002 | 64535 | 101001–165535 |

Equivalent mapping segments for each of UID and GID are:

- `0:1:1`
- `1:2:998`
- `999:1001:1`
- `1000:1000:1`
- `1001:1002:64535`

**Arithmetic and invariant checks:**

1. Container IDs are covered contiguously from 0 through 65535. Segment sizes sum to 65,536, exactly the available subordinate range size.
2. Parent namespace IDs are covered without overlap from 1 through 65,536. No segment maps to parent namespace ID 0, which is the Deck user's identity in the rootless parent namespace.
3. Container UID/GID 0 maps to parent namespace ID 1, which maps to actual host UID/GID 100000. Container root therefore does not map to host root or the Deck account.
4. Container UID/GID 1000 maps to parent namespace ID 1000, which maps to actual host UID/GID 100999. This matches the host ownership inferred from the VOL-04 `podman unshare stat` result.
5. The map is non-linear around container IDs 999 and 1000 by design: container 999 maps to parent ID 1001, while container 1000 maps to parent ID 1000. Both source and target ranges remain disjoint. This preserves the required application identity mapping without mapping container root to the Deck user.
6. The UID and GID maps must be specified separately and must have the same arithmetic if the application is to run as UID/GID 1000:1000.

**CLI design direction:** The explicit-map interface would use repeated `--uidmap` and `--gidmap` entries for the five segments above. It must not also specify `--userns=private` or `--userns=nomap`. This is a proposed argument model only; no command is approved or supplied for execution.

**Named-volume compatibility reasoning:** VOL-04's `podman unshare stat` result is consistent with the candidate application mapping: both resolve application ID 1000 to host ID 100999. That establishes arithmetic compatibility only. It does not prove that Podman 6.0.2 accepts this exact multi-segment map, that the volume mount is presented with the expected owner inside the container, or that application UID/GID 1000 can write it.

**Security and completeness limitations:**
- The candidate maps all IDs 0–65535, but IDs above 65535 remain unmapped. The pinned image/application must be checked for file owners, supplementary groups, service identities or runtime behavior requiring IDs outside this range.
- Container root maps to subordinate host ID 100000, not to host root. This is the intended rootless boundary; it does not mean container root is harmless inside the container or replace capability/seccomp/no-new-privileges controls.
- Host IDs 100000–165535 are subordinate identities, not ordinary host accounts. The host-side volume path and backup/restore behavior must continue to be handled through the correct rootless namespace, not by assuming ordinary host ownership display.
- The non-monotonic split around ID 1000 is arithmetically valid, but exact Podman 6.0.2 parser/engine acceptance has not been demonstrated locally.
- Exact v6.0.2-tagged source review remained incomplete in VOL-05-MAP-C. This candidate must not be treated as a release-verified or runtime-validated map.

**Result:** VOL-05-MAP-D DESIGN COMPLETE — A CONSISTENT FULL-RANGE CANDIDATE EXISTS ON PAPER. It maps container root to host 100000 and application UID/GID 1000:1000 to host 100999:100999, using the available subordinate ranges. The design is NOT approved for execution and volume write compatibility remains unproven.

**Next gate — VOL-05-MAP-E:** completed as a read-only local CLI/image-cache check. The installed executable reports Podman 6.0.2 (API 6.0.2, Go 1.26.5-X:nodwarf5, Git commit `b28edb9ad70ce4317dc762ee9ce0a6d081d154e9`, built 2026-08-06, linux/amd64). Local `podman create --help` exposes `--uidmap strings` and `--gidmap strings`, as well as `--userns string`; this confirms the flags exist and are declared as string-valued options, but help output alone does **not** prove that repeated entries are parsed as intended, that the candidate's non-monotonic segments are accepted, or how the engine validates rootless intermediate IDs. The candidate map therefore remains unverified by the installed parser/engine.

The pinned Compose application reference `ghcr.io/odysseus-dev/odysseus:latest` was **not cached** according to `podman image exists`. No pull was attempted. Consequently, no application-image ownership, configured user, supplementary-group or filesystem-ID inventory was possible. The previously inspected cached Python probe image remains distinct from the application image and cannot establish the latter's numeric ownership requirements.

**Result:** VOL-05-MAP-E COMPLETE — CLI OPTION PRESENCE CONFIRMED; PARSER/ENGINE ACCEPTANCE AND APPLICATION IMAGE ID INVENTORY NOT ESTABLISHED. The candidate full-range map remains design-only. No basis exists to claim that it can be instantiated or that the Odysseus image fits within IDs 0–65535.

**Next gate — VOL-05-MAP-F:** Stage A read-only preflight has passed and is recorded in §18.5.5. The user explicitly approved the exact MAP-F sequence on 2026-11-08, with the condition that Stage B not run until Stage A results were reviewed. That review is complete; the approval condition is satisfied. Proceed only with Stage B's exact `podman create` command using the cached Python image ID, five UID and five GID map segments, `--pull=never`, `--network=none`, read-only root, dropped capabilities, no-new-privileges, and `--user=1000:1000`; omit `--userns`. Review the create result before Stage C start/attach. If creation fails, preserve the exact error and go directly to the approved cleanup/absence checks; do not alter maps or retry. Application-image numeric ownership remains a separate unresolved gate; do not pull `latest`. Do not modify host settings or touch protected resources.

**Runtime-test accounting:** VOL-05-MAP-E is a read-only inspection, not a runtime test. Count remains **4/5** since the v1.2 checkpoint; no archive snapshot is triggered.


### 18.5.4 VOL-05-MAP-E — read-only local CLI and image-cache verification (2026-11-08)

**Review type:** READ-ONLY STEAMOS HOST / PODMAN CLI AND LOCAL IMAGE-METADATA CHECK. NO RUNTIME EXECUTION OR RESOURCE CREATION.

**Question:** Does the installed Podman 6.0.2 CLI expose the explicit UID/GID mapping options, and is the pinned Odysseus application image locally available for numeric ownership inspection?

**Why this review is new:** MAP-D established only arithmetic consistency. This review checks the actual installed executable's version/build identity, its local option declarations, and the local cache state of the pinned application image. It does not repeat the earlier generic help/configuration review: the command output records the exact version/build and specifically inspects the selected option declarations and exact application image reference.

**Environment:** SteamOS host, rootless Podman, linux/amd64.

**Exact command executed:**
```bash
echo "===== VOL-05-MAP-E: LOCAL READ-ONLY VERIFICATION ====="

APP_IMAGE="ghcr.io/odysseus-dev/odysseus:latest"

echo
echo "===== 1. INSTALLED PODMAN VERSION ====="
podman --version
podman version

echo
echo "===== 2. LOCAL UID/GID MAP OPTION DECLARATIONS ====="
podman create --help | grep -n -A 3 -B 2 -E -- '--uidmap|--gidmap|--userns'

echo
echo "===== 3. APPLICATION IMAGE CACHE STATUS ====="
if podman image exists "$APP_IMAGE"; then
    echo "CACHED: $APP_IMAGE"
    echo
    echo "===== 4. APPLICATION IMAGE CONFIG METADATA ====="
    podman image inspect "$APP_IMAGE" \
      --format 'ID={{.Id}}
OS={{.Os}}
ARCH={{.Architecture}}
USER={{.Config.User}}
ENTRYPOINT={{json .Config.Entrypoint}}
CMD={{json .Config.Cmd}}
DIGESTS={{json .RepoDigests}}'
else
    echo "NOT CACHED: $APP_IMAGE"
    echo "No pull or download attempted."
fi

echo
echo "===== VOL-05-MAP-E LOCAL READ-ONLY CHECK COMPLETE ====="
```

**Actual output:**
```text
===== VOL-05-MAP-E: LOCAL READ-ONLY VERIFICATION =====

===== 1. INSTALLED PODMAN VERSION =====
podman version 6.0.2
Client:       Podman Engine
Version:      6.0.2
API Version:  6.0.2
Go Version:   go1.26.5-X:nodwarf5
Git Commit:   b28edb9ad70ce4317dc762ee9ce0a6d081d154e9
Built:        Thu Aug  6 03:22:57 2026
OS/Arch:      linux/amd64

===== 2. LOCAL UID/GID MAP OPTION DECLARATIONS =====
58-      --gidmap strings                           GID map to use for the user namespace
60-      --uidmap strings                           UID map to use for the user namespace
156-      --userns string                            User namespace to use

===== 3. APPLICATION IMAGE CACHE STATUS =====
NOT CACHED: ghcr.io/odysseus-dev/odysseus:latest
No pull or download attempted.

===== VOL-05-MAP-E LOCAL READ-ONLY CHECK COMPLETE =====
(deck@Laco ~)$
```

**Observed result:**
- `podman --version`: `podman version 6.0.2`.
- `podman version`: API 6.0.2; Go `1.26.5-X:nodwarf5`; Git commit `b28edb9ad70ce4317dc762ee9ce0a6d081d154e9`; build date 2026-08-06; OS/Arch `linux/amd64`.
- `podman create --help` exposes `--gidmap strings`, `--uidmap strings`, and `--userns string`.
- `ghcr.io/odysseus-dev/odysseus:latest` is not cached. The conditional branch did not run `podman image inspect`; no image pull/download was attempted.
- The user-provided transcript does not include a separately captured shell exit status. Do not infer an overall exit code from the final banner.

**Interpretation and evidence limits:**
1. Installed version/build identity is directly confirmed.
2. The option declarations confirm that the installed CLI exposes UID/GID map options. The help's `strings` type label is not sufficient evidence that five repeated options are accepted and applied as five disjoint mappings; no parser/engine execution occurred.
3. The presence of `--userns` alongside explicit map options does not imply they should be combined. MAP-C's documented incompatibility remains in force: the candidate explicit-map route must omit `--userns`.
4. No claim is made about rootless intermediate-ID interpretation, exact map acceptance, or runtime namespace contents. Those require a separately approved runtime probe or exact-release source evidence.
5. The application image is absent from the local cache. No image ownership, configured user, supplementary groups or file-owner range was inspected. Do not pull the mutable `:latest` tag as part of this audit without separate approval and a digest-pinned provenance plan.
6. No container, volume, network, directory, package, service, image or host configuration was created or changed.

**Result:** VOL-05-MAP-E COMPLETE — CLI OPTION PRESENCE CONFIRMED; PARSER/ENGINE ACCEPTANCE AND APPLICATION IMAGE ID INVENTORY NOT ESTABLISHED. The MAP-D candidate remains design-only and not runtime-validated.

**Next gate — VOL-05-MAP-F:** prepare an exact disposable runtime-probe proposal using only the already cached Python probe image and new unique temporary names. It must test explicit UID/GID mapping acceptance and resulting namespace identity, use all five segments for each map, omit `--userns`, disable image pulling, avoid protected resources, and include exact preflight, failure handling, cleanup and independent absence verification. Present the complete proposal for separate approval; do not execute it. Application-image numeric ownership remains a separate unresolved gate.
### 18.5.5 VOL-05-MAP-F — Stage A read-only preflight (2026-11-08)

**Review type:** READ-ONLY STEAMOS HOST / ROOTLESS PODMAN PREFLIGHT. NO CONTAINER CREATION OR RUNTIME EXECUTION.

**Question:** Are the exact installed Podman version, cached probe image identity and unique temporary container name ready for the previously proposed explicit UID/GID mapping experiment?

**Approval and sequencing:** The user explicitly approved the exact VOL-05-MAP-F proposal, but instructed that Stage B must not execute until Stage A results had been reviewed. This section records Stage A only. Stage A passed; the conditional hold is now satisfied. The approved Stage B create operation may proceed as the next separately staged action. Stage C start/attach remains subsequent to review of the Stage B create result.

**Environment:** SteamOS host, rootless Podman, linux/amd64.

**Exact command executed:**
```bash
echo "===== VOL-05-MAP-F: READ-ONLY PREFLIGHT ====="

IMAGE_ID="sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5"

CONTAINER_NAME="odysseus-vol05-mapf-20261108"

echo
echo "===== 1. VERIFY PODMAN VERSION ====="
podman --version

echo
echo "===== 2. VERIFY EXACT CACHED IMAGE ====="
podman image exists "$IMAGE_ID" \
  && echo "PASS: exact image exists locally" \
  || echo "FAIL: exact image unavailable"

echo
echo "===== 3. VERIFY TEMPORARY NAME ====="
if podman container exists "$CONTAINER_NAME"; then
    echo "FAIL: temporary container name already exists"
else
    echo "PASS: temporary container name available"
fi

echo
echo "===== 4. VERIFY IMAGE ID ====="
podman image inspect "$IMAGE_ID" \
  --format 'ID={{.Id}} OS={{.Os}} ARCH={{.Architecture}}'

echo
echo "===== VOL-05-MAP-F PREFLIGHT COMPLETE ====="
```

**Actual output:**
```text
===== VOL-05-MAP-F: READ-ONLY PREFLIGHT =====

===== 1. VERIFY PODMAN VERSION =====
podman version 6.0.2

===== 2. VERIFY EXACT CACHED IMAGE =====
PASS: exact image exists locally

===== 3. VERIFY TEMPORARY NAME =====
PASS: temporary container name available

===== 4. VERIFY IMAGE ID =====
ID=b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5 OS=linux ARCH=amd64

===== VOL-05-MAP-F PREFLIGHT COMPLETE =====
(deck@Laco ~)$
```

**Observed result:**
- Podman reports version `6.0.2`.
- `podman image exists` returned success for the exact requested image ID `sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`.
- The exact temporary container name `odysseus-vol05-mapf-20261108` was available.
- `podman image inspect` returned the expected full image ID, OS `linux` and architecture `amd64`.
- The transcript contains no separately captured overall shell exit status; do not infer one from the completion banner.

**Interpretation and evidence limits:**
1. All four Stage A acceptance checks passed. The exact image and name prerequisites are satisfied.
2. This is a read-only preflight, not a runtime mapping test. It does not demonstrate repeated `--uidmap`/`--gidmap` parser acceptance, namespace creation, effective UID/GID, or volume writability.
3. No image pull/download, container creation/start, volume/network/directory creation, package/service change or host configuration modification occurred.
4. The existing protected resources were not targeted.

**Result:** VOL-05-MAP-F STAGE A COMPLETE — PREFLIGHT PASSED. Runtime-test count remains **4/5** since the v1.2 archive checkpoint. No five-test archive snapshot is triggered by this read-only preflight.

**Next action — Stage B:** The user's explicit approval of the exact proposed MAP-F sequence was conditional only on reviewing Stage A first. That review is now complete and all checks passed. Run the previously approved Stage B `podman create` command exactly as proposed. Do not start/attach the container in the same step; first inspect the create result. If creation fails, do not revise or retry the map; preserve the exact error and proceed to exact cleanup and independent absence verification. Application-image numeric ownership remains a separate unresolved gate.

### 18.5.6 VOL-05-MAP-F — explicit UID/GID mapping runtime validation (2026-11-08)

**Status:** PASS — exact explicit mapping accepted and verified at runtime; no volume attached.

**Stage B — creation:** Podman create returned container ID cdff61acbc90e336042b94f819583a77bde4bd33a94871a4d8f8d46620ca7fe4 for odysseus-vol05-mapf-20261108, using the exact cached Python image ID, all five UID/GID map entries, no --userns, no network, read-only root, all capabilities dropped, no-new-privileges and user 1000:1000.

**Stage B2 — inspection:** Container existed and remained Created / not running. Inspection confirmed exact image ID, Config.User=1000:1000, NetworkMode=none, ReadonlyRootfs=true, SecurityOpt=no-new-privileges, no mounts, and no added capabilities. UID and GID mappings were both normalized to:
~~~text
0:1:999
999:1001:1
1000:1000:1
1001:1002:64535
~~~
This is equivalent to the five submitted segments because the adjacent first two segments were merged.

**Stage C — runtime:** podman start --attach succeeded. Process reported UID 1000 and GID 1000. Both /proc/self/uid_map and /proc/self/gid_map returned:
~~~text
         0          1        999
       999       1001          1
      1000       1000          1
      1001       1002      64535
~~~
PROBE_EXIT_CODE=0; final container state was Exited (0). Under the recorded rootless parent map, container ID 0 resolves to host 100000 and container ID 1000 resolves to host 100999. This matches the intended identity arithmetic.

**Stage D — cleanup:** The exact full container ID was compared before removal. podman rm succeeded. Both podman container exists and a full-ID listing independently confirmed absence. Cached image retained; no volume or network created.

**Evidence boundary:** This proves parser/engine acceptance, private namespace creation, runtime UID/GID and map contents for this exact invocation. It does not prove volume ownership or write/readback, application-image UID requirements, supplementary groups or IDs above 65535. The probe used no mounts. Exact commands and stage outputs are preserved in §11.

**Result:** VOL-05-MAP-F COMPLETE — PASS. At the time of the v3.20 checkpoint, runtime-test count reached 5/5 since v1.2. The unchanged v3.20 checkpoint snapshot was subsequently created and verified; current counter is 0/5 since v3.20.


### 18.5.7 VOL-05-MAP-F — complete executed shell wrappers (transcript supplement)

This supplement preserves the complete shell blocks as supplied by the user, including headings, status capture and completion markers. It supplements §11's test record; it does not change the observed result or the v3.20 archive snapshot.

**Stage B — exact executed command:**
~~~bash
echo "===== VOL-05-MAP-F: CREATE EXPLICIT-MAP PROBE ====="

IMAGE_ID="sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5"

CONTAINER_NAME="odysseus-vol05-mapf-20261108"

podman create \
  --pull=never \
  --name "$CONTAINER_NAME" \
  --uidmap 0:1:1 \
  --uidmap 1:2:998 \
  --uidmap 999:1001:1 \
  --uidmap 1000:1000:1 \
  --uidmap 1001:1002:64535 \
  --gidmap 0:1:1 \
  --gidmap 1:2:998 \
  --gidmap 999:1001:1 \
  --gidmap 1000:1000:1 \
  --gidmap 1001:1002:64535 \
  --network=none \
  --read-only \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  --user=1000:1000 \
  "$IMAGE_ID" \
  python -c '
import os

print("===== PROCESS IDENTITY =====")
print("UID:", os.getuid())
print("GID:", os.getgid())

print()
print("===== UID MAP =====")
print(open("/proc/self/uid_map").read())

print("===== GID MAP =====")
print(open("/proc/self/gid_map").read())
'

echo
echo "===== CONTAINER CREATED ====="
~~~

**Stage B2 — exact executed command:**
~~~bash
echo "===== VOL-05-MAP-F: POST-CREATE READ-ONLY INSPECTION ====="

CONTAINER_NAME="odysseus-vol05-mapf-20261108"

echo
echo "===== 1. VERIFY CONTAINER EXISTS ====="
podman container exists "$CONTAINER_NAME" \
  && echo "PASS: container exists" \
  || echo "FAIL: container missing"

echo
echo "===== 2. INSPECT CONTAINER CONFIGURATION ====="
podman inspect "$CONTAINER_NAME"

echo
echo "===== 3. VERIFY CONTAINER STATE ====="
podman ps -a --filter "name=$CONTAINER_NAME" \
  --format 'ID={{.ID}} NAME={{.Names}} STATUS={{.Status}}'

echo
echo "===== POST-CREATE INSPECTION COMPLETE ====="
~~~

**Stage C — exact executed command:**
~~~bash
echo "===== VOL-05-MAP-F: STAGE C — RUNTIME NAMESPACE PROBE ====="

CONTAINER_NAME="odysseus-vol05-mapf-20261108"

echo
echo "===== 1. CONFIRM CREATED STATE ====="
podman ps -a --filter "name=$CONTAINER_NAME" \
  --format 'ID={{.ID}} NAME={{.Names}} STATUS={{.Status}}'

echo
echo "===== 2. START AND ATTACH TO PROBE ====="
set +e
podman start --attach "$CONTAINER_NAME"
PROBE_RC=$?
set -e

echo
echo "===== 3. CAPTURE PROBE EXIT STATUS ====="
echo "PROBE_EXIT_CODE=$PROBE_RC"

echo
echo "===== 4. CAPTURE FINAL CONTAINER STATE ====="
podman ps -a --filter "name=$CONTAINER_NAME" \
  --format 'ID={{.ID}} NAME={{.Names}} STATUS={{.Status}}'

echo
echo "===== STAGE C COMPLETE — NO CLEANUP PERFORMED ====="
~~~

**Stage D — exact executed command:**
~~~bash
echo "===== VOL-05-MAP-F: STAGE D — EXACT PROBE CLEANUP ====="

CONTAINER_NAME="odysseus-vol05-mapf-20261108"
EXPECTED_ID="cdff61acbc90e336042b94f819583a77bde4bd33a94871a4d8f8d46620ca7fe4"

echo
echo "===== 1. VERIFY TARGET ID BEFORE REMOVAL ====="
ACTUAL_ID="$(podman inspect --format '{{.Id}}' "$CONTAINER_NAME")"
echo "EXPECTED_ID=$EXPECTED_ID"
echo "ACTUAL_ID=$ACTUAL_ID"

if [ "$ACTUAL_ID" != "$EXPECTED_ID" ]; then
  echo "STOP: container ID mismatch; nothing removed"
  exit 1
fi

echo
echo "===== 2. REMOVE EXACT CONTAINER ====="
podman rm "$CONTAINER_NAME"

echo
echo "===== 3. VERIFY CONTAINER NAME ABSENT ====="
if podman container exists "$CONTAINER_NAME"; then
  echo "FAIL: container still exists"
  exit 1
else
  echo "PASS: container name absent"
fi

echo
echo "===== 4. VERIFY CONTAINER ID ABSENT ====="
if podman ps -a --no-trunc --format '{{.ID}}' | grep -Fxq "$EXPECTED_ID"; then
  echo "FAIL: container ID still exists"
  exit 1
else
  echo "PASS: container ID absent"
fi

echo
echo "===== STAGE D COMPLETE ====="
~~~

**Transcript provenance:** These are the complete commands the user supplied and ran in this conversation. Stage B2 inspection output is intentionally summarized to relevant fields in §11 because the raw inspect JSON is lengthy; the complete output remains in the conversation transcript. No command was run as part of this documentation supplement.

### 18.5.8 VOL-05-MAP-G — Stage A read-only preflight (2026-11-08)

**Status:** Stage A PASS. This is a read-only preflight and does not increment the runtime-test counter.

**Exact executed command:** The user supplied and executed the Stage A wrapper for image ID `sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`, container name `odysseus-vol05-mapg-20261108` and volume name `odysseus-vol05-mapg-20261108`. The wrapper checked Podman version, exact image presence/metadata, name availability and current rootless UID/GID maps.

**Observed output:**
- Podman version: `6.0.2`.
- Exact image exists locally; inspect returned full ID `b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`, OS `linux`, architecture `amd64`.
- Proposed container name was available.
- Proposed volume name was available.
- Rootless UID map:
~~~text
         0       1000          1
         1     100000      65536
~~~
- Rootless GID map was identical.
- Completion banner: `STAGE A COMPLETE — NO RESOURCES CREATED`.

**Interpretation:** All six preflight checks passed. The Podman version, cached image identity/platform, unique names and parent UID/GID mappings match the assumptions required for the MAP-F-validated explicit-map probe. This does not establish named-volume ownership or application-identity write/readback; those remain the purpose of the next runtime gate.

**Safety/evidence boundary:** No container, volume, network or directory was created; no image was pulled; no package, service or host configuration changed. The exact preflight is read-only. Runtime-test count remains **0/5 since the unchanged v3.20 archive checkpoint**.

**Next action — Stage B (not yet authorized):** After separate explicit user approval, create only the disposable named volume and stopped probe container using the exact cached image, the five MAP-F-validated UID/GID map segments, `--network=none`, read-only container root, all capabilities dropped, no-new-privileges, UID/GID 1000:1000, and the new volume mounted read/write at `/probe`. Do not start the container in Stage B. Inspect both resources before any runtime execution. If either creation command fails, stop and preserve the exact state/error; do not improvise retries or cleanup without first checking resource identity.

### 18.5.9 VOL-05-MAP-G — Stage B resource creation (2026-11-08)

**Status:** Stage B PASS — disposable named volume and stopped probe container created. Container was not started. Stage B2 read-only inspection is next.

**Exact executed command:** The user executed the previously supplied Stage B wrapper. It used:
- Image: `sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`
- Volume: `odysseus-vol05-mapg-20261108`, created with `podman volume create --uid 1000 --gid 1000`.
- Container: `odysseus-vol05-mapg-20261108`.
- The five explicit UID mappings and identical five GID mappings validated in MAP-F.
- `--pull=never`, `--network=none`, `--read-only`, `--cap-drop=ALL`, `--security-opt=no-new-privileges`, `--user=1000:1000`.
- The new named volume mounted read/write at `/probe`.
- Container command was the bounded Python identity/write/readback probe, but it has **not** executed because the container was not started.

**Observed output:**
~~~text
===== 1. CREATE NAMED VOLUME =====
odysseus-vol05-mapg-20261108

===== 2. CREATE STOPPED PROBE CONTAINER =====
61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30

===== STAGE B COMPLETE — CONTAINER NOT STARTED =====
~~~
The full container ID is `61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30`.

**Interpretation:** Both resource-creation commands returned success. This establishes that the named volume was created and Podman accepted the stopped container configuration with the explicit maps and volume mount. It does not yet prove that the container's effective mount, namespace maps, process identity, volume ownership or write/readback behavior match the intended design. Those require Stage B2 inspection and Stage C runtime execution.

**Safety/evidence boundary:** The only resources intentionally created were the named volume and the stopped probe container listed above. The container was not started. No image pull was requested; no network, package, service or host configuration was changed. Do not run Stage C until Stage B2 inspection is reviewed. Do not remove either resource until exact identities and cleanup conditions are checked.

**Runtime-test accounting:** Stage B is a setup stage of VOL-05-MAP-G, not the runtime probe. Counter remains **0/5 since the unchanged v3.20 archive checkpoint**.

**Stage B2 disposition:** Completed; see §18.5.10. The read-only inspection matched the expected container identity, Created/stopped state, cached image, explicit maps, restricted security configuration and read/write /probe named-volume mount. Volume metadata reports UID/GID 1000:1000, MountCount 0 and NeedsCopyUp true. These metadata fields do not demonstrate application-process write access.

### 18.5.10 VOL-05-MAP-G — Stage B2 read-only inspection (2026-11-08)

**Status:** PASS — inspected configuration matches the approved disposable probe design. The container remains stopped; no runtime code executed.

**Exact executed command:** The user executed the Stage B2 read-only wrapper against container ID `61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30`, container name `odysseus-vol05-mapg-20261108`, and volume name `odysseus-vol05-mapg-20261108`. The wrapper queried identity by ID and name, all-container state, complete `podman inspect`, `podman volume inspect`, and `podman volume exists`. It did not start, stop, modify or remove either resource.

**Observed results:**

| Check | Observed result |
|---|---|
| ID/name resolution | Both resolve to the exact expected full ID and name |
| Container state | `Created`; `Running=false`; `Pid=0`; no start or finish timestamp |
| Image | Exact cached image ID `sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`; digest `sha256:d44b1254cb92329418d164b22b20d86bbd3869d48e80e09e476531a409a728bb` |
| Configured process | `User=1000:1000`; command is the bounded Python identity/stat/write/fsync/readback probe |
| UID/GID maps | CreateCommand records the five MAP-F-validated segments for each; normalized inspect maps coalesce adjacent segments and preserve container ID 1000 → parent namespace ID 1000 |
| Network | `none`; no published ports |
| Root filesystem | Read-only |
| Capabilities | `--cap-drop=ALL`; inspect lists the dropped capability set |
| Privilege escalation | `no-new-privileges` |
| Privileged/restart settings | `Privileged=false`; restart policy `no` |
| Volume mount | Exact named volume at `/probe`, read/write, `rprivate`, `nosuid`, `nodev`, `rbind` |
| Volume metadata | Driver `local`; UID/GID `1000:1000`; `MountCount=0`; `NeedsCopyUp=true`; volume exists |

**Interpretation:**

1. Stage B2 confirms that the exact stopped container contains the intended image, command, process identity, mapping configuration, network isolation, read-only root and restricted security settings.
2. The normalized ID map is a compact representation of adjacent segments from the original five-segment CreateCommand. It retains the intended mapping for container UID/GID 1000.
3. Podman reports the volume's configured UID/GID as 1000:1000. This is volume metadata, not proof that the process inside this user namespace sees a writable directory.
4. `MountCount=0` and `NeedsCopyUp=true` are recorded as metadata observations. They do not override the container inspection's configured /probe mount and do not prove successful runtime access.
5. The Python probe is present in the container command but has not executed. Directory ownership, file ownership, write/readback and host-side `podman unshare` ownership verification remain untested.

**Safety and side effects:** Read-only Podman inspection only. Both resources remain present and unchanged; the container remains stopped. No image pull, network, package, service or host configuration change. The user-provided wrapper did not report individual command exit codes; all inspection output and the final completion marker were produced.

**Runtime-test accounting:** Stage B2 is a read-only inspection, not a runtime test. Counter remains **0/5 since the unchanged v3.20 archive checkpoint**.

**Stage C disposition:** Completed — PASS; see §18.5.11. The process ran as UID/GID 1000:1000; /probe directory ownership was 1000:1000 mode 0755; bounded file write/readback matched; file ownership was 1000:1000 mode 0600; container exited 0 without OOM or runtime error. Host-side ownership through `podman unshare` and exact cleanup remain open. Installation remains unauthorized pending all required green lights.

### 18.5.11 VOL-05-MAP-G — Stage C runtime write/readback (2026-11-08)

**Status:** PASS — the application-identity named-volume write/readback probe succeeded in the exact disposable container.

**Question:** Does the MAP-F-validated explicit rootless UID/GID mapping expose the Podman named volume as writable by configured application identity 1000:1000, and does a bounded file write survive exact readback?

**Environment and prerequisites:** SteamOS host, rootless Podman 6.0.2; existing stopped container created in Stage B and inspected in Stage B2; exact container ID `61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30`; named volume `odysseus-vol05-mapg-20261108`; cached Python image and mapping recorded in §§18.5.8–18.5.10. Stage C is new because prior stages created and inspected resources but did not execute the probe.

**Exact command executed:**

```bash
echo "===== VOL-05-MAP-G: STAGE C — RUNTIME WRITE/READBACK PROBE ====="

CONTAINER_ID="61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30"

echo
echo "===== 1. START EXISTING PROBE CONTAINER ====="

set +e
podman start --attach "$CONTAINER_ID"
START_RC=$?

echo
echo "PODMAN_START_ATTACH_EXIT=$START_RC"

echo
echo "===== 2. INSPECT FINAL CONTAINER STATE ====="

podman inspect --format \
'ID={{.Id}}
STATUS={{.State.Status}}
RUNNING={{.State.Running}}
EXIT_CODE={{.State.ExitCode}}
OOM_KILLED={{.State.OOMKilled}}
ERROR={{.State.Error}}' \
"$CONTAINER_ID"

echo
echo "===== 3. CAPTURE CONTAINER LOGS ====="

podman logs "$CONTAINER_ID"
LOG_RC=$?

echo
echo "PODMAN_LOGS_EXIT=$LOG_RC"

echo
echo "===== STAGE C COMPLETE — NO CLEANUP ====="
```

**Actual output:**

```text
===== VOL-05-MAP-G: STAGE C — RUNTIME WRITE/READBACK PROBE =====

===== 1. START EXISTING PROBE CONTAINER =====
===== PROCESS IDENTITY =====
UID: 1000
GID: 1000

===== VOLUME DIRECTORY =====
Directory UID: 1000
Directory GID: 1000
Directory mode: 0o755

===== WRITE AND READBACK =====
Readback matches: True
File UID: 1000
File GID: 1000
File mode: 0o600

PODMAN_START_ATTACH_EXIT=0

===== 2. INSPECT FINAL CONTAINER STATE =====
ID=61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30
STATUS=exited
RUNNING=false
EXIT_CODE=0
OOM_KILLED=false
ERROR=

===== 3. CAPTURE CONTAINER LOGS =====
===== PROCESS IDENTITY =====
UID: 1000
GID: 1000

===== VOLUME DIRECTORY =====
Directory UID: 1000
Directory GID: 1000
Directory mode: 0o755

===== WRITE AND READBACK =====
Readback matches: True
File UID: 1000
File GID: 1000
File mode: 0o600

PODMAN_LOGS_EXIT=0

===== STAGE C COMPLETE — NO CLEANUP =====
```

**Observed result:**

| Check | Result |
|---|---|
| Process identity | UID 1000, GID 1000 |
| Mounted volume directory | UID 1000, GID 1000, mode 0755 |
| Bounded file write | Successful (probe completed) |
| Readback | `Readback matches: True` |
| Created file ownership | UID 1000, GID 1000 |
| Created file mode | 0600 |
| `podman start --attach` | Exit 0 |
| Final container state | `exited`, `Running=false` |
| Container exit code | 0 |
| OOM status | `OOM_KILLED=false` |
| Runtime error | Empty |
| Logs | Exit 0; independently repeat same successful probe output |

**Interpretation:** PASS for this exact disposable configuration. The named volume was usable by process identity 1000:1000 under the explicit MAP-F mapping; directory and proof-file ownership were correct as seen inside the container; bounded write/readback matched; file permissions were 0600. This closes the container-visible named-volume ownership/writeability question for this exact test.

**Limits:** This does not establish host-side translated ownership, persistence after container removal/recreation, behavior with the Odysseus image or its actual data tree, backup/restore, or the complete security architecture. The proof-file path/name was not printed in the supplied output and is therefore not inferred here. The supplied output does not independently identify fsync as a separate observation.

**Side effects and current state:** The exact disposable container was started and exited normally. It and its named volume remain present by explicit instruction in the Stage C wrapper; no cleanup was performed. No image pull, network, package, host setting, protected service or production project was changed. No restart was attempted.

**Runtime-test accounting:** Stage C counts as **1 completed runtime test out of 5** since the unchanged v3.20 archive checkpoint. Stages A and B2 are preflight/inspection; Stage B is resource setup, not a runtime test.

**Decision / next gate:** Continue to Stage D — read-only host-side ownership inspection through `podman unshare`. Inspect the exact volume mountpoint and its entries; identify the actual proof-file name from directory contents rather than guessing. Do not remove the container or volume until Stage D is reviewed. Installation remains unauthorized.


### 18.5.12 VOL-05-MAP-G — Stage D host-side ownership inspection (2026-11-08)

**Status:** PARTIAL overall. The rootless Podman user-namespace inspection succeeded and confirmed the exact volume directory and proof-file ownership/modes. The ordinary host-side directory listing was denied, so that view remains unavailable.

**Question:** After Stage C proved container-visible ownership and write/readback, what ownership and mode does the exact volume content show through the host's ordinary filesystem view and through `podman unshare`?

**Environment and prerequisites:** SteamOS host, rootless Podman 6.0.2; exact exited container ID `61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30`; named volume `odysseus-vol05-mapg-20261108`. Stage C completed the runtime probe. Stage D was read-only; no start, write, resource creation or cleanup was performed.

**Exact command executed:**

```bash
echo "===== VOL-05-MAP-G: STAGE D — HOST-SIDE OWNERSHIP ====="

VOLUME_NAME="odysseus-vol05-mapg-20261108"
CONTAINER_ID="61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30"

echo
echo "===== 1. VERIFY CONTAINER STATE ====="

podman inspect --format \
'ID={{.Id}} STATUS={{.State.Status}} RUNNING={{.State.Running}} EXIT={{.State.ExitCode}}' \
"$CONTAINER_ID"

echo
echo "===== 2. VERIFY VOLUME ====="

podman volume inspect "$VOLUME_NAME"

echo
echo "===== 3. RESOLVE EXACT VOLUME MOUNTPOINT ====="

MOUNTPOINT="$(podman volume inspect --format '{{.Mountpoint}}' "$VOLUME_NAME")"

printf 'MOUNTPOINT=%s\n' "$MOUNTPOINT"

test -n "$MOUNTPOINT" || {
  echo "FAIL: empty mountpoint"
  exit 1
}

echo
echo "===== 4. HOST VIEW — NUMERIC OWNERSHIP ====="

ls -lan "$MOUNTPOINT"

echo
echo "===== 5. PODMAN UNSHARE VIEW — DIRECTORY OWNERSHIP ====="

podman unshare stat -c \
'PATH=%n UID=%u GID=%g MODE=%a TYPE=%F' \
"$MOUNTPOINT"

echo
echo "===== 6. PODMAN UNSHARE VIEW — ALL PROBE ENTRIES ====="

podman unshare find "$MOUNTPOINT" \
  -mindepth 1 -maxdepth 2 \
  -printf 'UID=%U GID=%G MODE=%m TYPE=%y PATH=%p\n'

echo
echo "===== STAGE D COMPLETE — READ-ONLY ====="
```

**Actual output:**

```text
===== VOL-05-MAP-G: STAGE D — HOST-SIDE OWNERSHIP =====

===== 1. VERIFY CONTAINER STATE =====
ID=61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30 STATUS=exited RUNNING=false EXIT=0

===== 2. VERIFY VOLUME =====
[
     {
          "Name": "odysseus-vol05-mapg-20261108",
          "Driver": "local",
          "Mountpoint": "/home/deck/.local/share/containers/storage/volumes/odysseus-vol05-mapg-20261108/_data",
          "CreatedAt": "2026-11-08T22:46:47.430557203+01:00",
          "Labels": {},
          "Scope": "local",
          "Options": {},
          "UID": 1000,
          "GID": 1000,
          "MountCount": 0,
          "NeedsCopyUp": true,
          "LockNumber": 10
     }
]

===== 3. RESOLVE EXACT VOLUME MOUNTPOINT =====
MOUNTPOINT=/home/deck/.local/share/containers/storage/volumes/odysseus-vol05-mapg-20261108/_data

===== 4. HOST VIEW — NUMERIC OWNERSHIP =====
ls: cannot access '/home/deck/.local/share/containers/storage/volumes/odysseus-vol05-mapg-20261108/_data': Permission denied

===== 5. PODMAN UNSHARE VIEW — DIRECTORY OWNERSHIP =====
PATH=/home/deck/.local/share/containers/storage/volumes/odysseus-vol05-mapg-20261108/_data UID=1000 GID=1000 MODE=755 TYPE=directory

===== 6. PODMAN UNSHARE VIEW — ALL PROBE ENTRIES =====
UID=1000 GID=1000 MODE=600 TYPE=f PATH=/home/deck/.local/share/containers/storage/volumes/odysseus-vol05-mapg-20261108/_data/mapg-proof.txt

===== STAGE D COMPLETE — READ-ONLY =====
```

**Observed result:**

| Check | Result |
|---|---|
| Container state | `exited`, not running, exit code 0 |
| Volume metadata | Driver local; UID/GID 1000:1000; MountCount 0; NeedsCopyUp true |
| Resolved mountpoint | Exact expected volume `_data` path |
| Ordinary host `ls -lan` | `Permission denied`; no listing obtained |
| `podman unshare stat` on directory | UID/GID 1000:1000; mode 755; directory |
| `podman unshare find` | `mapg-proof.txt`, UID/GID 1000:1000; mode 600; regular file |

**Interpretation:** The `podman unshare` namespace view confirms the expected directory and proof-file ownership/modes and independently discovers the file created by Stage C. The host's ordinary listing failed with `Permission denied`; this is an access limitation in that view, not evidence that the volume or file is absent. Volume metadata UID/GID values are recorded but are not substituted for the failed host listing. Stage D is therefore PARTIAL overall: the namespace-view ownership check passed, while direct ordinary-host inspection was not obtained.

**Limits:** This does not establish ordinary host-visible numeric ownership, persistence across container recreation, production Odysseus image/data compatibility, backup/restore, or overall deployment security. No permission changes or alternate privileged inspection were attempted.

**Side effects and current state:** Read-only inspection only. Container remains exited; named volume and proof file remain present. No cleanup, restart, write, image pull, package, network, host setting or protected-project operation occurred.

**Runtime-test accounting:** Stage D is a read-only inspection, not a runtime test. Counter remains **1/5 since the unchanged v3.20 archive checkpoint**.

**Decision / next gate:** The rootless Podman namespace-view check is confirmed. Proceed only to a separately documented exact cleanup of this disposable container and named volume, then independently verify both resources are absent. Installation remains NOT AUTHORIZED.


### 18.5.13 VOL-05-MAP-G — exact disposable-resource cleanup (2026-11-08)

**Status:** PASS. The exact stopped probe container and exact named volume were removed, and each resource was independently verified absent.

**Question:** Can the disposable resources used by VOL-05-MAP-G be removed by exact identity, with no broad Podman cleanup, and can their absence be confirmed independently?

**Environment and prerequisites:** SteamOS host, rootless Podman 6.0.2. Stage C had completed with the container exited normally; Stage D had completed with a PARTIAL overall result. The approved cleanup scope was limited to:
- Container name: `odysseus-vol05-mapg-20261108`
- Container ID: `61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30`
- Named volume: `odysseus-vol05-mapg-20261108`

No other containers, volumes, images, networks or Podman storage were in scope.

**Exact command supplied for execution:**

```bash
echo "===== VOL-05-MAP-G: EXACT DISPOSABLE CLEANUP ====="

CONTAINER_NAME="odysseus-vol05-mapg-20261108"
CONTAINER_ID="61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30"
VOLUME_NAME="odysseus-vol05-mapg-20261108"

set -e

echo
echo "===== 1. PREFLIGHT — EXACT CONTAINER IDENTITY ====="

podman inspect --format \
'ID={{.Id}} NAME={{.Name}} STATUS={{.State.Status}} RUNNING={{.State.Running}}' \
"$CONTAINER_ID"

ACTUAL_ID="$(podman inspect --format '{{.Id}}' "$CONTAINER_NAME")"
ACTUAL_NAME="$(podman inspect --format '{{.Name}}' "$CONTAINER_ID")"
ACTUAL_STATUS="$(podman inspect --format '{{.State.Status}}' "$CONTAINER_ID")"
ACTUAL_RUNNING="$(podman inspect --format '{{.State.Running}}' "$CONTAINER_ID")"

test "$ACTUAL_ID" = "$CONTAINER_ID" || {
  echo "STOP: container ID mismatch"
  exit 1
}

test "$ACTUAL_NAME" = "$CONTAINER_NAME" || {
  echo "STOP: container name mismatch"
  exit 1
}

test "$ACTUAL_STATUS" = "exited" || {
  echo "STOP: container is not exited"
  exit 1
}

test "$ACTUAL_RUNNING" = "false" || {
  echo "STOP: container is running"
  exit 1
}

echo
echo "===== 2. PREFLIGHT — EXACT VOLUME ====="

podman volume inspect "$VOLUME_NAME"

ACTUAL_VOLUME="$(podman volume inspect --format '{{.Name}}' "$VOLUME_NAME")"

test "$ACTUAL_VOLUME" = "$VOLUME_NAME" || {
  echo "STOP: volume name mismatch"
  exit 1
}

echo
echo "===== 3. REMOVE EXACT STOPPED CONTAINER ====="

podman rm "$CONTAINER_ID"

echo
echo "===== 4. REMOVE EXACT NAMED VOLUME ====="

podman volume rm "$VOLUME_NAME"

echo
echo "===== 5. VERIFY CONTAINER ABSENCE ====="

set +e
podman container exists "$CONTAINER_NAME"
CONTAINER_EXISTS_RC=$?
set -e

printf 'CONTAINER_EXISTS_EXIT=%s\n' "$CONTAINER_EXISTS_RC"

test "$CONTAINER_EXISTS_RC" -eq 1 || {
  echo "FAIL: container absence not confirmed"
  exit 1
}

echo "PASS: exact container is absent"

echo
echo "===== 6. VERIFY VOLUME ABSENCE ====="

set +e
podman volume exists "$VOLUME_NAME"
VOLUME_EXISTS_RC=$?
set -e

printf 'VOLUME_EXISTS_EXIT=%s\n' "$VOLUME_EXISTS_RC"

test "$VOLUME_EXISTS_RC" -eq 1 || {
  echo "FAIL: volume absence not confirmed"
  exit 1
}

echo "PASS: exact named volume is absent"

echo
echo "===== CLEANUP COMPLETE — EXACT RESOURCES ONLY ====="
```

**Actual output supplied by the user:**

```text
===== VOL-05-MAP-G: EXACT DISPOSABLE CLEANUP =====

===== 1. PREFLIGHT — EXACT CONTAINER IDENTITY =====
ID=61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30 NAME=odysseus-vol05-mapg-20261108 STATUS=exited RUNNING=false

===== 2. PREFLIGHT — EXACT VOLUME =====
[
     {
          "Name": "odysseus-vol05-mapg-20261108",
          "Driver": "local",
          "Mountpoint": "/home/deck/.local/share/containers/storage/volumes/odysseus-vol05-mapg-20261108/_data",
          "CreatedAt": "2026-11-08T22:46:47.430557203+01:00",
          "Labels": {},
          "Scope": "local",
          "Options": {},
          "UID": 1000,
          "GID": 1000,
          "MountCount": 0,
          "NeedsCopyUp": true,
          "LockNumber": 10
     }
]

===== 3. REMOVE EXACT STOPPED CONTAINER =====
61f8eb161d7d2a4a8452ebadcfa0e108ef6ecaf53ad106f9f6762aca98acef30

===== 4. REMOVE EXACT NAMED VOLUME =====
odysseus-vol05-mapg-20261108

===== 5. VERIFY CONTAINER ABSENCE =====
CONTAINER_EXISTS_EXIT=1
PASS: exact container is absent

===== 6. VERIFY VOLUME ABSENCE =====
VOLUME_EXISTS_EXIT=1
PASS: exact named volume is absent

===== CLEANUP COMPLETE — EXACT RESOURCES ONLY =====
```

**Observed result:**

| Check | Result |
|---|---|
| Container identity preflight | Exact full ID and name matched |
| Container state preflight | `STATUS=exited`; `RUNNING=false` |
| Volume preflight | Exact expected named volume inspected; metadata recorded above |
| Container removal | `podman rm` returned the exact container ID |
| Volume removal | `podman volume rm` returned the exact volume name |
| Container absence | `podman container exists` returned exit code 1; PASS message printed |
| Volume absence | `podman volume exists` returned exit code 1; PASS message printed |

**Interpretation:** Both approved disposable resources were removed. The preflight identity and stopped-state checks passed before removal. Independent absence checks then confirmed that neither the exact container nor the exact named volume remained. The result is a cleanup PASS; it does not upgrade Stage D's PARTIAL host-view result or prove ordinary host-visible ownership.

**Side effects and current state:** Only the exact named container and exact named volume were removed. No image, network, unrelated container/volume, Podman storage, host configuration or protected project was changed. No package/image installation or application deployment occurred.

**Runtime-test accounting:** Cleanup is a resource-lifecycle operation, not a runtime test. The counter remains **1/5 since the unchanged v3.20 archive checkpoint**; no archive snapshot is due.

**Decision / next gate:** VOL-05-MAP-G's disposable resources are fully cleaned up. The next dependency is **Gate 6 — candidate mount allowlist**: review the canonical DR-02 storage contract and identify the exact candidate mounts and their access modes before proposing any new runtime experiment. Do not create a new container or volume until the mount-specific test design, read-only preflight and separate approval boundary are documented. Installation remains NOT AUTHORIZED.

### Latest continuation — 2026-11-08 (canonical audit v3.29)

VOL-05-MAP-G exact cleanup is complete — PASS. The exact container ID/name and stopped state were verified before removal; the exact named volume was inspected; `podman rm` and `podman volume rm` removed only those two resources. Independent `podman container exists` and `podman volume exists` checks each returned exit code 1, confirming absence. Stage D remains PARTIAL overall: the `podman unshare` view confirmed directory/file ownership and modes, but ordinary host `ls -lan` was denied. Cleanup does not upgrade that result. Runtime-test accounting remains **1/5 since the unchanged v3.20 archive checkpoint**. **Next gate: Gate 6 — candidate mount allowlist**, beginning with read-only reconciliation of the DR-02 storage contract and mount-specific access requirements. Installation remains **NOT AUTHORIZED**.

### 18.6 Installation authorization — user decision supersedes prior conditional rule (2026-12-16)

**Explicit user authorization:** The user stated: “from now installation is authorized if needed”. This decision supersedes the earlier conditional authorization rule recorded in the historical version of this section. Effective 2026-12-16, installation and the necessary scoped deployment actions are **AUTHORIZED**. No further approval is required for routine implementation steps that remain within the Odysseus direct-rootless-Podman deployment scope.

**Authorization boundaries:**

- Authorization covers the necessary Odysseus project directory, rootless Podman image pulls/builds where justified, Odysseus-owned named volumes/networks/containers, scoped configuration and manual lifecycle operations, plus bounded verification and rollback.
- It does not authorize privileged containers, broad host mounts, host Podman socket access, device access, host firewall/DNS/routing/kernel/systemd changes, boot autostart, provider credential access, or modifications to protected services/projects. Those remain excluded unless separately justified and explicitly approved.
- It does not convert any failed, partial, inconclusive, blocked or untested gate into PASS. Each unresolved gate continues to constrain the features and architecture that may safely be deployed.
- Prefer a restricted core application profile with high-authority Agent features disabled or removed over delaying all useful installation for capabilities that are not required for initial operation. Do not enable shell/Python/MCP/Cookbook or other high-authority surfaces until their controls are implemented and tested.
- If a required step would materially expand the approved scope or affect protected resources, stop and request a focused decision. Do not interpret this authorization as permission for unrelated host changes.

**Current disposition:** INSTALLATION AUTHORIZED — STAGED IMPLEMENTATION. Gate 6 remains OPEN; Gate 7 remains blocked/not accepted; ChromaDB 1.5.9 remains BLOCKED — DO NOT PULL OR RUN. The source/build baseline also requires reconciliation because the active upstream `dev` head reviewed on 2026-12-12 is 236 commits ahead of the historical Phase 1.4 pin. These are technical blockers for the affected design/features, not a reason to ignore the user's authorization or to claim the gates passed.
### 18.7 New ChatGPT session opening instruction

The first assistant action in a new conversation should be:

1. Open this canonical document and parent README.
2. Read §18 (handoff), §12 (open gates), §11 (completed tests), and §15 (repeat criteria).
3. Confirm the current version and latest archived snapshot.
4. State the next open test and why it is new.
5. Do not ask the user to repeat recorded baseline output.
6. Do not propose commands until the scope and approval boundary are clear.

---

### 18.8 Gate 6 — MOUNT-02-REVIEW-01: candidate mount allowlist source reconciliation (2026-11-09)

**Review type:** READ-ONLY SOURCE REVIEW at the exact Phase 1.4 source pin. No Steam Deck commands, runtime execution, mount, volume, container, image pull, build, package or host change was performed.

**Question:** Which upstream application paths require persistence, which candidate mounts are justified for the initial restricted profile, and is there a concrete read-only Inspector mount to test?

**Pinned source:** `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`.

**Files reviewed and blob SHAs:**

| File | Blob SHA | Relevance |
|---|---|---|
| `src/constants.py` | `6868e4549c3bb01a4c8ae87ce1c19243ee164b82` | Defines `DATA_DIR`, persisted file/directory constants, `AGENT_WORKSPACE_DIR`, and optional cache/attachment overrides |
| `src/runtime_paths.py` | `9a8ffe7f972cb31fdd69078ec00100a3c47ca517` | Defines app-root and default data-root behavior |
| `src/app_initializer.py` | `23fdc68ad11161b5ca71138b80dcbfa46de1df0d` | Creates data subdirectories and validates the canonical Agent workspace child |
| `core/database.py` | `1c9fd2d98320d071a263f9b7ae1b29eca4847562` | Creates/initializes persistent database state beneath `DATA_DIR` |
| `src/tool_execution.py` | `f31728e9706478d62cf6fd21a7bdb8a9095b6f1b` | Defines workspace execution context and distinguishes workspace cwd from a shell sandbox |
| `src/agent_tools/filesystem_tools.py` | `46ea9a98955d04fe9605aac01e27a6b4d6ec7d9e` | Implements file-tool reads/writes; path restrictions are application logic, not a mount boundary |
| `src/mail_attachment_paths.py` | `a2eb9c912ce93f823e757e38526e262817f2db3b` | Attachment path contract |
| `routes/font_routes.py` | `fbfd2045891ee9c43fe88e13a269a08be5767787` | Reads custom fonts from the image/source tree |
| `specs/persistence.md` | `50249841b99d83321f67518ec26f7e29c5b28c88` | Persistence inventory and startup migration behavior |
| `specs/runtime.md` | `9295f27f3fc3f4b88af06f4fc995df1f130e7178` | Runtime ownership of logging, static assets and managers |
| `docker-compose.yml` | `cd31f2c5438d144c83749cba5d3792163ec434b4` | Upstream default mounts; reviewed as source context, not adopted as the target profile |

**Source-derived findings**

1. `src.constants.DATA_DIR` is the common root for the application database, auth/session state, app encryption key, settings, integrations, vault, uploads, personal documents, generated media, logs, caches and other persistent stores. For the proposed container profile, `ODYSSEUS_DATA_DIR` must resolve to `/app/data`; `DATABASE_URL` must resolve to the same root, specifically `/app/data/app.db`. A second data root is not acceptable.
2. The source defines `AGENT_WORKSPACE_DIR` as `DATA_DIR/agent_workspace`. `create_directories()` creates this as a real directory, rejects a symlink/non-directory at that entry, and attempts mode `0700`. It is a child of the sensitive application-state volume, not an independent host workspace or an independent trust boundary.
3. The source file-tool path resolvers are application-level confinement. The execution source explicitly describes the shell as starting in the workspace while **not being sandboxed**. Therefore neither the workspace directory nor file-tool path filtering permits shell/Python access to be treated as confined. Shell, arbitrary Python and any equivalent execution route must remain disabled or independently brokered before a deployment can be accepted.
4. `app.py` and the runtime specification place the primary application log under `DATA_DIR/logs`. A separate `/app/logs` mount is not required by the reviewed primary logger and would create an unnecessary second writable mount.
5. The current upstream Compose file additionally mounts `/app/.ssh`, `/app/.cache/huggingface` and `/app/.local`. These correspond to Cookbook SSH identity, downloaded model cache, and locally installed executable Python tools/packages. They are not adopted for the initial restricted profile.
6. Custom fonts are discovered under `static/fonts/custom`, outside `DATA_DIR`. The initial profile's read-only image root must not be weakened to preserve this convenience feature. Custom-font writes must be disabled or redesigned to persist under a separately reviewed data path.
7. `MAIL_ATTACHMENTS_DIR` and `FASTEMBED_CACHE_DIR` have environment overrides. For the initial profile, leave the overrides unset or explicitly constrain them beneath `/app/data`; no external host path is approved.
8. The source has a `CHROMA_DIR` under `DATA_DIR`, while the reviewed Compose file also defines ChromaDB as a separate service with its own named volume at `/data`. Whether ChromaDB is retained, omitted or replaced remains unresolved in DR-02. It is not included in the application container's mount allowlist by this review.
9. The proposed Policy Gateway/Inspector architecture is not a concrete upstream mount contract. No distinct host project root, Inspector implementation, service identity or read-only source path has been selected. Therefore **no read-only Inspector mount is proposed or tested at this stage**. Do not substitute the entire `/home/deck`, `/home/deck/odysseus-box` or another broad path.

**Provisional Gate 6 candidate allowlist — design only, not approved**

| Source | Container destination | Access | Disposition |
|---|---|---|---|
| One new dedicated rootless Podman named volume | `/app/data` | RW | Sole provisional persistent application mount; sensitive application state |
| Separate host logs directory | `/app/logs` | — | Omit; primary logger is under `DATA_DIR/logs` |
| Host SSH identity / project SSH keys | `/app/.ssh` | — | Deny / omit |
| HuggingFace/model cache | `/app/.cache/huggingface` | — | Deny / omit initially |
| User-local Python packages/CLIs | `/app/.local` | — | Deny / omit |
| Host home, project root, source tree, runtime sockets, Podman socket | Any | — | Deny / omit |
| Custom-font directory | `/app/static/fonts/custom` | — | No writable mount; disable/rework feature |
| Read-only Inspector source | Not selected | — | Deferred; no concrete path or implementation to test |
| ChromaDB persistence | Separate service if retained | — | Unresolved DR-02 decision; not an app-container mount |

**Required runtime validation for the one provisional mount**

The next disposable probe should mount a new named volume at the actual candidate destination `/app/data` (not an existing project volume), use the exact cached Python image ID already recorded in §18.5, use the MAP-F-validated explicit UID/GID map and process identity 1000:1000, and retain `--pull=never`, `--network=none`, read-only root, all capabilities dropped, no-new-privileges, no published ports and no other mounts. The bounded probe should:

- verify process UID/GID 1000:1000 and the effective UID/GID maps;
- create the expected state subdirectories beneath `/app/data` (including `agent_workspace`, `uploads`, `personal_docs` and `logs`) with the intended modes;
- write and read back a small disposable proof file beneath `/app/data`;
- verify a write outside `/app/data` is denied by the read-only root;
- verify no other mount or network is present by inspection;
- use exact identity checks and independently verified cleanup.

This probe validates the generic candidate mount location and the read-only-root boundary only. It does **not** run the Odysseus image, execute application initialization, validate migrations, prove Agent policy enforcement, test ChromaDB or create a read-only Inspector mount. Those remain separate gates.

**Status and next action**

- MOUNT-02-REVIEW-01: **READ-ONLY SOURCE REVIEW COMPLETE**.
- MOUNT-02 Stage A: **PASS** — read-only preflight complete.
- MOUNT-02 Stage B: **RESOURCE CREATION COMPLETE** — named volume and stopped restricted container created; container remains unstarted.
- MOUNT-02 Stage B2: **PASS — READ-ONLY CONFIGURATION INSPECTION** — exact container ID/image, stopped state, application identity, equivalent effective UID/GID map, read-only root, network isolation, no published ports, configured `no-new-privileges`, configured `--cap-drop=ALL`, and exact RW named-volume attachment at `/app/data` observed.
- Inspection limitations: `EffectiveCaps` and `BoundingCaps` are null because the container has not started; no effective runtime capability state is claimed. Volume `MountCount=0` and `NeedsCopyUp=true` are recorded; runtime mount activation and write/readback remain untested.
- Gate 6 Stage C runtime mount/write test: **NOT TESTED**.
- Candidate allowlist: **PROVISIONAL — ONE RW NAMED VOLUME AT `/app/data`; NO INSPECTOR MOUNT SELECTED**.
- Runtime-test counter remains **1/5 since v3.20**; Stages A, B and B2 are preflight/setup/inspection, not runtime tests.
- Both disposable resources remain present. Do not remove them before the runtime test and separately reviewed cleanup.
- Next: prepare the exact bounded Stage C runtime command for review. It must test mount activation, process-visible ownership, write/readback and persistence without networking or unrelated host access. Stage C requires separate explicit user approval. Do not start the container until that approval is given; do not touch existing resources or protected projects.


### 18.9 MOUNT-02 — candidate /app/data named-volume mount probe (2026-11-09)

#### Stage A — read-only preflight

**Status:** PASS — all seven preflight checks passed. This is a read-only preflight, not a runtime test. It does not increment the five-runtime-test counter.

**Question:** Is the exact cached Python probe image available, are the exact disposable names unused, is rootless Podman active, and does the host's current rootless UID/GID map still match the previously validated MAP-F environment?

**Exact user-executed command:**

~~~bash
echo "===== MOUNT-02 STAGE A: READ-ONLY PREFLIGHT ====="

IMAGE_ID="sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5"
CONTAINER_NAME="odysseus-mount02-probe-20261109"
VOLUME_NAME="odysseus-mount02-data-20261109"

echo
echo "===== 1. PODMAN VERSION ====="
podman --version

echo
echo "===== 2. VERIFY ROOTLESS MODE ====="
ROOTLESS="$(podman info --format '{{.Host.Security.Rootless}}')"
echo "ROOTLESS=$ROOTLESS"
test "$ROOTLESS" = "true" || {
    echo "STOP: Podman is not running rootless"
    exit 1
}

echo
echo "===== 3. VERIFY EXACT CACHED IMAGE ====="
if ! podman image exists "$IMAGE_ID"; then
    echo "STOP: exact image is unavailable"
    echo "No pull or download will be attempted"
    exit 1
fi

podman image inspect "$IMAGE_ID" \
  --format 'ID={{.Id}} OS={{.Os}} ARCH={{.Architecture}} DIGESTS={{json .RepoDigests}}'

echo
echo "===== 4. CHECK TEMPORARY CONTAINER NAME ====="
if podman container exists "$CONTAINER_NAME"; then
    echo "STOP: container name collision"
    exit 1
else
    echo "PASS: container name available"
fi

echo
echo "===== 5. CHECK TEMPORARY VOLUME NAME ====="
if podman volume exists "$VOLUME_NAME"; then
    echo "STOP: volume name collision"
    exit 1
else
    echo "PASS: volume name available"
fi

echo
echo "===== 6. VERIFY ROOTLESS UID MAP ====="
podman unshare cat /proc/self/uid_map

echo
echo "===== 7. VERIFY ROOTLESS GID MAP ====="
podman unshare cat /proc/self/gid_map

echo
echo "===== MOUNT-02 STAGE A COMPLETE ====="
echo "NO RESOURCES CREATED OR MODIFIED"
~~~

**Actual output supplied by the user:**

~~~text
===== MOUNT-02 STAGE A: READ-ONLY PREFLIGHT =====

===== 1. PODMAN VERSION =====
podman version 6.0.2

===== 2. VERIFY ROOTLESS MODE =====
ROOTLESS=true

===== 3. VERIFY EXACT CACHED IMAGE =====
ID=b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5 OS=linux ARCH=amd64 DIGESTS=["docker.io/library/python@sha256:c480059ce7dd8fc98f30e2a56cc3b54e559c3b3b66cc498a92f641237a47f288","docker.io/library/python@sha256:d44b1254cb92329418d164b22b20d86bbd3869d48e80e09e476531a409a728bb"]

===== 4. CHECK TEMPORARY CONTAINER NAME =====
PASS: container name available

===== 5. CHECK TEMPORARY VOLUME NAME =====
PASS: volume name available

===== 6. VERIFY ROOTLESS UID MAP =====
         0       1000          1
         1     100000      65536

===== 7. VERIFY ROOTLESS GID MAP =====
         0       1000          1
         1     100000      65536

===== MOUNT-02 STAGE A COMPLETE =====
NO RESOURCES CREATED OR MODIFIED
~~~

**Evidence and interpretation:**

| Check | Observed | Result |
|---|---|---|
| Podman version | 6.0.2 | PASS |
| Rootless mode | true | PASS |
| Exact image | ID sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5, Linux/amd64 | PASS |
| Image digests | python@sha256:c480059ce7dd8fc98f30e2a56cc3b54e559c3b3b66cc498a92f641237a47f288; python@sha256:d44b1254cb92329418e164b22b20d86bbd3869d48e80e09e476531a409a728bb | Recorded; exact image ID matched |
| Container name | odysseus-mount02-probe-20261109 unused | PASS |
| Volume name | odysseus-mount02-data-20261109 unused | PASS |
| UID map | 0 to 1000 (1); 1 to 100000 (65536) | PASS — matches recorded rootless map |
| GID map | 0 to 1000 (1); 1 to 100000 (65536) | PASS — matches recorded rootless map |

The exact cached image is present and no pull was attempted. The image is linux/amd64, matching the previously recorded probe environment. Both disposable names were available. Rootless mode is active. The current host namespace maps match the known rootless map. This host map inspection is a preflight consistency check; the actual candidate explicit container mapping must still be applied and inspected at container creation/runtime as defined by MAP-F.

**Side effects:** None. No volume, container, network, directory, mount, image, package, service or host configuration was created, downloaded, changed or removed.

**Counter:** No runtime test increment. The counter remains **1/5 since the unchanged v3.20 archive checkpoint**.

#### Stage B — resource creation (not yet approved or executed)

The proposed disposable resource names are exactly those checked in Stage A:

- Container: odysseus-mount02-probe-20261109
- Volume: odysseus-mount02-data-20261109
- Image: exact cached Python image ID above; pull prohibited
- Intended mount: named volume at /app/data, read/write
- Intended process: UID/GID 1000:1000
- Intended restrictions: network none, read-only root, all capabilities dropped, no-new-privileges, no published ports, no other mounts, no restart policy

Stage B must create only the exact new named volume and one stopped disposable container. It must not start the container, pull/build an image, create a network, publish ports, install packages or touch any existing resource. The container must use the exact five-segment explicit UID/GID map already validated in VOL-05-MAP-F; do not replace that with auto, nomap or a guessed shorthand. The exact mapping arguments and complete create command must be reviewed before execution.

**Approval boundary:** Stage A PASS is not approval. No resource creation or runtime execution is authorized by this record. Stage B requires the user's separate explicit approval of the exact command. After Stage B, perform a read-only inspect and verify the exact image, full UID/GID maps, process identity, mount source/destination/access mode and all restrictions before seeking separate approval for Stage C execution.

**Status and next action**

- MOUNT-02 Stage A: **PASS** — read-only preflight complete.
- MOUNT-02 Stage B: **RESOURCE CREATION COMPLETE** — named volume and stopped restricted container created; container was not started.
- Gate 6 runtime mount test: **NOT TESTED**.
- Runtime-test counter remains **1/5 since v3.20**; Stage B is setup, not runtime execution.
- No cleanup has been performed; preserve both disposable resources for inspection.

**Next action:** Run MOUNT-02 Stage B2, a read-only inspection of the exact container and volume configuration. Do not start the container, run Python, modify the resources or clean them up. Stage C requires separate approval after Stage B2 evidence is reviewed.

#### Stage B — create disposable resources

**Status:** RESOURCE CREATION COMPLETE — the named volume and stopped container were created. The container was not started. This is not a runtime test and does not increment the five-runtime-test counter.

**Question:** Can the exact cached Python image be configured as a restricted, stopped disposable container with one dedicated read/write named volume at `/app/data`, using the previously validated explicit five-segment UID/GID map?

**Exact command supplied for execution:**

~~~bash
echo "===== MOUNT-02 STAGE B: CREATE DISPOSABLE RESOURCES ====="

IMAGE_ID="sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5"
CONTAINER_NAME="odysseus-mount02-probe-20261109"
VOLUME_NAME="odysseus-mount02-data-20261109"

echo
echo "===== 1. FINAL NAME-COLLISION GUARD ====="

if podman container exists "$CONTAINER_NAME"; then
    echo "STOP: container name collision"
    exit 1
fi

if podman volume exists "$VOLUME_NAME"; then
    echo "STOP: volume name collision"
    exit 1
fi

echo "PASS: both exact names remain unused"

echo
echo "===== 2. CREATE DEDICATED NAMED VOLUME ====="

podman volume create \
  --uid 1000 \
  --gid 1000 \
  "$VOLUME_NAME"

echo
echo "===== 3. CREATE STOPPED RESTRICTED CONTAINER ====="

podman create \
  --pull=never \
  --name "$CONTAINER_NAME" \
  --uidmap 0:1:1 \
  --uidmap 1:2:998 \
  --uidmap 999:1001:1 \
  --uidmap 1000:1000:1 \
  --uidmap 1001:1002:64535 \
  --gidmap 0:1:1 \
  --gidmap 1:2:998 \
  --gidmap 999:1001:1 \
  --gidmap 1000:1000:1 \
  --gidmap 1001:1002:64535 \
  --network=none \
  --read-only \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  --user=1000:1000 \
  --mount "type=volume,src=$VOLUME_NAME,dst=/app/data,rw" \
  "$IMAGE_ID" \
  python -c 'import time; time.sleep(3600)'

echo
echo "===== MOUNT-02 STAGE B COMPLETE ====="
echo "CONTAINER CREATED BUT NOT STARTED"
~~~

**Actual output supplied by the user:**

~~~text
===== MOUNT-02 STAGE B: CREATE DISPOSABLE RESOURCES =====

===== 1. FINAL NAME-COLLISION GUARD =====
PASS: both exact names remain unused

===== 2. CREATE DEDICATED NAMED VOLUME =====
odysseus-mount02-data-20261109

===== 3. CREATE STOPPED RESTRICTED CONTAINER =====
9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c

===== MOUNT-02 STAGE B COMPLETE =====
CONTAINER CREATED BUT NOT STARTED
~~~

**Evidence and interpretation:**

| Check | Observed | Result |
|---|---|---|
| Final name-collision guards | Both names remained unused immediately before creation | PASS |
| Named volume creation | `odysseus-mount02-data-20261109` returned | PASS |
| Container creation | Full ID `9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c` returned | PASS |
| Container started | Explicit completion output says it was not started | CONFIRMED NOT STARTED |
| Python runtime probe | Not executed | NOT TESTED |
| Effective mount and runtime identity | Not yet inspected in the created object | NOT TESTED |

The user supplied the completion output but not a separately captured shell exit code; no exit code is inferred here. The command's creation results are recorded as successful, with configuration acceptance and effective mount behavior pending read-only inspection.

**Side effects and cleanup:** Exactly one new named volume and one stopped container were intentionally created. Both remain in place for Stage B2. No image pull, network creation, package installation, host configuration change or existing-project resource change was reported. Do not remove either resource before inspection.

**Stage B2 result:** PASS for read-only configuration inspection. The full container ID and requested cached image ID matched; state was `created` with `Running=false`; configured user was `1000:1000`; effective UID/GID mappings were `0:1:999`, `999:1001:1`, `1000:1000:1`, `1001:1002:64535`, equivalent to the original five supplied ranges after adjacent-range coalescing. `ReadonlyRootfs=true`, `NetworkMode=none`, empty `PortBindings`, `SecurityOpt=[no-new-privileges]`, `CapAdd=[]`, and `CapDrop` contained the runtime's listed capability set. The exact volume `odysseus-mount02-data-20261109` was attached in configuration at `/app/data`, `RW=true`; volume inspection reported UID/GID 1000:1000, `MountCount=0`, `NeedsCopyUp=true`. No additional mounts were shown. `EffectiveCaps` and `BoundingCaps` were null in the stopped-container inspection, so effective runtime capability state remains unverified. The zero mount count is consistent with the container never having started; it does not prove runtime mount activation.

**Next gate:** MOUNT-02 Stage C — bounded runtime mount/write/readback test. Prepare the exact command and safety boundary for review, then request separate explicit approval. Do not start the container before approval. Runtime-test counter remains 1/5; Stage B2 is inspection, not a runtime test.

#### Stage B2 — read-only configuration inspection

**Status:** PASS — read-only inspection of the exact Stage B container and volume completed. No resource was started, modified or removed. This is not a runtime test and does not increment the five-runtime-test counter.

**Exact user-executed inspection command:**

~~~bash
echo "===== MOUNT-02 STAGE B2: READ-ONLY INSPECTION ====="

CONTAINER_NAME="odysseus-mount02-probe-20261109"
VOLUME_NAME="odysseus-mount02-data-20261109"
EXPECTED_ID="9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c"

echo
echo "===== 1. VERIFY EXACT CONTAINER EXISTS ====="
podman container exists "$CONTAINER_NAME" || {
    echo "STOP: expected container is missing"
    exit 1
}

echo
echo "===== 2. INSPECT CONTAINER ====="
podman inspect "$CONTAINER_NAME"

echo
echo "===== 3. VERIFY EXACT VOLUME EXISTS ====="
podman volume exists "$VOLUME_NAME" || {
    echo "STOP: expected volume is missing"
    exit 1
}

echo
echo "===== 4. INSPECT NAMED VOLUME ====="
podman volume inspect "$VOLUME_NAME"

echo
echo "===== 5. CONFIRM FULL CONTAINER ID ====="
ACTUAL_ID="$(podman inspect --format '{{.Id}}' "$CONTAINER_NAME")"
echo "EXPECTED_ID=$EXPECTED_ID"
echo "ACTUAL_ID=$ACTUAL_ID"

if [ "$ACTUAL_ID" != "$EXPECTED_ID" ]; then
    echo "STOP: container ID mismatch"
    exit 1
fi

echo
echo "===== 6. CONFIRM CONTAINER REMAINS STOPPED ====="
podman inspect --format 'STATUS={{.State.Status}} RUNNING={{.State.Running}}' "$CONTAINER_NAME"

echo
echo "===== MOUNT-02 STAGE B2 INSPECTION COMPLETE ====="
echo "READ-ONLY INSPECTION ONLY — NO START OR CLEANUP"
~~~

**Actual evidence supplied by the user:** the complete output is preserved in the conversation attachment `Pasted text(20261109-015120).txt`. Key observations:

| Item | Observed value | Assessment |
|---|---|---|
| Container ID | Exact expected ID matched | PASS |
| State | `created`; `Running=false`; PID 0 | PASS — remains stopped |
| Image | Exact requested cached image ID | PASS |
| Configured process user | `1000:1000` | PASS |
| UID/GID maps | `0:1:999`, `999:1001:1`, `1000:1000:1`, `1001:1002:64535` | PASS — equivalent to supplied five segments after adjacent-range coalescing |
| Root filesystem | `ReadonlyRootfs=true` | PASS |
| Network | `NetworkMode=none`; network entry `none` | PASS |
| Published ports | `PortBindings={}`; `Ports={}` | PASS |
| Security option | `no-new-privileges` | PASS |
| Capability configuration | `CapAdd=[]`; `CapDrop` lists the runtime's capability set | PASS — configured setting observed |
| Mounts | One volume mount; no additional mounts shown | PASS |
| Mount source | Named volume `odysseus-mount02-data-20261109` | PASS |
| Mount destination/access | `/app/data`; `RW=true` | PASS — configured attachment observed |
| Volume ownership metadata | UID 1000, GID 1000 | PASS |
| Volume mount count | `MountCount=0` | EXPECTED BEFORE START; runtime mount not demonstrated |
| Volume copy-up flag | `NeedsCopyUp=true` | RECORDED; behavior not yet tested |
| Effective/bounding capabilities | `EffectiveCaps=null`, `BoundingCaps=null` | NOT OBSERVED — container is stopped |

**Interpretation and limitations:** The four displayed UID/GID map ranges preserve the same mapping as the five explicit ranges passed to `podman create`; the first two adjacent ranges were coalesced in inspection output. The configured `--cap-drop=ALL` is reflected by `CapAdd=[]` and the listed `CapDrop` entries, but no effective or bounding capability state is inferred from the stopped container. `MountCount=0` is consistent with the container not having started. The inspection verifies the configured volume attachment, not actual runtime mount activation, write access, ownership as seen by the running process, or persistence after restart.

**Side effects:** Read-only inspection only. No container start, Python execution, data write, image pull, resource modification or cleanup occurred. The named volume and stopped container remain intentionally present.

**Stage C result:** PASS for the tested /app/data named-volume runtime behavior. See the Stage C record below for the exact command, user-supplied output, SIGKILL stop caveat and evidence limits. The container is exited; both it and the named volume remain present, including the marker file.

**Next Gate 6 work:** Do not repeat the successful positive mount/write/readback/restart test. Determine whether a concrete read-only Inspector mount is required; it remains unselected because no host source path/service contract exists. Separately design and obtain approval for any negative-write tests needed to validate the read-only root outside /app/data, and assess application-image compatibility before treating this disposable Python probe as application proof. Installation remains NOT AUTHORIZED.
### MOUNT-02 Stage C — runtime mount, ownership, write/readback and restart persistence (2026-11-09)

- **Status:** PASS for the defined positive runtime-volume acceptance checks; shutdown behavior has a recorded SIGKILL escalation caveat.
- **Environment:** SteamOS host; rootless Podman; exact disposable Python probe container.
- **Prerequisites:** MOUNT-02 Stages A, B and B2; MAP-F validated explicit UID/GID mapping; exact Stage B container ID.
- **Container:** odysseus-mount02-probe-20261109
- **Container ID:** 9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c
- **Volume:** odysseus-mount02-data-20261109
- **Image:** cached Python image sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5
- **Question:** Does the configured named volume mount at /app/data, permit the configured UID/GID 1000:1000 process to write/read a file with matching ownership, and preserve that file across a container stop/restart?
- **Acceptance criterion:** Exact container/configuration guard passes; runtime identity is 1000:1000; mount directory exists; marker write/readback and marker UID/GID are correct; same marker and ownership survive stop/restart; final container is stopped.
- **Approval:** User explicitly approved the exact bounded Stage C command before execution.
- **Risk and side-effect boundary:** Starts and stops only the exact disposable container; writes one uniquely named marker to the exact disposable named volume. No host configuration, package, image, network or protected-resource changes. No resource deletion.
- **Resources created or changed:** No new container or volume. Existing exact container started/stopped/restarted; one marker file was created in the named volume and retained.

**Exact command supplied for execution**

~~~bash
set -euo pipefail

echo "===== MOUNT-02 STAGE C: RUNTIME MOUNT VALIDATION ====="

CONTAINER_NAME="odysseus-mount02-probe-20261109"
EXPECTED_CONTAINER_ID="9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c"
VOLUME_NAME="odysseus-mount02-data-20261109"
MARKER_NAME="stage-c-mount02-20261109.txt"
MARKER_CONTENT="MOUNT-02-STAGE-C-PERSISTENCE-2026-11-09"

echo
echo "===== 1. VERIFY EXACT CONTAINER ID ====="

ACTUAL_CONTAINER_ID="$(podman container inspect \
  --format '{{.Id}}' "$CONTAINER_NAME")"

if [ "$ACTUAL_CONTAINER_ID" != "$EXPECTED_CONTAINER_ID" ]; then
  echo "FAIL: container ID does not match expected ID."
  echo "Expected: $EXPECTED_CONTAINER_ID"
  echo "Actual:   $ACTUAL_CONTAINER_ID"
  exit 1
fi

echo "PASS: exact container ID confirmed."

echo
echo "===== 2. VERIFY PRE-START CONFIGURATION ====="

podman container inspect "$CONTAINER_NAME" \
  --format 'State={{.State.Status}} Running={{.State.Running}} ReadonlyRootfs={{.HostConfig.ReadonlyRootfs}} NetworkMode={{.HostConfig.NetworkMode}} User={{.Config.User}}'

podman container inspect "$CONTAINER_NAME" \
  --format '{{range .Mounts}}{{.Name}} -> {{.Destination}} RW={{.RW}}{{println}}{{end}}'

STATE="$(podman container inspect --format '{{.State.Status}}' "$CONTAINER_NAME")"
READONLY="$(podman container inspect --format '{{.HostConfig.ReadonlyRootfs}}' "$CONTAINER_NAME")"
NETWORK="$(podman container inspect --format '{{.HostConfig.NetworkMode}}' "$CONTAINER_NAME")"
USER_CONFIG="$(podman container inspect --format '{{.Config.User}}' "$CONTAINER_NAME")"

if [ "$STATE" != "created" ]; then
  echo "STOP: expected state 'created'; found '$STATE'."
  exit 1
fi

if [ "$READONLY" != "true" ] || [ "$NETWORK" != "none" ] || [ "$USER_CONFIG" != "1000:1000" ]; then
  echo "STOP: one or more expected security settings do not match."
  exit 1
fi

MOUNT_COUNT="$(podman container inspect "$CONTAINER_NAME" \
  --format '{{range .Mounts}}{{if and (eq .Name "odysseus-mount02-data-20261109") (eq .Destination "/app/data") (eq .RW true)}}1{{end}}{{end}}')"

if [ "$MOUNT_COUNT" != "1" ]; then
  echo "STOP: expected RW named-volume mount was not confirmed."
  exit 1
fi

echo "PASS: stopped state and expected configuration confirmed."

echo
echo "===== 3. START THE EXACT PROBE CONTAINER ====="

podman start "$CONTAINER_NAME"

echo
echo "===== 4. RUNTIME IDENTITY AND VOLUME WRITE/READBACK ====="

podman exec --user 1000:1000 "$CONTAINER_NAME" \
  python -c '
import os
from pathlib import Path

target = Path("/app/data/stage-c-mount02-20261109.txt")
expected = "MOUNT-02-STAGE-C-PERSISTENCE-2026-11-09"

print("Runtime UID:", os.getuid())
print("Runtime GID:", os.getgid())

assert os.getuid() == 1000, "Unexpected runtime UID"
assert os.getgid() == 1000, "Unexpected runtime GID"

directory = Path("/app/data")
print("Mount directory exists:", directory.is_dir())
assert directory.is_dir(), "Mounted directory is missing"

target.write_text(expected + "\n", encoding="utf-8")

actual = target.read_text(encoding="utf-8").rstrip("\n")
metadata = target.stat()

print("Marker path:", target)
print("Marker content:", actual)
print("Marker owner UID:", metadata.st_uid)
print("Marker owner GID:", metadata.st_gid)

assert actual == expected, "Readback content mismatch"
assert metadata.st_uid == 1000, "Unexpected marker UID"
assert metadata.st_gid == 1000, "Unexpected marker GID"

print("PASS: runtime identity, write, readback and ownership.")
'

echo
echo "===== 5. STOP AND RESTART THE SAME CONTAINER ====="

podman stop --time 5 "$CONTAINER_NAME"
podman start "$CONTAINER_NAME"

echo
echo "===== 6. VERIFY PERSISTENCE AFTER RESTART ====="

podman exec --user 1000:1000 "$CONTAINER_NAME" \
  python -c '
import os
from pathlib import Path

target = Path("/app/data/stage-c-mount02-20261109.txt")
expected = "MOUNT-02-STAGE-C-PERSISTENCE-2026-11-09"

print("Runtime UID:", os.getuid())
print("Runtime GID:", os.getgid())

assert os.getuid() == 1000, "Unexpected runtime UID"
assert os.getgid() == 1000, "Unexpected runtime GID"

assert target.is_file(), "Marker missing after container restart"

actual = target.read_text(encoding="utf-8").rstrip("\n")
metadata = target.stat()

print("Marker content after restart:", actual)
print("Marker owner UID after restart:", metadata.st_uid)
print("Marker owner GID after restart:", metadata.st_gid)

assert actual == expected, "Persistent content mismatch"
assert metadata.st_uid == 1000, "Persistent marker UID mismatch"
assert metadata.st_gid == 1000, "Persistent marker GID mismatch"

print("PASS: volume data and ownership persisted across restart.")
'

echo
echo "===== 7. FINAL CONTAINER STATE ====="

podman container inspect "$CONTAINER_NAME" \
  --format 'State={{.State.Status}} Running={{.State.Running}}'

echo
echo "===== 8. STOP THE PROBE CONTAINER ====="

podman stop --time 5 "$CONTAINER_NAME"

podman container inspect "$CONTAINER_NAME" \
  --format 'FinalState={{.State.Status}} Running={{.State.Running}}'

echo
echo "===== MOUNT-02 STAGE C COMMAND SEQUENCE COMPLETE ====="
echo "The container and named volume have been retained."
echo "The marker file has been retained for evidence."
~~~

**Actual output supplied by the user**

~~~text
===== MOUNT-02 STAGE C: RUNTIME MOUNT VALIDATION =====

===== 1. VERIFY EXACT CONTAINER ID =====
PASS: exact container ID confirmed.

===== 2. VERIFY PRE-START CONFIGURATION =====
State=created Running=false ReadonlyRootfs=true NetworkMode=none User=1000:1000
odysseus-mount02-data-20261109 -> /app/data RW=true

PASS: stopped state and expected configuration confirmed.

===== 3. START THE EXACT PROBE CONTAINER =====
odysseus-mount02-probe-20261109

===== 4. RUNTIME IDENTITY AND VOLUME WRITE/READBACK =====
Runtime UID: 1000
Runtime GID: 1000
Mount directory exists: True
Marker path: /app/data/stage-c-mount02-20261109.txt
Marker content: MOUNT-02-STAGE-C-PERSISTENCE-2026-11-09
Marker owner UID: 1000
Marker owner GID: 1000
PASS: runtime identity, write, readback and ownership.

===== 5. STOP AND RESTART THE SAME CONTAINER =====
WARN[0005] StopSignal SIGTERM failed to stop container odysseus-mount02-probe-20261109 in 5 seconds, resorting to SIGKILL
odysseus-mount02-probe-20261109
odysseus-mount02-probe-20261109

===== 6. VERIFY PERSISTENCE AFTER RESTART =====
Runtime UID: 1000
Runtime GID: 1000
Marker content after restart: MOUNT-02-STAGE-C-PERSISTENCE-2026-11-09
Marker owner UID after restart: 1000
Marker owner GID after restart: 1000
PASS: volume data and ownership persisted across restart.

===== 7. FINAL CONTAINER STATE =====
State=running Running=true

===== 8. STOP THE PROBE CONTAINER =====
WARN[0005] StopSignal SIGTERM failed to stop container odysseus-mount02-probe-20261109 in 5 seconds, resorting to SIGKILL
odysseus-mount02-probe-20261109
FinalState=exited Running=false

===== MOUNT-02 STAGE C COMMAND SEQUENCE COMPLETE =====
The container and named volume have been retained.
The marker file has been retained for evidence.
~~~

- **Exit status:** No separate numeric shell exit status was captured. The sequence reached its completion marker; no numeric exit code is inferred.
- **Observed result:** Exact container ID and pre-start settings matched. The container started. The process reported UID/GID 1000:1000. /app/data existed. The marker was written/read back with exact content and UID/GID 1000:1000. After stop/restart, marker content and ownership were unchanged. The final stop left the container exited with Running=false.
- **Stop behavior caveat:** Both podman stop --time 5 calls emitted StopSignal SIGTERM failed and escalated to SIGKILL. The probe did not demonstrate graceful SIGTERM shutdown within five seconds. Both stop operations completed, and the final state was exited. This is a probe-process lifecycle observation; it does not invalidate the positive volume write/readback/persistence checks, but remains relevant to the separate lifecycle gate.
- **Resources retained:** Container and named volume remain present; marker file remains in the volume. No cleanup or absence verification was performed.
- **What this proves:** For this exact disposable Python probe and mapping, the named volume mounted at /app/data; UID/GID 1000:1000 could write/read a file owned by 1000:1000; file content and ownership survived a container stop/restart.
- **What this does not prove:** Application-image compatibility, application startup/migration behavior, negative writes outside /app/data, a selected/read-only Inspector mount, host-side ordinary ownership visibility, backup/restore, or graceful SIGTERM shutdown. It does not close Gate 6 as a whole or authorize installation.
- **Runtime-test accounting:** MOUNT-02 Stage C is one completed runtime test. Counter advances from 1/5 to **2/5 since the unchanged v3.20 archive checkpoint**. No five-test snapshot is due.
- **Decision:** Do not repeat the successful positive mount/write/restart probe. Continue with the remaining Gate 6 questions only after defining their exact scope and approval boundary. Installation remains **NOT AUTHORIZED**.



### MOUNT-02-RO-01 — read-only mount and temporary-path inventory (2026-11-09)

- **Status:** PASS — read-only configuration and filesystem-change inventory completed.
- **Environment:** SteamOS host; rootless Podman CLI; stopped disposable Python probe.
- **Container:** `odysseus-mount02-probe-20261109`
- **Container ID:** `9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c`
- **Image ID:** `sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5`
- **Question:** Does the stopped probe's recorded configuration show additional explicit writable mounts or tmpfs declarations beyond the approved candidate `/app/data` volume, and what rootfs changes are visible?
- **Approval / risk boundary:** Read-only inspection only. The command verified the exact container ID and `exited` state before inspection. It did not start the container, create or alter mounts, write files, modify resources or touch host configuration.
- **Runtime-test accounting:** This is a read-only inspection, not a runtime test. Counter remains **2/5 since the unchanged v3.20 archive checkpoint**.

**Exact user-executed command:**

~~~bash
set -euo pipefail

echo "===== MOUNT-02-RO-01: READ-ONLY MOUNT INVENTORY ====="

CONTAINER_NAME="odysseus-mount02-probe-20261109"
EXPECTED_CONTAINER_ID="9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c"

echo
echo "===== 1. VERIFY EXACT CONTAINER AND STOPPED STATE ====="

ACTUAL_CONTAINER_ID="$(podman container inspect \
  --format '{{.Id}}' "$CONTAINER_NAME")"

if [ "$ACTUAL_CONTAINER_ID" != "$EXPECTED_CONTAINER_ID" ]; then
  echo "STOP: container ID mismatch."
  exit 1
fi

STATE="$(podman container inspect --format '{{.State.Status}}' "$CONTAINER_NAME")"

if [ "$STATE" != "exited" ]; then
  echo "STOP: expected exited state; found '$STATE'."
  exit 1
fi

echo "PASS: exact container ID confirmed; container is exited."

IMAGE_ID="$(podman container inspect --format '{{.Image}}' "$CONTAINER_NAME")"

echo
echo "===== 2. CONTAINER CONFIGURATION: MOUNTS AND TEMPORARY PATHS ====="

podman container inspect "$CONTAINER_NAME" | python -c '
import json
import sys

doc = json.load(sys.stdin)
obj = doc[0] if isinstance(doc, list) else doc
hc = obj.get("HostConfig") or {}
cfg = obj.get("Config") or {}
state = obj.get("State") or {}

print("Container ID:", obj.get("Id"))
print("State:", state.get("Status"))
print("ReadonlyRootfs:", hc.get("ReadonlyRootfs"))
print("NetworkMode:", hc.get("NetworkMode"))
print("Configured user:", cfg.get("User"))
print("Working directory:", cfg.get("WorkingDir"))

print()
print("HostConfig.Tmpfs:")
print(json.dumps(hc.get("Tmpfs"), indent=2))

print()
print("HostConfig.ShmSize:")
print(hc.get("ShmSize"))

print()
print("HostConfig.Binds:")
print(json.dumps(hc.get("Binds"), indent=2))

print()
print("HostConfig.Mounts:")
print(json.dumps(hc.get("Mounts"), indent=2))

print()
print("Image-declared Config.Volumes:")
print(json.dumps(cfg.get("Volumes"), indent=2))

print()
print("Effective configured mount inventory:")
for mount in obj.get("Mounts") or []:
    print(json.dumps({
        key: mount.get(key)
        for key in (
            "Type", "Name", "Destination",
            "RW", "Mode", "Propagation"
        )
    }, sort_keys=True))
'

echo
echo "===== 3. CACHED IMAGE: DECLARED VOLUME AND WORKING-DIRECTORY METADATA ====="

podman image inspect "$IMAGE_ID" | python -c '
import json
import sys

doc = json.load(sys.stdin)
obj = doc[0] if isinstance(doc, list) else doc
cfg = obj.get("Config") or {}

print("Image ID:", obj.get("Id"))
print("Image user:", cfg.get("User"))
print("Image working directory:", cfg.get("WorkingDir"))
print("Image-declared volumes:")
print(json.dumps(cfg.get("Volumes"), indent=2))
'

echo
echo "===== 4. CONTAINER ROOT-FILESYSTEM CHANGE INVENTORY ====="

podman diff "$CONTAINER_NAME"

echo
echo "===== MOUNT-02-RO-01 COMPLETE ====="
echo "Read-only inspection only."
echo "No container was started."
echo "No files, mounts, containers or volumes were changed."
~~~

**Actual output supplied by the user:**

~~~text
===== MOUNT-02-RO-01: READ-ONLY MOUNT INVENTORY =====

===== 1. VERIFY EXACT CONTAINER AND STOPPED STATE =====
PASS: exact container ID confirmed; container is exited.

===== 2. CONTAINER CONFIGURATION: MOUNTS AND TEMPORARY PATHS =====
Container ID: 9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c
State: exited
ReadonlyRootfs: True
NetworkMode: none
Configured user: 1000:1000
Working directory: /

HostConfig.Tmpfs:
{}

HostConfig.ShmSize:
65536000

HostConfig.Binds:
[
  "odysseus-mount02-data-20261109:/app/data:rw,rprivate,nosuid,nodev,rbind"
]

HostConfig.Mounts:
null

Image-declared Config.Volumes:
null

Effective configured mount inventory:
{"Destination": "/app/data", "Mode": "", "Name": "odysseus-mount02-data-20261109", "Propagation": "rprivate", "RW": true, "Type": "volume"}

===== 3. CACHED IMAGE: DECLARED VOLUME AND WORKING-DIRECTORY METADATA =====
Image ID: b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5
Image user: None
Image working directory: /
Image-declared volumes:
null

===== 4. CONTAINER ROOT-FILESYSTEM CHANGE INVENTORY =====
A /app
A /app/data

===== MOUNT-02-RO-01 COMPLETE =====
Read-only inspection only.
No container was started.
No files, mounts, containers or volumes were changed.
~~~

**Observed evidence:**

| Item | Observed | Interpretation |
|---|---|---|
| Exact identity/state | Expected full ID; `exited` | PASS — correct stopped probe inspected |
| Root filesystem | `ReadonlyRootfs=True` | Read-only root configured |
| Network | `none` | No container network configured |
| Process identity | `1000:1000` | Configured non-root identity |
| Working directory | `/` | Image/container working directory |
| `HostConfig.Tmpfs` | Empty object `{}` | No tmpfs entries declared in this field |
| `HostConfig.ShmSize` | `65536000` | Shared-memory size setting recorded; not proof of a live `/dev/shm` mount or its write behavior |
| `HostConfig.Binds` | One named-volume bind to `/app/data`, RW | Matches the intended candidate data mount |
| `HostConfig.Mounts` | `null` | No entries in this field; do not treat null as evidence about live mount namespace |
| Effective configured mount inventory | One volume at `/app/data`, `RW=true`, `rprivate` | Only explicit configured mount shown by this inspection |
| Image `Config.Volumes` | `null` | No image-declared volumes recorded |
| Rootfs diff | `A /app`, `A /app/data` | These paths were added to the container writable-layer diff; no other changes were listed |

**Interpretation and evidence limits:**

1. The stopped-container configuration shows one explicit writable mount: the dedicated named volume at `/app/data`. No other configured bind/volume mount is shown.
2. The root filesystem is configured read-only. `HostConfig.Tmpfs` contains no entries, and the image declares no volumes.
3. `ShmSize=65536000` is recorded as configuration metadata only. This stopped inspection does not prove whether or how `/dev/shm` is mounted at runtime, nor whether it is writable.
4. `podman diff` lists only `/app` and `/app/data` as additions. It is a container rootfs-layer change inventory; it is not a listing of files inside the named volume and does not establish volume contents.
5. This inspection does **not** establish the permissions or effective writability of `/tmp`, `/var/tmp`, `/dev/shm` or any other path. It does not prove that writes outside `/app/data` fail at runtime.
6. No Inspector mount is selected. No new source path or service contract is inferred from this test.

**Gate 6 status / next action:**

- Positive `/app/data` named-volume runtime test: **PASS** for the exact disposable Python probe (Stage C).
- MOUNT-02-RO-01: **PASS** for the stopped configuration and rootfs-diff inventory.
- MOUNT-02-RO-02: **PASS** for live mount and path metadata inspection; /tmp, /var/tmp and /dev/shm are writable tmpfs mounts; /app is read-only; /app/data is a writable ext4 named volume.
- Runtime negative-write behavior outside /app/data: **NOT TESTED**.
- A clean negative-write target remains unselected because /app mode 1755 denies UID 1000 directory write permission independently of the read-only mount.
- Inspector mount: **NOT SELECTED**; no concrete source path/service contract exists.
- Container, named volume and Stage C marker remain retained; no cleanup was performed.
- Runtime-test counter remains **2/5 since v3.20**; this read-only inspection does not increment it.
- **Next:** use the image metadata and, if necessary, a separately approved bounded runtime inspection to establish candidate path permissions and live mounts before selecting a negative-write test. Do not assume that `/tmp`, `/var/tmp` or `/dev/shm` is a valid test target without evidence. Any container start or write attempt requires a separately reviewed command and explicit approval.
- Installation remains **NOT AUTHORIZED**.


### MOUNT-02-RO-02 — live mount and path-permission inspection (2026-11-10)

- **Status:** PASS — live read-only inspection completed; exact probe stopped and verified.
- **Container:** odysseus-mount02-probe-20261109
- **Container ID:** 9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c
- **Image ID:** sha256:b7d482700d83c15b2bcc100042762f32064728a74ff84abe9183d892690779a5
- **Purpose:** establish effective live mount state and metadata for candidate temporary paths, without attempting writes.
- **Boundary:** Started the exact existing stopped probe; inspected process identity, /proc/self/mountinfo, directory metadata and statvfs; stopped the same container and verified its final state. No write attempts, file creation, resource creation/removal, mount changes or host configuration changes.
- **Runtime-test accounting:** This is a bounded runtime inspection, not a write/functional runtime test. The acceptance-test counter remains **2/5 since v3.20**. It is recorded separately to make the temporary runtime start/stop auditable.

**Command executed:** The user ran the full MOUNT-02-RO-02 shell procedure: exact-ID and exited-state guard; podman start; trap-protected stop; podman exec Python inspection of UID/GID/EUID/EGID, /proc/self/mountinfo, stat(path), statvfs(path), and most-specific covering mount for /tmp, /var/tmp, /dev/shm, /app and /app/data; explicit podman stop --time 5; final exact-ID, exited-state and Running=false verification. The full command is retained in the conversation record; the critical inspection script is reproduced below.

~~~python
import os
import re
import stat

paths = ["/tmp", "/var/tmp", "/dev/shm", "/app", "/app/data"]

def unescape_mount_field(value):
    return re.sub(
        r"\\([0-7]{3})",
        lambda m: chr(int(m.group(1), 8)),
        value
    )

print("Process identity:")
print("  UID:", os.getuid())
print("  GID:", os.getgid())
print("  EUID:", os.geteuid())
print("  EGID:", os.getegid())

mounts = []
with open("/proc/self/mountinfo", "r", encoding="utf-8") as f:
    for line in f:
        fields = line.rstrip("\n").split()
        try:
            sep = fields.index("-")
        except ValueError:
            continue
        mountpoint = unescape_mount_field(fields[4])
        mounts.append({
            "mountpoint": mountpoint,
            "mount_options": fields[5],
            "fstype": fields[sep + 1],
            "source": fields[sep + 2],
            "super_options": fields[sep + 3],
        })

for path in paths:
    print("\nPATH:", path)
    try:
        st = os.stat(path)
        print("  Exists: yes")
        print("  UID:", st.st_uid)
        print("  GID:", st.st_gid)
        print("  Mode: %04o" % stat.S_IMODE(st.st_mode))
        print("  Device:", st.st_dev)
        vfs = os.statvfs(path)
        print("  statvfs read-only flag:",
              bool(vfs.f_flag & getattr(os, "ST_RDONLY", 1)))
        candidates = [
            m for m in mounts
            if path == m["mountpoint"]
            or path.startswith(m["mountpoint"].rstrip("/") + "/")
            or m["mountpoint"] == "/"
        ]
        if candidates:
            m = max(candidates, key=lambda x: len(x["mountpoint"]))
            print("  Covering mountpoint:", m["mountpoint"])
            print("  Filesystem:", m["fstype"])
            print("  Source:", m["source"])
            print("  Mount options:", m["mount_options"])
            print("  Super options:", m["super_options"])
    except OSError as e:
        print("  Inspection error:", repr(e))

print("\nInspection complete. No write operations were performed.")
~~~

**Actual user-supplied output:**

~~~text
Process identity:
  UID: 1000
  GID: 1000
  EUID: 1000
  EGID: 1000

PATH: /tmp
  UID: 0
  GID: 0
  Mode: 1777
  Device: 115
  statvfs read-only flag: False
  Covering mountpoint: /tmp
  Filesystem: tmpfs
  Source: tmpfs
  Mount options: rw,nosuid,nodev,relatime
  Super options: rw,uid=100000,gid=100000,inode64,huge=advise

PATH: /var/tmp
  UID: 0
  GID: 0
  Mode: 1777
  Device: 122
  statvfs read-only flag: False
  Covering mountpoint: /var/tmp
  Filesystem: tmpfs
  Source: tmpfs
  Mount options: rw,nosuid,nodev,relatime
  Super options: rw,uid=100000,gid=100000,inode64,huge=advise

PATH: /dev/shm
  UID: 0
  GID: 0
  Mode: 1777
  Device: 110
  statvfs read-only flag: False
  Covering mountpoint: /dev/shm
  Filesystem: tmpfs
  Source: shm
  Mount options: rw,nosuid,nodev,noexec,relatime
  Super options: rw,size=64000k,uid=1000,gid=1000,inode64,huge=advise

PATH: /app
  UID: 0
  GID: 0
  Mode: 1755
  Device: 111
  statvfs read-only flag: True
  Covering mountpoint: /
  Filesystem: fuse.fuse-overlayfs
  Source: fuse-overlayfs
  Mount options: ro,nodev,noatime
  Super options: rw,user_id=0,group_id=0,default_permissions,allow_other

PATH: /app/data
  UID: 1000
  GID: 1000
  Mode: 0755
  Device: 66312
  statvfs read-only flag: False
  Covering mountpoint: /app/data
  Filesystem: ext4
  Source: /dev/nvme0n1p8
  Mount options: rw,nosuid,nodev,relatime
  Super options: rw

Stop warning: SIGTERM failed within 5 seconds; Podman escalated to SIGKILL.
Final exact container ID matched; state exited; Running=false.
No files were written. No resources were created or removed.
~~~

**Interpretation:**

| Path | Owner:group | Mode | Filesystem / mount | Read-only |
|---|---:|---:|---|---:|
| /tmp | 0:0 | 1777 | tmpfs, rw,nosuid,nodev | No |
| /var/tmp | 0:0 | 1777 | tmpfs, rw,nosuid,nodev | No |
| /dev/shm | 0:0 | 1777 | tmpfs, rw,nosuid,nodev,noexec | No |
| /app | 0:0 | 1755 | fuse-overlayfs, mount option ro | Yes |
| /app/data | 1000:1000 | 0755 | ext4 named volume, rw,nosuid,nodev | No |

1. The process and effective process IDs were UID/GID 1000:1000.
2. /tmp, /var/tmp and /dev/shm are separate live writable tmpfs mounts. They are not evidence that the root overlay is writable.
3. /app is covered by the root fuse-overlayfs mount. Its per-mount option is ro, and statvfs reports read-only. The superblock options show rw, but that does not override the read-only per-mount flag.
4. /app/data is a separate writable ext4 mount, owned by UID/GID 1000:1000, consistent with the named-volume configuration and Stage C positive persistence test.
5. /app mode 1755 does not grant UID 1000 write permission to the directory. A failed file creation there could be explained by ordinary DAC permissions as well as the read-only mount. Therefore /app itself is not yet a clean negative-write target if the aim is to isolate read-only mount behavior.
6. The three tmpfs mounts are intentionally outside the rootfs negative-write question. Their writable state must be accounted for in any later policy/design; do not misclassify them as a read-only rootfs failure.
7. The container stop again required SIGKILL after the five-second SIGTERM grace period. Final exact ID, exited state and Running=false were verified.
8. No write attempt occurred, so no negative-write test has been performed.

**Gate 6 update:**

- Stage C positive named-volume write/readback and restart persistence: **PASS**.
- RO-01 stopped configuration and rootfs-diff inventory: **PASS**.
- RO-02 live mount and path metadata inspection: **PASS**.
- Root filesystem read-only behavior: **observed in live mount metadata; negative write not yet tested**.
- Writable tmpfs mounts: /tmp, /var/tmp, /dev/shm.
- Writable persistent volume: /app/data.
- Clean negative-write candidate: **not selected yet**; need a rootfs directory whose permissions would otherwise permit UID 1000 to create a file, or a carefully designed alternative that distinguishes EROFS from EACCES.
- Runtime-test counter remains **2/5 since v3.20**; this was a metadata-only runtime inspection.
- Existing container, named volume and marker remain retained.
- Installation remains **NOT AUTHORIZED**.

**Next recommended action:** a read-only permission survey of likely rootfs directories and their ancestors, using the exact cached image and/or the existing container's filesystem metadata, to find a path where UID 1000 has DAC write permission absent the read-only mount. Do not make a write attempt until that candidate and the precise test semantics have been reviewed and explicitly approved. Do not alter permissions or add a tmpfs to manufacture a test target.

## MOUNT-02-RO-03 — root identity and capability inspection (2026-11-10)

- **Status:** PASS — bounded live read-only identity/capability and directory-metadata inspection completed; exact probe stopped and verified.
- **Container:** odysseus-mount02-probe-20261109
- **Container ID:** 9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c
- **Purpose:** determine whether a root-identity process with no Linux capabilities has ordinary DAC permission to write to a candidate rootfs directory, so a later negative-write test can isolate the read-only mount rather than fail because of directory permissions.
- **Boundary:** Started the exact existing stopped disposable probe; used `podman exec --user 0:0` only to inspect process identity, `/proc/self/status` capability sets and `/app` metadata; stopped the same container and verified its final state. No write operations, file creation, resource creation/removal, mount changes or host configuration changes.
- **Runtime-test accounting:** Read-only metadata inspection only. It does not increment the functional acceptance-test counter, which remains **2/5 since v3.20**.

**Command executed:** The user ran the approved MOUNT-02-RO-03 procedure: exact container-ID and exited-state guard; start the existing probe; verify the exact running container; execute Python as UID/GID 0:0 to print UID/GID/EUID/EGID, `CapInh`, `CapPrm`, `CapEff`, `CapBnd`, `CapAmb`, and `/app` owner/mode/type; stop the exact probe; verify its ID, exited state and `Running=false`. No write operation was included.

**Actual user-supplied output:**

~~~text
Process identity:
  UID: 0
  GID: 0
  EUID: 0
  EGID: 0

Linux capability fields from /proc/self/status:
  CapInh: 0000000000000000
  CapPrm: 0000000000000000
  CapEff: 0000000000000000
  CapBnd: 0000000000000000
  CapAmb: 0000000000000000

/app directory metadata:
  Owner UID: 0
  Owner GID: 0
  Mode: 1755
  Is directory: True
  Owner matches EUID: True
  Owner-write mode bit: True
  Owner execute mode bit: True
  Owner read mode bit: True

Stop warning: SIGTERM failed within 5 seconds; Podman escalated to SIGKILL
Final exact container ID matched; state exited; Running=false.
No files were written. No resources were created or removed.
~~~

**Interpretation:**

1. The inspection process ran as UID/GID/EUID/EGID 0:0.
2. All five inspected capability sets were zero, including the effective and bounding sets. This is direct runtime evidence that this `podman exec --user 0:0` process had no Linux capabilities at inspection time.
3. `/app` is a directory owned by UID/GID 0:0 with mode 1755. The process EUID matches the owner, and the owner read/write/execute mode bits are present. Therefore ordinary owner DAC permissions do not independently deny a create operation in `/app` for this root-identity process.
4. Combined with RO-02, which confirmed that `/app` is covered by the read-only root fuse-overlayfs mount and `statvfs` reports read-only, `/app` is now a suitable candidate for a separately approved negative-write test using the same root identity with no capabilities.
5. This inspection did **not** attempt a write and does not yet prove that the kernel will return `EROFS`. The actual negative-write behavior remains **NOT TESTED**.
6. This does not make UID 1000's create attempt in `/app` a clean test: UID 1000 is not the directory owner and mode 1755 does not grant it directory write permission. The candidate is specifically the root-identity/no-capability test, not the application UID test.
7. Stop again exceeded the five-second SIGTERM grace period and Podman escalated to SIGKILL. Final exact ID, exited state and `Running=false` were verified.
8. No files were written; no resources were created or removed.

**Gate 6 status / next action:**

- Stage C positive named-volume write/readback and restart persistence: **PASS**.
- RO-01 stopped configuration and rootfs-diff inventory: **PASS**.
- RO-02 live mount/path metadata inspection: **PASS**.
- RO-03 root identity/capability and `/app` DAC metadata inspection: **PASS**.
- Root filesystem read-only behavior: **confirmed by live mount metadata; negative write still NOT TESTED**.
- Candidate for isolating the read-only mount: `/app`, using UID/GID 0:0 with all inspected capability sets zero; owner DAC write/execute permission is present.
- Writable tmpfs mounts remain separately identified at `/tmp`, `/var/tmp` and `/dev/shm`; they are not rootfs test targets.
- Runtime-test counter remains **2/5 since v3.20**; RO-03 is read-only inspection and does not increment it.
- Existing container, named volume and Stage C marker remain retained.
- **Next:** prepare a narrowly scoped negative-write test that attempts creation of one uniquely named disposable marker directly under `/app` as UID/GID 0:0, confirms the process capability sets remain zero, captures the exact errno (expected `EROFS`), and verifies that no marker was created. This requires a separately reviewed command and explicit user approval. Do not alter permissions or mounts.
- Installation remains **NOT AUTHORIZED**.

## MOUNT-02-RO-04 — negative write on the read-only image root (2026-11-10)

- **Status:** PASS — the bounded negative-write attempt returned `errno 30` / `EROFS`; marker absence and final container state were verified.
- **Container:** `odysseus-mount02-probe-20261109`
- **Container ID:** `9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c`
- **Identity:** UID/GID/EUID/EGID 0:0; `CapInh`, `CapPrm`, `CapEff`, `CapBnd` and `CapAmb` all zero.
- **Target:** `/app/.__odysseus_mount02_ro04_20261110`.
- **Prerequisites:** RO-02 established that `/app` is covered by the read-only root `fuse-overlayfs` mount. RO-03 established root identity, zero inspected capability sets, and `/app` owner 0:0 mode 1755.
- **Question:** Does the read-only root mount deny file creation when the process has root identity, no inspected capabilities, and owner DAC write/execute permission?
- **Acceptance criterion:** exact identity/capability preconditions; creation denied with `EROFS`; unique marker absent; exact container identity and final stopped state verified.
- **Why new:** RO-01 through RO-03 were inspections only. RO-04 is the first negative-write attempt, using the directory owner identity so DAC denial does not confound the result.
- **Approval/boundary:** executed under explicit user approval. Started only the exact existing disposable probe; no network, no `/app/data` writes, no mount/permission changes, no new resources, and no host configuration changes.
- **Resources:** none created or removed; existing container, volume and Stage C marker retained.
- **Functional runtime-test accounting:** advances from **2/5 to 3/5 since unchanged v3.20**. RO-01–RO-03 remain metadata-only and do not count. No five-test snapshot is due.

**Command executed:** The approved shell wrapper verified the exact container ID and `exited|false`, started the exact container, verified `running|true`, ran Python through `podman exec --user 0:0`, captured the Python exit code, stopped the container with `podman stop --time 5`, and verified the same ID with `exited|false`. The Python program checked UID/GID/EUID/EGID, parsed all five capability fields from `/proc/self/status`, checked `/app` ownership/mode/type and marker absence, attempted one `os.open(target, O_WRONLY|O_CREAT|O_EXCL, 0600)`, captured the `OSError`, then verified marker absence. The unique target was exactly the path above.

**Actual user-supplied output:**

~~~text
INITIAL=9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c|exited|false
RUNNING=9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c|running|true
UID: 0
GID: 0
EUID: 0
EGID: 0
CapInh: 0000000000000000
CapPrm: 0000000000000000
CapEff: 0000000000000000
CapBnd: 0000000000000000
CapAmb: 0000000000000000
OWNER: 0:0
MODE: 0o1755
IS_DIRECTORY: True
RESULT: WRITE_DENIED
ERRNO: 30
ERROR_NAME: EROFS
ERROR_MESSAGE: [Errno 30] Read-only file system: '/app/.__odysseus_mount02_ro04_20261110'
MARKER_EXISTS: False
MARKER_ABSENT: PASS
PYTHON_TEST_EXIT_CODE=0
WARN[0005] StopSignal SIGTERM failed to stop container odysseus-mount02-probe-20261109 in 5 seconds, resorting to SIGKILL
STOP_EXIT_CODE=0
FINAL=9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c|exited|false
PYTHON_TEST_EXIT_CODE=0
STOP_EXIT_CODE=0
~~~

**Interpretation:**

1. The process identity was 0:0 and all five inspected capability sets were zero.
2. `/app` was owned by 0:0 with mode 1755, so the process had owner DAC write/execute permission.
3. The exclusive create attempt returned `EROFS` (errno 30), the expected read-only-filesystem result. DAC permission did not explain the denial.
4. The marker was absent after the attempt. Python returned 0; the security conclusion rests on the explicit `EROFS` and marker-absence observations, not on exit status alone.
5. Podman reported SIGTERM timeout at five seconds and escalated to SIGKILL. Stop returned 0 and the final exact container state was `exited|false`.
6. No other resources were created or removed.

**Gate 6 update:** Stage C positive `/app/data` write/readback/restart persistence PASS; RO-01, RO-02 and RO-03 PASS as read-only inspections; RO-04 PASS for negative write under `/app` (`EROFS`). This behaviorally validates the read-only image root at the tested path/identity/configuration. It does not prove every path outside `/app/data` is read-only or prove application-image compatibility. `/tmp`, `/var/tmp` and `/dev/shm` remain writable tmpfs mounts whose retention, sizing, options and application compatibility need a policy. Inspector remains deferred/unselected; ChromaDB remains an unresolved separate-service/storage decision. Repeated SIGTERM timeout/SIGKILL escalation remains an open Gate 12 lifecycle concern.

**Next dependency:** resolve the ChromaDB inclusion/exclusion decision and define the writable tmpfs policy for `/tmp`, `/var/tmp` and `/dev/shm`; keep Inspector excluded unless a concrete implementation and host source path are selected. Then close the Gate 6 mount allowlist before preparing Gate 7 resource-enforcement tests. Do not build, pull the application image or install Odysseus. Installation remains **NOT AUTHORIZED**.

### 18.10 Gate 6 follow-up source review — ChromaDB and temporary filesystem paths (2026-11-10)

> **Historical decision state — SUPERSEDED by §18.11 (2026-11-10).** The source findings and tmpfs observations below remain valid. The proposal/request to choose whether to retain ChromaDB is no longer current: the user selected retention as a separate internal-only service. The later security review blocks only the 1.5.9 image pin, not the architecture decision.

**Review type:** READ-ONLY SOURCE REVIEW at the exact Phase 1.4 source pin. No Steam Deck commands, application execution, container/resource changes, image pulls, builds, dependency downloads or host changes were performed.

**Question:** Does the pinned application require ChromaDB for core persistence or only for vector features, and which writable temporary paths are directly justified by application code?

**Pinned source:** `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`.

**Source files and blob identities reviewed:**

| File | Blob SHA | Relevant finding |
|---|---|---|
| `src/chroma_client.py` | `3a0a80caaa68dc5bdce09b06f27fdee131cf5c8b` | Creates a Chroma HTTP client; default host/port are `localhost:8100`; checks TCP reachability and performs a heartbeat before caching the client. |
| `src/embedding_lanes.py` | `f23be32b837b55264e34325a899eaabd0e96583a` | `build_embedding_lanes()` obtains the Chroma client before creating custom/FastEmbed lanes. If the client cannot be created, lane initialization cannot proceed. |
| `src/rag_vector.py` | `0e967bd874b02cfdc213d6b38f648d1a439b69af` | Vector RAG builds collections through the shared embedding lanes and reports unhealthy if initialization fails. |
| `src/memory_vector.py` | `5b57f38d7a6d5bea38564ae8af19537e43937317` | Semantic memory vectors use the same Chroma-backed embedding lanes. |
| `src/tool_index.py` | `e0e4c8fb6cf0048ebf0ec3c9046a25379a0422f1` | Agent tool retrieval is a Chroma-backed vector index; this is distinct from the always-available tool set and execution policy. |
| `src/rag_singleton.py` | `9fa728293798efe54a2bdf501437e6f1508a32a4` | RAG initialization is lazy, failures are throttled, and an unavailable manager is returned as `None`. |
| `src/app_initializer.py` | `23fdc68ad11161b5ca71138b80dcbfa46de1df0d` | Memory-vector initialization catches failures and allows core manager initialization to continue with vector memory unavailable. |
| `src/constants.py` | `6868e4549c3bb01a4c8ae87ce1c19243ee164b82` | `RAG_DIR`, `CHROMA_DIR` and other application state directories are rooted under `DATA_DIR`; this does not make the separate Chroma server database part of `/app/data`. |
| `docker-compose.yml` | `cd31f2c5438d144c83749cba5d3792163ec434b4` | Compose pins Chroma image 1.5.9 by digest and mounts a dedicated `chromadb-data` volume at `/data`; app environment points to `chromadb:8000`. Compose publishes Chroma on loopback by default, which must be omitted in a restricted profile. |
| `specs/persistence.md` | `50249841b99d83321f67518ef26f7e29c5b28c88` | Describes Chroma as durable storage separate from `data/app.db`; without it, RAG, memory-vector and tool-index features degrade while core SQLite/JSON persistence continues. Chroma needs separate backup/restore. |
| `specs/runtime.md` | `9295f27f3fc3f4b88af06f4fc995df1f130e7178` | Confirms vector consumers degrade independently; default readiness does not certify RAG, Chroma or memory-vector availability. |
| `src/document_processor.py` | `3c8d824337d3a3ba23186f120891223ff5e9c965` | PDF embedded-image processing uses `tempfile.NamedTemporaryFile(suffix=".png", delete=False)` without an explicit directory, then removes the file in a `finally` block. This justifies a writable default temporary directory, normally `/tmp`. |
| `src/upload_handler.py` | `0d0a14065066b54f28252f14beecd8150d9a4f4b` | Upload-index atomic temporary files use `tempfile.mkstemp(dir=directory)`, so this operation writes beside the persistent index rather than relying on `/tmp`. |

**ChromaDB conclusion:**

- ChromaDB is not required for core SQLite/JSON persistence or basic app startup. The pinned persistence/runtime specifications explicitly document graceful degradation.
- It backs the reviewed vector feature set: document RAG, semantic memory vectors and vector-based Agent tool retrieval. The shared embedding-lane builder obtains the Chroma HTTP client before creating lanes.
- Omitting ChromaDB is a valid reduced-profile option only if the loss/degradation of those vector features is an explicit product decision and health/readiness behavior is accepted.
- Retaining it requires a separate service and separate persistent named volume at `/data`, not another mount into the application container's `/app/data`. Its data is outside `data/app.db` and must be backed up/restored separately.
- If retained, the candidate is a private app-to-Chroma connection on the selected internal network, no host-published Chroma port, no unrelated peers, and a dedicated Chroma volume. The Chroma image's identity, capabilities, rootfs, writable paths, health behavior and shutdown behavior have not been audited or runtime-tested. This proposal is not service-creation authorization.

**Temporary-filesystem findings:**

- `/tmp`: direct application use confirmed by PDF embedded-image processing through Python's default temporary-file location. A writable ephemeral `/tmp` is justified. RO-02 observed tmpfs mode 1777 with `rw,nosuid,nodev`. Its size was not established by this source review. Do not add `noexec` until compatibility is evaluated.
- `/var/tmp`: no direct use was found in the reviewed application files. This is not proof that third-party dependencies never use it. No additional writable application requirement is established; keeping it writable is not yet justified.
- `/dev/shm`: no direct application-level reference was found in the reviewed files. Native/runtime dependencies may use POSIX shared memory; this has not been exhaustively traced or tested. RO-02 observed writable tmpfs with `nosuid,nodev,noexec`; container configuration recorded `ShmSize=65536000` bytes (about 62.5 MiB). Do not remove or further restrict it until dependency compatibility is established.
- No exhaustive dependency-level temporary-path audit or application-image compatibility test was performed.

**Gate 6 design recommendation (PROPOSED, not a user-approved decision):**

1. Prefer retaining ChromaDB as a separately secured service if the intended Odysseus profile should preserve document RAG, semantic memory and vector tool retrieval. Use a dedicated `/data` named volume, private internal network connection, no host-published Chroma port, and separate backup/recovery. Audit the Chroma image itself before any image pull or container creation.
2. Retain a writable, bounded `/tmp` tmpfs for application temporary image processing. Decide its size together with upload/PDF workload limits and Gate 7 memory budgeting; keep `nosuid,nodev`; defer `noexec` until compatibility review.
3. Do not grant `/var/tmp` a writable mount in the final allowlist unless a dependency requirement is demonstrated. Its final read-only/absent treatment remains to be verified against the actual image/runtime.
4. Preserve the current bounded `/dev/shm` behavior provisionally until native dependency compatibility is reviewed; no additional writable shared-memory path is approved.
5. Keep Inspector excluded and do not mount a host path for it.

**Status:** Source/design evidence only, not a runtime test. Functional runtime-test accounting remains **3/5 since v3.20**. No archive snapshot was due at that point. Gate 6 remained OPEN pending the Chroma feature decision, final tmpfs policy and mount allowlist approval. Installation remained **NOT AUTHORIZED**.

> **Decision request above — SUPERSEDED by §18.11.** The user selected ChromaDB retention as a separate internal-only service. Do not ask the retention question again. The current blocker is the exact 1.5.9 image pin, not the architectural choice. No image pull, container, volume or network is authorized.

### 18.11 Gate 6 — Chroma image security review and finalized tmpfs policy (2026-11-10)

**Review type:** Read-only public registry, upstream source and vulnerability-advisory review. No Steam Deck commands, image pulls, local builds, container execution, dependency downloads, or resource/host changes.

#### Chroma image identity and build shape

| Item | Evidence / finding |
|---|---|
| Compose reference at the selected Odysseus source pin | `docker.io/chromadb/chroma:1.5.9@sha256:1e0b73a187a28757c572acba508c46f48c9e8b0acaf5c20e6d95cdedce1acdf6` |
| Published registry identity | Docker Hub lists index digest `sha256:1e0b73a187a28757c572acba508c46f48c9e8b0acaf5c20e6d95cdedce1acdf6`; Linux/AMD64 manifest digest is `sha256:abcce7c335e2dab9f11ef629296f7309b09cb19ae4b34da32ac7e34ff5773140`. The published AMD64 layer page reports about 168 MB compressed. |
| Upstream source | `chroma-core/chroma@1.5.9/rust/Dockerfile`, blob SHA `797c1e446bac3320370705cc80110a004ad50027`; sample config `rust/frontend/sample_configs/docker_single_node.yaml`, blob SHA `dac9a36e79a9b2c2f5f56e36613e2014689a2e45`. |
| Image construction | Multi-stage build; final runner is `debian:stable-slim`, installs `dumb-init`, `libssl-dev` and CA certificates, then copies the `chroma` executable to `/usr/local/bin/chroma`. Entrypoint is `dumb-init -- chroma`; command is `run /config.yaml`; config uses `persist_path: /data`. |
| Identity and hardening | The pinned Dockerfile has no `USER` instruction; the image therefore defaults to root unless the runtime overrides it. The reviewed Compose service does not override the user, drop capabilities, enable no-new-privileges, set a read-only root filesystem, set resource limits or define a healthcheck. This is a source/configuration finding, not local image-config inspection. |
| Writable paths | `/data` is the intended persistent store. No source evidence reviewed here establishes all other runtime write paths or proves the server runs correctly with a read-only root and a non-root UID. |
| Provenance/scanning limit | Digest identity was matched to public registry metadata. No SBOM, signature/attestation verification, complete image-layer vulnerability scan or local image-config inspection was performed. A pinned digest establishes immutability, not safety. |

#### Known vulnerability blocker

Public vulnerability records identify **CVE-2026-85664**, titled “Chroma 1.5.9 Unbounded HNSW Index Parameters Memory Exhaustion”, affecting Chroma through version 1.5.9. The advisory states that unauthenticated network clients can supply excessive `max_neighbors`, `ef_construction` and `ef_search` parameters and exhaust server memory. The reviewed upstream 1.5.9 Rust HNSW configuration source (blob SHA `247879ffd4dd19688c802fe4b1e41a0e06a5ec98`) stores these values as `usize` and does not define upper-bound validation for them in the configuration structure. Public advisory metadata reported no vendor fix/workaround at review time. This is a relevant product-level finding for the exact pinned Chroma version; it is distinct from Python-package-only advisories whose applicability to this Rust CLI image has not been assumed.

**Disposition: BLOCK the exact 1.5.9 image pin. Do not pull or run it.** Internal-only networking and resource caps reduce exposure and impact but do not make the known unauthenticated memory-exhaustion condition acceptable by themselves. The architectural decision to retain Chroma remains accepted; the image/version selection is not accepted. A later candidate must be release-pinned, checked against current advisories, and reviewed before any pull or resource creation. Do not substitute a development tag automatically.

#### Final temporary-filesystem design policy

| Path | Design policy | Rationale / validation boundary |
|---|---|---|
| `/tmp` | Explicit writable tmpfs; `rw,nosuid,nodev,noexec,mode=1777,size=256MiB` | PDF embedded-image processing uses Python's default temporary directory. `noexec` is the default security posture because the observed use is temporary image data, not execution. Third-party dependency compatibility and actual enforcement remain to be validated. |
| `/var/tmp` | **No writable access**; keep it on the read-only root or explicitly read-only. Do not let the runtime's read-only convenience behavior silently create a writable tmpfs there. | No direct use found in reviewed application source; third-party dependencies were not exhaustively traced. Reconsider only with concrete evidence of a required writer. |
| `/dev/shm` | Explicit bounded writable tmpfs; `rw,nosuid,nodev,noexec,size=65536000` bytes (the observed 65,536,000-byte limit). | Preserve current bounded behavior because native/runtime libraries may use POSIX shared memory. No direct app-level use was found; dependency compatibility remains to be tested. |

The 256 MiB `/tmp` cap is a design ceiling, **not** a memory reservation or evidence of safe workload sizing. tmpfs usage counts against the container memory budget; Gate 7 must include it in the total enforced memory envelope. Gate 7 must also verify actual mount flags and compatibility with the exact selected images. No mount, image or runtime configuration has been changed.

#### Gate 6 status and next dependency

- Chroma retention decision: **ACCEPTED** — separate internal-only service, dedicated named volume at `/data`, no host-published port, private app-to-Chroma connectivity, and independent backup/recovery; never share `/app/data`.
- Chroma 1.5.9 image pin: **BLOCKED** by CVE-2026-85664; do not pull/run.
- Tmpfs design policy: **DEFINED** as above; runtime compatibility and Gate 7 resource-budget validation remain pending.
- Inspector: remains deferred; no host path or mount is approved.
- Gate 6: **OPEN** until a non-blocked Chroma image candidate is reviewed and the final mount/runtime contract is validated.
- Functional runtime-test count remains **3/5 since v3.20**. This source/advisory review is not a runtime test. No archive snapshot is due.
- Installation remains **NOT AUTHORIZED**. No image pull, build, container, volume, network or other resource creation is authorized.

### 18.12 Historical first-installation ChromaDB baseline and decision reconciliation (2026-11-11)

**Review type:** READ-ONLY DOCUMENTATION RECONCILIATION. The archived first-installation transcript and current Phase 1.4 records were compared. No Steam Deck commands, application execution, image pulls, builds, container/resource changes or host changes were performed.

**Historical source:** `odysseus/docs/aborted.first_installation/archive/originals/First Install only for references_1.0.Odysseus - Local AI, Agent Orchestrator.txt` (repository file; blob SHA `4600675c26205517252fd98a8f57bb7471a8c5f1`).

#### Historical configuration and observed controls

| Item | Archived evidence | Interpretation and limit |
|---|---|---|
| Image identity | Historical Compose and runtime command specify `docker.io/chromadb/chroma:1.5.9@sha256:1e0b73a187a28757c572acba508c46f48c9e8b0acaf5c20e6d95cdedce1acdf6` (archive lines 2603–2609 and 6051–6073). | The digest is the same multi-platform index digest now blocked in §18.11. This establishes historical use of the same immutable image identity, not its safety. |
| Published endpoint | Compose default was `${CHROMADB_BIND:-127.0.0.1}:8100:8000`; the recorded runtime command explicitly used `-p 127.0.0.1:8100:8000` (lines 2609 and 6051–6073). | The archived host inspection later reported a listener on `127.0.0.1:8100` (line 8546). This is evidence of loopback binding at that inspection, not a complete proof that every possible access path was unreachable. |
| Persistence | Compose used a dedicated `chromadb-data:/data` volume (lines 2613–2619). The actual recorded `podman run` used host bind path `/home/deck/OdysseusProject/data/chromadb:/data` (lines 6051–6073). | Historical runtime storage was a host bind mount, not the current proposed Podman named-volume design. The directory was recorded as owned by `deck` with mode 0755 (lines 6035–6048). Do not treat this as proof of the current volume/UID design. |
| Telemetry | `ANONYMIZED_TELEMETRY=FALSE` was set in Compose and the recorded runtime command (lines 2619–2622 and 6051–6073). | A configuration setting, not an independent network-level telemetry test. |
| Restart behavior | Compose and initial `podman run` used `unless-stopped`. The transcript records an explicit change using `podman update --restart=no`, followed by inspection reporting `Restart policy: no` (lines 8525–8587; later verification also appears at lines 11427–11585). | The final documented policy was manual-start/no automatic restart, consistent with the user's operational preference. The initial configuration was not consistent until changed. |
| Firewall context | The archived public-zone output showed broad TCP/UDP port ranges `1024-65535`; the transcript separately recorded the Chroma listener bound to loopback (lines 8525–8546). | The broad firewall rule is not a Chroma-specific allow rule and should not be presented as a compensating control for Chroma. The loopback socket binding is the relevant recorded exposure control for the published endpoint. No exhaustive historical adversarial reachability test is claimed. |

#### Security interpretation

1. The historical deployment used the **same Chroma 1.5.9 digest** that is now blocked by CVE-2026-85664. The advisory's unauthenticated memory-exhaustion condition is therefore relevant to the historical software version as well as the current proposed pin.
2. The historical host inspection recorded a loopback-only published listener at `127.0.0.1:8100`. This materially reduced direct LAN exposure through that published socket compared with a wildcard/LAN bind. It does **not** prove the service was safe against local processes, compromised Odysseus components, prompt-injection-driven use of legitimate application paths, or every other possible network path.
3. The transcript documents a host bind mount for persistence and a later change to restart policy `no`. These operational choices do not mitigate the HNSW parameter vulnerability itself.
4. No Chroma compromise, exploitation, memory-exhaustion incident or data loss is documented in the reviewed historical record. Absence of a recorded incident is not evidence that the vulnerable condition was unexploitable or that the service was never exposed through another path.
5. The current Phase 1.4 architecture remains different: Chroma is selected as a separate internal-only service with a dedicated named volume at `/data`, no host-published port and independent backup/recovery. These are **design decisions**, not runtime-verified controls. The exact 1.5.9 image remains **BLOCKED — DO NOT PULL OR RUN**.

#### Current decision ledger — authoritative

| Question | Current disposition |
|---|---|
| Retain ChromaDB for vector RAG, semantic memory and vector-based tool retrieval? | **ACCEPTED** — user selected retention. |
| Chroma deployment shape? | **ACCEPTED DESIGN** — separate internal-only service, dedicated `/data` named volume, private app-to-Chroma network path, no host-published port, independent backup/recovery. Runtime implementation remains untested and unauthorized. |
| Use the exact 1.5.9 image digest? | **BLOCKED — DO NOT PULL OR RUN** pending a fixed, release-pinned candidate and fresh applicability/security review. |
| Treat historical loopback binding as proof the CVE was harmless? | **NO** — it is a compensating exposure reduction for one observed path, not a vulnerability fix or complete containment proof. |
| Re-ask whether Chroma should be retained? | **NO** — that decision is settled. |

**Superseded records:** §18.10's “Next decision requested” is historical and superseded by the accepted retention decision in §18.11. The DR-02 checklist row DB-05 is updated to reflect that decision. Earlier README checkpoint text that said the retention choice was undecided must be read as historical, not current.

**Next dependency:** find and review a non-blocked, immutable Chroma release; separately complete Gate 6 mount/runtime compatibility. Do not pull an image, build, create resources or begin Gate 7 until Gate 6 is formally closed. Functional runtime-test count remains **3/5 since v3.20**; this documentation reconciliation is not a runtime test. No archive snapshot is due. Installation remains **NOT AUTHORIZED**.

## 18.13 CHROMA-RELEASE-REVIEW-01 — fixed-release and source-validation review (2026-11-11)

**Review type:** READ-ONLY public release/registry review and upstream source inspection through GitHub. No Steam Deck commands, image pulls, local builds, container execution, dependency downloads, resource creation or host changes.

### Release status

- The official Chroma GitHub release page reviewed on 2026-11-11 still lists **1.5.9 as the latest stable release**. The same page's latest development release is `1.5.10.dev312`; the official container registry exposes later `1.5.10.dev` builds, including `1.5.10.dev326`. These development builds are not approved substitutes for a stable release.
- No fixed, stable, release-pinned image candidate was identified in this review. Therefore **no replacement candidate is accepted** and the existing `1.5.9` image remains **BLOCKED — DO NOT PULL OR RUN**.
- Registry pages show platform-specific digests for development builds, but a digest only establishes image identity/immutability. It does not make a development build suitable or establish complete provenance/security.

### Upstream source evidence for the fix direction

- The exact 1.5.9 source file `rust/types/src/hnsw_configuration.rs`, blob SHA `247879ffd4dd19688c802fe4b1e41a0e06a5ec98`, defines `ef_construction`, `ef_search` and `max_neighbors` as `usize` without maximum-range validators on those fields.
- Upstream commit [`fd5a216ac3cc94451f1a010725ad68454e8c2809`](https://github.com/chroma-core/chroma/commit/fd5a216ac3cc94451f1a010725ad68454e8c2809), titled “Validate HNSW resource bounds,” is dated 2026-09-30 and describes validation across collection creation, updates, schemas and legacy configuration loading, plus bounded generated test settings. The current `main` source file `rust/types/src/hnsw_configuration.rs`, blob SHA `bbc9faad5b3a46beaa6b2ff426e36ba889c10412`, now defines bounds including `ef_construction` 1–4096, `ef_search` 1–4096 and `max_neighbors` 2–128. This is evidence that the upstream development branch contains a relevant fix direction; it is **not evidence that an approved stable release or container image includes the fix**.
- The commit description references CI and prior review of the stacked change, but this audit did not independently run tests, verify a release artifact's source lineage, or verify signatures/attestations/SBOM for a candidate image.

### Disposition and next action

1. Retain the architectural decision: Chroma remains a separate internal-only service, with its own `/data` named volume, private app-to-Chroma connectivity, no host-published port and independent backup/recovery.
2. Keep the exact 1.5.9 digest blocked. Do not use `latest`, a mutable tag, a development tag, or a locally rebuilt image as an implicit workaround.
3. Recheck official stable release notes, release tags, the relevant HNSW validation source and immutable registry digest when a stable candidate appears. Then review the candidate's image user, entrypoint, writable paths, base-image/dependency exposure, provenance, multi-platform digests and compatibility with the accepted runtime contract before considering any pull.
4. While awaiting a suitable release, continue **read-only Gate 6** review of mount/runtime requirements that can be established independently of the final Chroma image. Do not begin Gate 7 until Gate 6 is formally closed.

**Gate status:** Gate 6 remains **OPEN**. No image candidate accepted; no image pulled; no runtime test or resource change. Functional runtime-test counter remains **3/5 since v3.20**. No five-test archive snapshot is due. Installation remains **NOT AUTHORIZED**.

---
## 18.14 Gate 6 temporary-filesystem compatibility — targeted pinned-source review (2026-11-11)

**Review type:** READ-ONLY source review at the exact Phase 1.4 pin `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`. No Steam Deck commands, builds, image pulls, container execution, dependency downloads, resource creation or host changes.

### Files and observed temporary-path behavior

| Pinned source | Evidence | Interpretation / limit |
|---|---|---|
| [`src/agent_tools/media_tools.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/agent_tools/media_tools.py), blob `e5915e4f5bffb04b48b4926100d9758472182985` | Uses Python `tempfile.TemporaryDirectory` for PDF OCR page images (up to 12 pages per call) and video-frame extraction; uses `NamedTemporaryFile` for rendered PDF page images. | These paths follow Python's default temporary-directory selection unless overridden by environment/configuration. The reviewed Dockerfile does not set `TMPDIR`; `/tmp` is therefore the intended default path in the proposed container. This is source review, not runtime confirmation. |
| [`src/media_ingress.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/media_ingress.py), blob `1761d1f261ce4225f4a86c914753d119ecdd791f` | Uses `TemporaryDirectory` to extract video frames, with active media limits controlling frame selection and aggregate encoded output. | Confirms a second application path uses temporary storage. The source limits bound selected work/output but do not establish a universal byte ceiling for all intermediate frame files. |
| [`src/document_processor.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/document_processor.py), blob `3c8d824337d3a3ba23186f120891223ff5e9c965` | Uses `NamedTemporaryFile` for extracted PDF embedded images and removes the temporary file in a `finally` path. | Cleanup is attempted on the normal/error path; a process crash or forced termination can still leave files until the tmpfs is destroyed. No direct `/var/tmp` or `/dev/shm` reference was found in these reviewed runtime files. |
| [`routes/document/document_routes.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/routes/document/document_routes.py), blob `5dbec707766255513b96e495786878a001b0ae34` | Document conversion creates a `TemporaryDirectory` and isolated LibreOffice profile. The route returns 503 if `soffice`/`libreoffice` is unavailable; the reviewed Dockerfile does not install LibreOffice. | Treat conversion as unavailable in this image unless a separately approved image/runtime change adds and validates the executable. Do not infer that the temp path is exercised in the proposed image solely because the route exists. |
| [`Dockerfile`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/Dockerfile), blob `fe6a6792fb0d706bfe944a17e33ab8c58d0b8781` | Installs application requirements and optional extras but defines no `TMPDIR` environment setting; build-time uses of `/tmp` are unrelated to the running container's temp workload. | Supports `/tmp` as the intended default runtime temporary directory, but does not prove the actual tmpfs mount, flags, free capacity or dependency compatibility. |

### Input limits and concurrency do not establish tmpfs capacity

Additional read-only inspection at the same pinned source found:

- `src/media_ingress.py` blob `1761d1f261ce4225f4a86c914753d119ecdd791f` defines default limits of four media files, 12 MiB per image source, 128 MiB per video source, 32 MiB per document/audio source, 24 MiB aggregate encoded media, 1,600-pixel maximum dimension, 40 million image pixels and eight ingress video frames. These are application-level input/output limits, not a direct bound on every intermediate temporary-file byte.
- `src/agent_tools/media_tools.py` blob `e5915e4f5bffb04b48b4926100d9758472182985` allows PDF inspection of up to 12 explicitly selected pages and up to 64 video observations in overview/dense-contact-sheet modes. Those paths are separate from the eight-frame media-ingress default and can produce multiple temporary images.
- `src/config.py` blob `fa8b17ce5d25ceb0bf4b2b761bb85d8bac7f12b7` defines a default 10 MiB upload size and `max_concurrent_uploads=3` per IP. That setting concerns upload concurrency/rate limiting; the reviewed source does not establish that it globally serializes Agent media-tool PDF/video work or bounds all temporary-directory lifetimes.
- No global semaphore or cross-tool temporary-storage budget was established by this targeted review. This is an evidence gap, not proof that the wider application has no such mechanism.

**Decision:** do not claim the 256 MiB `/tmp` ceiling is adequate based on these limits. Before any runtime compatibility experiment, the deployment design must define an enforceable concurrency envelope for temporary-file-producing operations and specify fail-closed/degraded behavior when the tmpfs is full. Runtime sizing must include the memory budget because tmpfs usage counts against the container memory limit. No limit was changed and no test was run.

### Gate 6 disposition

1. Keep the proposed `/tmp` policy at `rw,nosuid,nodev,noexec,mode=1777,size=256MiB` as a **provisional design ceiling**, not an accepted capacity result. PDF page rendering/OCR and video processing both write temporary image/frame files; source-level page/frame/output limits do not prove 256 MiB is sufficient for all allowed inputs or concurrency.
2. Do not make `/var/tmp` writable merely to accommodate uncertainty. No direct use was found in the targeted runtime files; the review was not an exhaustive dependency/syscall trace.
3. Keep `/dev/shm` bounded and `noexec` as designed, but do not claim compatibility or necessity proven: no direct use was found in the targeted application files and third-party/native dependency behavior remains unverified.
4. Before Gate 6 closure, define the intended maximum concurrent PDF/video work and a safe failure behavior when temporary storage is exhausted. Validate mount flags and real workload capacity only after the exact approved image and runtime plan exist and a separately approved experiment is authorized.
5. This source review does not close Gate 6 because the fixed stable Chroma image remains unidentified, the final image/runtime contract is not testable yet, and tmpfs sizing/compatibility remain unresolved. Gate 7 remains blocked until Gate 6 formally closes.

**Result:** targeted source findings recorded; no runtime test, image pull, build, resource creation or host change. Functional runtime-test counter remains **3/5 since v3.20**. No archive snapshot is due. Installation remains **NOT AUTHORIZED**.

---
## 18.15 Gate 6 temporary-work concurrency and exhaustion behavior — pinned-source review (2026-11-24)

**Review type:** READ-ONLY source-path review at the exact Phase 1.4 pin `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`. No Steam Deck commands, image pulls, builds, dependency downloads, container execution, resource creation or host changes.

### Execution and concurrency observations

| Pinned source | Blob SHA | Observed behavior | Security/capacity interpretation |
|---|---|---|---|
| [`src/agent_runs.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/agent_runs.py) | `ace10bd587ece1b974db5168efed8fba79411314` | `_RUNS` is keyed by session ID. `start()` replaces/cancels an in-flight run for that same session and creates an asyncio task to drain the generator. | This is a per-session replacement rule, not a process-wide admission limit. It does not bound simultaneous runs across different sessions. |
| [`routes/chat_routes.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/routes/chat_routes.py) | `373ae97abf5d378a40ed68fb694c044ba4a9219e` | The detached chat route calls `agent_runs.start(session, _safe_stream())`; resume/stop operations address the selected session/run. | Confirms the run manager participates in the chat execution path. No process-wide media-work semaphore was identified in the inspected route sections. |
| [`src/agent_tools/__init__.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/agent_tools/__init__.py) | `7689f6eadecb77602b3622dccc1ba28bbf704e7f` | Registers `extract_text`, `inspect_media` and `transcribe_media` tool handlers. No semaphore/queue wrapper is present in this registry. | Registry wiring does not itself establish a shared admission limit for media handlers. |
| [`src/agent_tools/media_tools.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/agent_tools/media_tools.py) | `e5915e4f5bffb04b48b4926100d9758472182985` | PDF OCR renders up to 12 pages inside `TemporaryDirectory`; selected OCR/image/video operations are dispatched using `asyncio.to_thread`. The earlier §18.14 review records video observation modes reaching 64 frames. | These are per-call bounds, not aggregate concurrent-byte bounds. The reviewed handlers do not establish a shared tmpfs budget or global PDF/video semaphore. |
| [`src/media_ingress.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/media_ingress.py) | `1761d1f261ce4225f4a86c914753d119ecdd791f` | Defines per-request media count, source-size, image-pixel, encoded-output and video-frame limits; uses temporary directories for video frame extraction. | Limits constrain individual inputs/outputs, not simultaneous requests, the sum of temporary files across sessions, or every intermediate decoded image size. |
| [`src/config.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/config.py) | `fa8b17ce5d25ceb0bf4b2b761bb85d8bac7f12b7` | `max_concurrent_uploads=3` is described as maximum concurrent uploads **per IP**; upload size is separately configured. | This is not a global media-tool execution limit and does not prove that Agent-side PDF/video tools are serialized. |

### Cancellation and temporary-file lifetime

- The run manager's cancellation is scoped to its asyncio task/session lifecycle. The media handlers offload selected blocking work with `asyncio.to_thread`.
- Cancelling the coroutine awaiting a worker thread does not, by itself, prove that the underlying blocking function has stopped. A temporary-directory context can therefore remain active while its worker continues. The reviewed code does not establish a separate process-wide worker-drain barrier or a tmpfs cleanup deadline for forced cancellation.
- PDF OCR catches exceptions and returns a tool error. The inspected source does not define a dedicated `ENOSPC` policy that distinguishes tmpfs exhaustion from other media-processing errors, guarantees a bounded retry, or places the Agent into a controlled degraded mode.
- This is a source-path finding, not a claim that all media jobs leak files or that cancellation always leaves work running. Normal context-manager cleanup remains present; abnormal termination and worker lifetime need explicit validation.

### Resulting workload-policy requirement

The current source evidence is insufficient to accept `size=256MiB` for `/tmp`. A defensible deployment contract must be enforced outside Agent prompt/tool behavior and must define at least:

1. A process-wide maximum number of simultaneous temporary-file-producing media operations, covering all sessions and all relevant ingress/tool routes.
2. A maximum admitted input/workload envelope per operation, including PDF page count/render scale and video frame count/resolution/duration; per-call defaults alone are not a global bound.
3. A bounded aggregate temporary-storage budget consistent with the container memory limit, accounting for tmpfs pages, decoded image buffers and other memory consumers.
4. Admission behavior when the concurrency or storage budget is reached: reject/defer before expensive work, rather than queueing an unbounded number of large jobs.
5. Explicit full-tmpfs behavior: surface a controlled per-operation failure, stop admitting new media work, avoid automatic retries that amplify pressure, preserve service health, and release temporary data when the worker actually exits.
6. Cancellation/shutdown behavior that accounts for in-flight worker threads and does not assume coroutine cancellation immediately terminates blocking work.

These are requirements for the future deployment wrapper/profile, not claims that upstream currently implements them. The final numbers must be derived from the exact image/runtime memory envelope and representative worst-case workload measurements; this source review does not select a concurrency count or increase/decrease the 256 MiB cap.

### Review completeness and next step

The source-path review covered the detached-run manager, chat route integration, media tool registry, media handlers, media-ingress limits and upload configuration at the exact pin. The 1.8 MB `src/agent_loop.py` was not fully retrieved for line-by-line dispatch analysis, and third-party/native library temporary allocation behavior was not exhaustively traced. Therefore the conclusion is deliberately scoped: **no enforceable process-wide media concurrency budget was identified in the reviewed paths**; it is not proof that no limiter exists anywhere in the repository or dependencies.

**Disposition:** keep `/tmp` at the previously defined provisional policy `rw,nosuid,nodev,noexec,mode=1777,size=256MiB`; do not call that capacity validated. Do not relax `/var/tmp` or `/dev/shm`. Continue read-only review of the remaining dispatch/worker path and recheck official Chroma stable releases. Gate 6 remains OPEN because the exact Chroma 1.5.9 pin is blocked, a fixed stable replacement has not been accepted, and the final runtime/tmpfs contract is unvalidated. Gate 7 remains blocked until Gate 6 closes.

**Result:** pinned-source concurrency/exhaustion review recorded; no runtime test, image pull, build, dependency download, resource creation or host change. Functional runtime-test counter remains **3/5 since v3.20**. No archive snapshot is due. Installation remains **NOT AUTHORIZED**.

---
### 18.16 Gate 6 — Agent dispatch, worker lifetime, admission semantics and Chroma stable-release recheck (2026-12-06)

**Review type:** READ-ONLY source-path and official-release review. Application source was inspected at the exact Phase 1.4 pin `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`. Official Chroma release and registry pages plus public CVE records were rechecked. No Steam Deck commands, image pulls, builds, dependency downloads, container execution, resource creation or host changes were performed.

### Agent dispatch and run lifecycle

| Pinned source | Blob SHA | Observed behavior | Interpretation |
|---|---|---|---|
| [`src/agent_loop.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/agent_loop.py) | `b3d4b1ff2ab7d9fc64a31c571848570b693f6f63` | `stream_agent_loop()` iterates the returned `tool_blocks` with a normal `for` loop. For each block it creates one `_run_tool()` asyncio task, drains its progress queue, then awaits that task's result before continuing to the next block. | Tool blocks emitted in one Agent turn are dispatched sequentially by this path; the inspected loop does not fan out a batch of media tools concurrently within that stream. This does not constrain other sessions or independent request paths. |
| [`src/agent_runs.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/agent_runs.py) | `ace10bd587ece1b974db5168efed8fba79411314` | The in-memory `_RUNS` registry is keyed by session ID. Starting a new run replaces/cancels the previous run for that same session; Stop cancels the selected run task. A detached run is drained by a background asyncio task. | Per-session replacement is not a process-wide admission limit. Independent sessions can each own a run. |
| [`routes/chat_routes.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/routes/chat_routes.py) | `373ae97abf5d378a40ed68fb694c044ba4a9219e` | Resumable chat streams call `agent_runs.start()` and return a subscription to the detached run. Closing an SSE subscription drops that subscriber; the detached drain continues until completion or an explicit Stop/replacement. | A browser/tab disconnect is not a worker-cancellation boundary for detached runs. |
| [`src/agent_tools/media_tools.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/agent_tools/media_tools.py) | `e5915e4f5bffb04b48b4926100d9758472182985` | Blocking PDF, image, ffmpeg and transcription work is dispatched through `asyncio.to_thread` in several handlers. The video-frame path awaits a worker thread while inside a `TemporaryDirectory`; frame extraction uses a subprocess timeout of 60 seconds per attempt. | The Agent awaits one tool at a time, but separate sessions can submit independent work to the default executor. The executor's implementation-level worker cap is not a media-specific admission policy and does not provide a bounded application queue or byte budget. |
| [`src/document_processor.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/document_processor.py) | `3c8d824337d3a3ba23186f120891223ff5e9c965` | PDF embedded-image OCR creates `NamedTemporaryFile(delete=False)` files and attempts unlink in a `finally` block. The PDF path may process up to three embedded images per page in this function. | Normal/error cleanup is present, but a process crash or forced termination can bypass Python cleanup. This path has no shared media-work admission gate in the inspected code. |

### Cancellation and temporary-worker termination

- The normal Agent dispatch loop cancels its asyncio tool task when the stream generator is closed. The detached-run manager can also cancel the run task through Stop or same-session replacement.
- Cancellation of an asyncio task awaiting `asyncio.to_thread` does **not** terminate the underlying Python thread or synchronously stop a blocking function already running there. The reviewed code does not add a worker cancellation token, process-wide worker-drain barrier, or cancellation-aware join for those thread operations.
- In the video-frame path, the coroutine owns the `TemporaryDirectory` context while awaiting `asyncio.to_thread(_run, ...)`. If cancellation unwinds that coroutine, directory cleanup can begin while the thread's ffmpeg subprocess is still running. The subprocess's 60-second timeout is a per-attempt backstop, not proof that coroutine cancellation immediately terminates the worker or that the whole media job has a total deadline.
- PDF OCR runs its page extraction inside a worker thread and a temporary-directory context. Cancellation of the awaiting coroutine does not stop that thread; its temporary files may remain allocated until the worker returns and executes its own cleanup.
- The separate [`src/media_ingress.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/media_ingress.py) path (blob `1761d1f261ce4225f4a86c914753d119ecdd791f`) defines per-request source/media limits and uses a temporary directory for video frames. Its synchronous ffprobe/ffmpeg calls have per-command timeouts (15 seconds for probe, 30 seconds for frame extraction); these do not constitute a shared cross-session admission limit.
- No dedicated `ENOSPC` handling contract was found in the reviewed media handlers that distinguishes full tmpfs from other tool failures, prevents pressure-amplifying retries, or gates new media work until capacity is available. This is a source finding, not a claim that every cancellation leaks files or that normal cleanup never runs.

### Upload admission semantics — correction to the earlier shorthand

| Pinned source | Blob SHA | Actual behavior |
|---|---|---|
| [`routes/upload_routes.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/routes/upload_routes.py) | `92bbb84ea54b8dd3607073c573b4942bee4a155b` | Before processing a request, the route counts recent upload events for the client IP and rejects when the count reaches `max_concurrent_uploads`. |
| [`src/upload_handler.py`](https://github.com/odysseus-dev/odysseus/blob/1c1509094963f9eb9445928d57f2856296057cf4/src/upload_handler.py) | `0d0a14065066b54f28252f14beecd8150d9a4f4b` | `max_concurrent_uploads` is set to 3; `count_recent_uploads()` counts events in a 10-second window. A separate per-IP sliding-window limit allows up to 60 file-upload events per minute. Each file event is recorded by `save_upload()`. |
 
The variable/comment name `max_concurrent_uploads` overstates what this code enforces: the route counts recent events, not currently in-flight upload handlers. The guard is per IP, not process-wide, and does not govern Agent PDF/video processing after upload. Per-file size validation is separate. This corrects the earlier §18.14/§18.15 shorthand that described the setting as an upload-concurrency bound.

### Workload-envelope and exhaustion contract required before runtime validation

The source review now establishes the relevant dispatch shape, but it does not produce a safe numeric capacity for the proposed 256 MiB tmpfs. The future deployment profile must enforce, outside Agent prompts/tool instructions:

1. **One shared admission boundary** for every enabled temporary-file-producing route: chat media ingress, Agent PDF/image/video tools, PDF attachment OCR and any enabled document conversion path. It must cover all sessions and direct API entry points, not only Agent tool calls.
2. **A process-wide active-job limit and bounded queue policy.** Prefer reject/defer-before-work when capacity is unavailable; do not allow an unbounded queue of large media jobs. If more than one application process/worker is permitted, the admission mechanism must coordinate across processes; a process-local semaphore alone is insufficient.
3. **Per-operation input and intermediate-work ceilings:** source bytes, page/frame count, image dimensions/pixels, video duration, render dimensions and maximum temporary bytes. A page/frame count alone does not cap the size of every intermediate image.
4. **An aggregate temporary-storage budget** that is consistent with the actual tmpfs hard limit and the container memory budget. Account for tmpfs pages, decoded image buffers and other memory consumers; do not treat tmpfs capacity as free memory.
5. **Cancellation tied to worker completion.** Long-running child processes must be terminated and reaped on cancellation/shutdown; a worker slot and its storage reservation must not be released until the blocking worker has actually exited. Temporary-directory cleanup must occur after worker termination, not merely after the awaiting coroutine is cancelled.
6. **Fail-closed exhaustion behavior.** On capacity exhaustion, reject new work with a controlled per-operation “temporary storage/workload capacity exhausted” result; do not automatically retry the same large operation; preserve the rest of the service; clean up only after the worker exits; and allow new admission only after capacity is genuinely available.
7. **No numeric concurrency value selected yet.** Derive it from representative worst-case workload measurements under the exact approved image/runtime and memory limit. The current `/tmp` policy `rw,nosuid,nodev,noexec,mode=1777,size=256MiB` remains a provisional design ceiling, not validated capacity.

This contract is a deployment requirement, not a claim that upstream currently implements it. No source code was modified.

### Official Chroma stable-release recheck (2026-12-06)

- The [official Chroma GitHub releases page](https://github.com/chroma-core/chroma/releases) still identifies **1.5.9** as the latest stable release; the latest surfaced pre-release is **1.5.10.dev326**.
- The [official Docker Hub tag listing](https://hub.docker.com/r/chromadb/chroma/tags) surfaces 1.5.10 development tags, including `1.5.10.dev326`; no fixed stable 1.5.10 image candidate was identified in the reviewed release/tag views.
- Public vulnerability records still describe CVE-2026-85664 as unbounded HNSW index parameters enabling unauthenticated memory exhaustion in Chroma 1.5.9. The [Red Hat CVE record](https://access.redhat.com/security/cve/cve-2026-85664) documents the memory-exhaustion/denial-of-service impact. The earlier audit's finding that upstream `main` contains validation changes is not evidence that a stable release/image includes them.

**Disposition:** Chroma retention remains accepted as a separate internal-only service. Keep the exact 1.5.9 digest **BLOCKED — DO NOT PULL OR RUN**. Do not substitute `1.5.10.dev326` or another development tag. No fixed stable candidate is accepted.

### Result and next dependency

The remaining targeted Agent dispatch/worker path has now been traced: tool blocks are sequential within one stream, while detached runs can coexist across sessions; the upload guard is a per-IP recent-event/burst limit, not a media-work concurrency limit; and cancellation does not guarantee termination of blocking thread work. The next Gate 6 task is to turn the requirements above into a concrete, enforceable deployment workload/exhaustion contract without inventing a concurrency number. Continue read-only stable-release checks until a fixed stable Chroma image candidate exists.

**Result:** pinned-source and official-release review only; no runtime test, image pull, build, dependency download, resource creation or host change. Functional runtime-test counter remains **3/5 since v3.20**. No archive snapshot is due. Gate 6 remains OPEN; Gate 7 must not begin until Gate 6 formally closes. Installation remains **NOT AUTHORIZED**.

---

### 18.17 Gate 6 — cross-path temporary-storage producers and workload classes (2026-12-06)

**Review type:** READ-ONLY source-path inventory at the exact Phase 1.4 pin `odysseus-dev/odysseus@1c1509094963f9eb9445928d57f2856296057cf4`. No Steam Deck commands, builds, image pulls, dependency downloads, container execution, resource creation or host changes.

This review extends §18.16 beyond the Agent media-tool path. Its purpose is to avoid designing a media admission gate that covers only chat tools while other enabled routes, scheduled tasks or response lifecycles continue writing to the same temporary filesystem.

#### Additional temporary-file producers

| Pinned source | Blob SHA | Observed path and lifecycle | Admission / storage implication |
|---|---|---|---|
| `routes/stt_routes.py` | `fb95b69cbe72afb2454ad55b8ab16a31ac044941` | `/transcribe` reads an uploaded audio body through `read_upload_limited` and calls `stt_service.transcribe(audio_bytes)` synchronously from the async route. | This is a separate direct API entry point, not an Agent tool. Its synchronous call can block that event loop; it is not a deliberate cross-process admission policy. |
| `services/stt/stt_service.py` | `25faf5e5aa3f71491463c8739ae60853aa5c296a` | Local faster-whisper transcription writes the audio bytes to a `NamedTemporaryFile(delete=False)`, transcribes by path, and unlinks in `finally`. The API-provider path instead sends an in-memory `BytesIO` upload. | Local STT belongs in the temporary-work inventory when enabled. The local model and decoded audio also require a separate RAM/compute budget. Provider mode does not use this local temp-file path. |
| `src/upload_limits.py` | `3d1904f5a8464123ce43c6e9fbab9b3f4fa1ef72` | `read_upload_limited` reads up to limit + 1 bytes and returns the payload as a Python `bytes` object. Defaults include 25 MiB STT audio, 10 MiB memory import and 25 MiB personal/style sample. | Upload caps constrain individual request bodies but the bytes are held in application memory; they are not a process-wide memory reservation or temporary-disk budget. Concurrent requests and decoded/intermediate representations need separate accounting. |
| `routes/email/email_helpers.py` | `d6987f7b29a606b8cc8cacec5fc0fb62308a6a0f` | `_extract_attachment_text` writes each qualifying PDF attachment (maximum 2,000,000 bytes per attachment) to a named temporary PDF, extracts text, and attempts unlink in `finally`. | This is a non-chat document-processing path. Per-attachment size is bounded, but the reviewed helper has no shared reservation with Agent media work. |
| `routes/email/email_pollers.py` | `ec9d6a8faa831e0556f81400137d2ad74128c5f4` | Scheduled email processing calls `_extract_attachment_text` for messages needing summary/reply work. The in-process scheduled poller delegates `_scheduled_poll_once` through `asyncio.to_thread`. | Scheduled background work can consume the same temporary storage independently of an interactive chat run. It must enter the same document/media admission boundary if enabled. |
| `routes/memory/memory_routes.py` | `7e163433d0dfb542a0b9da138ddb4d6af5464fbb` | Memory import accepts a bounded upload (default 10 MiB); PDF input is written to a named temporary file, passed to `_process_pdf` synchronously, then unlinked in `finally`. | Direct memory import is another PDF producer. The synchronous PDF processing occurs in the async route; the source does not establish a shared job gate. |
| `routes/auth_routes.py` | `f83482dad515348459e6012a693a0d7aa911deb9` | Writing-style extraction accepts a bounded personal upload (default 25 MiB), writes a named temporary file, then calls `extract_local_document` via `asyncio.to_thread`; the route unlinks the input in `finally`. | This is a direct document-extraction path. Cancellation of the awaiting coroutine does not itself stop the worker thread; cleanup/reservation must be tied to actual worker completion, not assumed from coroutine unwinding. |
| `routes/document/document_routes.py` | `5dbec707766255513b96e495786878a001b0ae34` | LibreOffice conversion creates its `TemporaryDirectory` inside the synchronous worker function, uses a 120-second subprocess timeout, and returns bytes after conversion. PDF form rendering/export creates one or more named temporary PDFs; `FileResponse` uses a post-send `BackgroundTask` to clean them. | The conversion worker owns its temp directory, a stronger cancellation-lifecycle pattern. Export reservations must remain held through response transmission and background cleanup, not merely until the route returns. The exact exceptional cleanup behavior across every export branch was not exhaustively audited here. |
| `routes/document/document_routes.py` | same blob as above | The signed-reply preparation path creates intermediate temporary PDFs, copies the final output into the persistent email compose directory, then unlinks intermediates on the normal path. | The compose copy is persistent staging, not `/tmp`; it needs a separate quota/retention/cleanup contract. Exceptional-path cleanup of every intermediate remains a follow-up source question. |

#### Other temporary and cache paths — separate resource classes

| Pinned source | Blob SHA | Observed path | Disposition |
|---|---|---|---|
| `routes/gallery/gallery_routes.py` | `373e3fe8939cbcbfcb6481a0dcba6d17edb265ee` | Optional GFPGAN face enhancement places model files under `tempfile.gettempdir()/gfpgan_models`. `ODYSSEUS_ALLOW_LOCAL_IMAGE_MODELS` defaults OFF; the path is reached only when local image models are explicitly enabled and the relevant package is available. | This is a model cache/download path, not short-lived per-job scratch. If the feature is ever enabled, redirect it to a deliberately bounded persistent cache or keep it disabled; do not silently consume the provisional 256 MiB `/tmp` budget. Image decoding/transforms also need RAM accounting. |
| `src/browser_identity.py` | `71131bf40680de6af80c5ab1eae99c0ed3c28822` | Browser producer stdout/stderr are captured in context-managed `TemporaryFile` objects. Timeout/cancellation kills and waits for the child; output is read with a 1 MiB + 1 post-completion check. | If this browser path is enabled, include its process and spool lifecycle. The read limit is checked after the child exits; it is not a write-time cap on the temporary output files. |
| `src/agent_tools/web_tools.py` | `627ed6c687daa1ff26518b80f31107adc304ed1d` | A `_new_screenshot_path` helper creates a named PNG in `/app/data/tmp/private-browser` or a `tempfile.gettempdir()` fallback. No live caller was found in this exact pinned file; a similarly named historical caller exists in a pre-wave file. | Do not count this helper as a confirmed active producer at the Phase 1.4 pin. Revisit only if a live caller is identified in the pinned source or the selected build changes. |
| `routes/shell_routes.py` | `b4684f779d207a5f6d5226c4646f47788c6e14b9` | Detached shell sessions use `tempfile.gettempdir()/odysseus-tmux` for logs and related session artifacts. | Operational logs/scripts can outlive the HTTP request or browser connection. Shell execution is excluded from the initial target profile; if ever reconsidered, it needs a separate operational-storage quota and retention policy, not the media-job semaphore. |
| `routes/cookbook_routes.py` | `848b0b0f259521553e128b3075d7225e9545f3db` | Cookbook detached jobs create runner scripts, logs and PID/status records under the shared `TMUX_LOG_DIR`; some jobs intentionally survive browser disconnect. | Cookbook/high-authority execution is excluded or deferred in the initial profile. If later enabled, detached job artifacts require their own bounded lifecycle and cleanup design. |
| `Dockerfile` | `fe6a6792fb0d706bfe944a17e33ab8c58d0b8781` | The build includes patched basicsr/GFPGAN/facexlib wheel handling; the runtime feature gate still defaults local image models OFF. | Package presence does not mean the model feature is enabled or its model weights are already present. Keep the feature gate and runtime cache disposition explicit. |

#### Consolidated workload classes

The expanded inventory shows that one undifferentiated “media semaphore” is not enough. The deployment design must distinguish at least these classes:

1. **Ephemeral document/media work:** Agent PDF/image/video tools, media ingress, local STT temp audio, scheduled email PDF attachment extraction, memory PDF import, writing-style document extraction, LibreOffice conversion and PDF form rendering/export. These paths share the proposed bounded `/tmp` capacity where they use the default temp directory. They need a common admission/reservation mechanism when enabled.
2. **In-memory upload and transform work:** `read_upload_limited` returns request bodies as bytes; image decode, OCR, transcription and model inference may expand memory substantially. This needs a RAM/compute budget distinct from disk reservations. tmpfs pages themselves also count against the container memory limit.
3. **Persistent caches and staging:** optional GFPGAN model weights and email compose attachments are not ordinary short-lived job files. They need explicit persistent locations, quotas, retention and cleanup/backup rules. Do not mix them into the ephemeral `/tmp` reservation pool.
4. **Operational detached-job artifacts:** shell/Cookbook logs, scripts and PID/status records can outlive a request. Those high-authority execution surfaces remain excluded/deferred for the initial profile; any later enablement requires a separate bounded operational-storage contract.
5. **Browser subprocess spooling:** context-managed stdout/stderr temp files are tied to child-process lifetime. If browser producer execution is retained, cap output while it is being written or use a bounded streaming/capture mechanism; a post-exit read limit alone does not bound spool growth.

#### Consequences for the enforceable deployment contract

- Admission must occur at every enabled producer boundary, including non-Agent routes and scheduled background jobs. A gate only around `src/agent_tools/media_tools.py` would be incomplete.
- Reservations must cover the entire resource lifetime: until the worker/process exits, until the `FileResponse` background cleanup runs, or until a persistent staging copy is committed and temporary intermediates are removed.
- A process-local semaphore is insufficient if more than one app process or independent poller can run. The accepted deployment must either enforce a single application process with proven single-owner background scheduling or use a cross-process reservation mechanism.
- For `asyncio.to_thread` paths, cancelling the awaiting coroutine does not stop the thread. The reservation and source file must remain valid until the worker actually completes. Where safe termination is required, use a supervised child process or another mechanism with a real cancellation/termination boundary.
- Synchronous CPU/PDF/STT work inside async routes should not be mistaken for admission control because it blocks the event loop; it also does not coordinate across processes.
- The initial profile should keep local image models, shell execution, Cookbook detached execution and unneeded browser capabilities disabled unless separately justified and bounded.
- On exhaustion, reject before starting expensive work, return a controlled capacity error, do not automatically retry, and admit new work only after the actual worker and cleanup lifecycle release the reservation.
- Numeric limits remain deliberately unselected. They must be derived from the exact image/runtime memory ceiling, actual enabled feature set, measured worst-case intermediate files, upload/body memory, and permitted worker/process topology.

**Scope limits:** this was a targeted source-path inventory, not an exhaustive audit of every dependency's temporary-file behavior, every route's exception cleanup, or all possible application feature combinations. The screenshot helper's active caller was not confirmed. Shell/Cookbook artifacts were classified separately because those execution surfaces are excluded/deferred from the initial profile. No global admission gate was identified in the paths inspected; this is not proof that no unrelated limiter exists elsewhere.

**Disposition:** the source inventory now covers the principal additional application-owned temporary producers found in the selected paths. The next Gate 6 design task is to write a feature-by-feature admission matrix for the exact initial deployment profile, decide which producers are enabled or excluded, and define the reservation/lifecycle interface that covers all enabled paths. Do not select numeric concurrency, queue, byte or memory values yet. Keep the 256 MiB `/tmp` ceiling provisional, Chroma 1.5.9 BLOCKED — DO NOT PULL OR RUN, Gate 6 OPEN, Gate 7 blocked, runtime counter 3/5 and installation NOT AUTHORIZED.

**Result:** pinned-source inventory only; no runtime test, build, image pull, dependency download, resource creation or host change. Functional runtime-test counter remains **3/5 since v3.20**. No archive snapshot is due.

---

### 18.18 User authorization and transition to staged implementation (2026-12-16)

The user explicitly changed the project authorization: “from now installation is authorized if needed”. This supersedes the prior conditional rule in §18.6 that required all gates to be GREEN/PASS before installation authorization.

**Authorization status: INSTALLATION AUTHORIZED — STAGED IMPLEMENTATION.**

The authorization covers necessary Odysseus deployment work within the existing direct rootless Podman architecture and project scope. It includes creating the dedicated project directory, pulling/building reviewed images, creating Odysseus-owned named volumes and internal networks, creating/running the application container, applying scoped configuration, and performing bounded verification/rollback. Routine steps within this scope do not require repeated approval.

The authorization does not approve unrelated host changes, privileged containers, broad host mounts, Podman socket access, device access, host firewall/DNS/routing/kernel/systemd changes, boot autostart, changes to protected services/projects, or provider credential/API operations. Any material expansion beyond the deployment scope requires a focused decision.

**Gate integrity:** Authorization is not acceptance. Existing gate statuses remain unchanged until supported by new evidence. Gate 6 remains OPEN; Gate 7 remains blocked/not accepted; ChromaDB 1.5.9 remains BLOCKED — DO NOT PULL OR RUN. The historical source pin is superseded as a staging candidate by active upstream dev commit 0c0309a147b96bdae32bd158464147be22be5c75 (2026-12-15); its immutable multi-architecture image digest is recorded in §18.19. It remains a development prerelease, and runtime verification is pending. The stock upstream image's writable-path contract, Bubblewrap containment dependency, inherited Agent subprocess networking, and build reproducibility gaps must be addressed in the selected initial profile.

**Implementation strategy:** prefer a restricted core application with high-authority Agent features disabled or removed, then add capabilities only after their security and lifecycle boundaries are implemented and verified. Do not delay a useful core installation solely for optional capabilities that remain excluded. Do not describe a source-only or disposable-probe result as actual application acceptance.

**Immediate next action:** execute the restricted Stage 1 core-app bootstrap described in §18.19 and the installation guide, then verify image provenance, non-root identity, read-only root, exact writable mounts, internal network isolation, loopback access, readiness and manual stop/restart. No protected Deck services are in scope. No protected Deck services are in scope.

---
### 18.19 PF-06 source baseline refresh and Stage 1 candidate (2026-12-16)

**Review scope:** read-only GitHub source, commit comparison, workflow status and publish-artifact/log review. No image was pulled to the Steam Deck, no build was run, and no host resource was created.

**Current upstream revision**

- Repository: odysseus-dev/odysseus, active default branch dev.
- Current reviewed commit: 0c0309a147b96bdae32bd158464147be22be5c75, title interim-1.0.4-dev.s1, dated 2026-12-15.
- This is seven commits ahead of the previously reviewed 2026-12-12 head 57c3bcea9fab5a45b3b5a3f6b122cc7fa8471f16.
- It is 243 commits ahead of the historical Phase 1.4 pin 1c1509094963f9eb9445928d57f2856296057cf4. The historical pin remains preserved as audit evidence; it is not the selected Stage 1 candidate.
- The separate odysseus-dev/odysseus-current repository remains an older initial public snapshot and is not the active deployment source.

**Build and published image evidence**

- The current commit's GitHub Actions CI, Native test suites, CodeQL and ci / docker publish workflows all completed with conclusion success.
- The publish workflow created the immutable tag ghcr.io/odysseus-dev/odysseus:1.0.4-dev.s1.0c0309a.
- The workflow's final multi-platform manifest inspection reported digest sha256:4837cfad77b313133951a184f7cec2cf19ed4221a9ccd391f2b7f32adc66e1b6. This digest is the candidate pull reference; use the digest, never the mutable dev tag.
- The AMD64 and ARM64 build artifacts were both present, and the merge-manifest job succeeded. Steam Deck x86_64 uses the AMD64 member of this manifest.
- The Dockerfile embeds ODYSSEUS_SOURCE_COMMIT in the image environment. The build workflow and OCI revision metadata identify the source revision. The exact local image metadata must still be verified after pull.
- Reproducibility remains incomplete: the Dockerfile base image is not pinned by digest, apt packages are not exact-version pinned, and the full Python dependency graph is not hash-locked. The published immutable image digest pins the runtime artifact but does not make the build reproducible.

**Security-relevant current source observations**

- The current source adds stricter internal app_api denial for sensitive shell, vault, import/export/backup-restore and MCP mutation/OAuth paths. The current native test suite includes privileged-boundary tests.
- ODYSSEUS_DISABLE_MCP=1 disables startup registration of built-in MCP servers. It does not by itself prove every user-configured external MCP server or every MCP management route is absent; Stage 1 must leave custom MCP unconfigured.
- Native model-reachable shell/Python execution uses src.containment.agent_spec(), requires filesystem, process-tree and wall-clock containment, and ships in enforcing mode. The Linux filesystem/process-tree path requires functional Bubblewrap. The current stock Dockerfile does not install Bubblewrap. On this image, native shell/Python execution must therefore fail closed; this is a deliberate Stage 1 limitation, not a feature to work around by switching to report-only mode.
- The application shell HTTP routes remain present for an authenticated human administrator. With no host mounts, no Podman socket and a rootless non-root container, that surface is container-scoped; it is not host-shell access. It must remain loopback-only.
- Native Agent subprocess networking is inherited by default. Stage 1 avoids this exposure by using an internal no-egress Podman network and by not configuring provider credentials or external MCP servers. This prevents Stage 1 cloud/local-model access; network expansion is a later separately designed stage.
- The app image's direct non-root startup path is supported: when the process starts as UID/GID 1000:1000, the entrypoint bypasses root ownership repair and runs docker/container_setup.py as that identity. Setup requires writable roots at /app/data, /app/logs, /app/.ssh, /app/.local, /app/.cache, /app/.npm, /app/bin, /app/.config, /app/llama.cpp and /app/services/cache/search. A read-only root therefore needs one persistent data volume plus explicit bounded writable overlays for the other paths.
- The strict container setup generates a one-time administrator password when none is supplied, stores it at /app/data/.initial_admin_password with mode 0600, and removes it after first login or password rotation. The password must be retrieved locally by the user and must not be copied into logs or this chat.
- ChromaDB remains optional at the application client boundary: if the service is unreachable, RAG/vector initialization returns unavailable/degraded state rather than preventing core application startup. The Stage 1 profile therefore omits ChromaDB 1.5.9 entirely. SearXNG and external search are also omitted; search is unavailable until a later approved service/egress stage.

**Stage 1 candidate deployment profile**

- Application: exact published multi-arch image digest above; container name odysseus-box.
- Identity: explicit MAP-F UID/GID mappings already accepted in §§18.5.7–18.5.10; container process 1000:1000; no --userns=auto, --userns=nomap or default implicit mapping.
- Root filesystem: read-only; all capabilities dropped; no-new-privileges; rootless Podman.
- Persistence: one named volume odysseus-data at /app/data, created with container-visible UID/GID 1000:1000. No host directory bind mounts.
- Ephemeral writable roots: bounded tmpfs at the nine additional application paths listed above plus /tmp (256 MiB). /dev/shm and /var/tmp remain read-only in Stage 1 because browser/ML shared-memory workloads are excluded. The /tmp ceiling is provisional and must be measured against the Stage 1 startup/health workload before acceptance.
- Network: dedicated Podman internal network odysseus-internal, no external egress; publish only 127.0.0.1:7011 to container port 7000. No LAN binding, host-gateway, host DNS, or external provider connectivity.
- Runtime: manual start/stop only; no restart policy, systemd unit or boot autostart. Initial candidate ceilings are 2 GiB memory, 2 CPUs and 128 PIDs, with container swap capped at 1 MiB; validate actual cgroup enforcement and startup footprint before treating them as accepted.
- Disabled/not configured: ChromaDB, SearXNG, provider API keys, LocalAI route, built-in MCP, custom MCP servers, background task runner, email pollers, host Docker access, native Agent shell/Python (fails closed because Bubblewrap is absent), and unattended integrations.
- Initial administrator: generated one-time password is stored only inside the protected data volume. Retrieve it directly on the Deck with the documented podman exec --user 1000:1000 ... cat /app/data/.initial_admin_password command, then store it in the user's password manager. Do not place it in the report or support transcript.

**Stage 1 acceptance status after the first successful installer run (2026-12-16)**

1. **PASS:** exact immutable digest was present; AMD64 architecture and embedded source commit were verified.
2. **PASS with follow-up inspection:** only the approved project root, named volume, internal network and app container were used. The installer validated/reused the partial resources from the first failed attempt. No host bind/socket/device mounts were reported. Inspect the actual network attachment separately because the summary reports `NetworkMode=bridge`.
3. **PASS (installer checks):** process UID/GID 1000:1000, exact effective MAP-F maps, `CapEff=0`, `NoNewPrivs=1`, read-only root, persistent data mount flags, all ten bounded tmpfs paths, and read-only `/dev/shm` and `/var/tmp` checks passed.
4. **PASS (installer checks):** `memory.max=2147483648`, `memory.swap.max=1048576`, `cpu.max=200000 100000`, and `pids.max=128` matched the intended limits.
5. **PARTIAL:** `/api/health` passed before and after restart, and the installer verified a data-volume marker survived stop/start. Authenticated first login, authenticated `/api/ready`, SQLite application-level persistence, and removal of the one-time password file after first login remain unverified.
6. **NOT YET TESTED:** native Agent shell/Python fail-closed behavior and built-in/custom MCP state require separate verification.
7. **PARTIAL:** the installer confirmed the tested TCP connection to `1.1.1.1:443` failed and the host listener was exactly `127.0.0.1:7011`. The report printed `NetworkMode=bridge`; inspect `.NetworkSettings.Networks` and `odysseus-internal` before accepting the network boundary. A single blocked TCP probe is not a complete egress assessment.
8. **PASS (installer checks):** manual stop/start and data-volume marker persistence passed. Exact rollback and backup/restore acceptance remain pending. Preserve the data volume; do not prune or remove resources broadly.

**Disposition:** the current upstream image has passed the first restricted core UI/auth startup and scoped container-enforcement checks, but Stage 1 is **not yet fully accepted**. Installation is authorized. Gate 6 remains OPEN pending authenticated application acceptance, network-attachment/egress verification, and remaining feature-boundary tests. Gate 7 remains blocked pending its full defined acceptance scope; the initial cgroup and tmpfs enforcement checks have now passed. Gates 8–14 remain incomplete as shown in §12.
### 18.20 Stage 1 installer script prepared (2026-12-16)

The controlled script is committed at:

- [stage1-install.sh](https://github.com/laconic-lab/projects/blob/main/odysseus/docs/second.installation/3.installation/scripts/stage1-install.sh)

It is designed for the recorded SteamOS 3.9.8 / kernel 7.2.15 / rootless Podman 6.0.2 baseline. It verifies the SteamOS version, kernel, Podman version, rootless mode, parent UID/GID maps, available storage, project-root integrity, partial-install resource ownership/state and host port 7011 before it pulls the image or creates deployment resources. A mismatch causes a stop; it does not repair or bypass the baseline.

If preflight passes, the script pulls the exact digest from §18.19, verifies AMD64 architecture and embedded source commit, creates the proposed project root and non-secret configuration, then creates only the named volume, internal network and Stage 1 container. It uses the explicit MAP-F UID/GID maps, non-root process identity, read-only root, all capabilities dropped, no-new-privileges, persistent data volume with noexec/nosuid/nodev, bounded tmpfs for the upstream writable roots, and read-only /dev/shm and /var/tmp. It binds only 127.0.0.1:7011 to container port 7000 and does not configure a restart policy.

The script tests the app health endpoint, effective UID/GID maps, process identity, zero CapEff, NoNewPrivs, read-only root, mount flags, cgroup memory/CPU/PID limits and memory.swap.max=1048576, blocked public TCP egress, exact loopback listener and data-volume persistence across manual stop/start, and the generated one-time administrator password file's mode 0600 and UID/GID 1000:1000 without displaying its value. It writes a timestamped report to the Deck Desktop. The one-time administrator password is not printed; the script prints only the command for the user to retrieve it locally.

A failed acceptance test stops only the exact Stage 1 container and preserves the data volume, network, project root and report. It performs no broad cleanup. The script does not use sudo, Distrobox, host bind mounts, host sockets, devices, package installation, SteamOS system-file changes, ChromaDB, SearXNG, provider credentials, external egress or autostart.

**Execution status (2026-12-16):** the first installer execution pulled and verified the pinned image but failed at `podman create` with exit 125 because Podman rejected `uid=1000` in a `--tmpfs` declaration. The project root, env file, `odysseus-data` volume and `odysseus-internal` network were preserved. The corrected installer was downloaded, passed `bash -n`, and executed successfully. It reused those exact resources, created and started `odysseus-box`, and completed its built-in health, identity/MAP-F, capability/no-new-privileges, read-only-root, mount-flag, `/dev/shm`/`/var/tmp`, cgroup, tested TCP-egress, loopback-listener and stop/start persistence checks. The report ended with `PASS: restricted core UI/auth container running at http://127.0.0.1:7011/`. However, its inspect summary printed `NETWORK=bridge`; actual `.NetworkSettings.Networks` attachment and internal-network properties must be inspected before accepting the network boundary. Authenticated first login/readiness, password-file removal, Agent shell/Python fail-closed behavior and MCP state remain untested. Preserve the running container, volume, network and project root.

Podman's [v6.0.2 `podman create` documentation](https://docs.podman.io/en/v6.0.2/markdown/podman-create.1.html) defines `--memory-swap` as the total memory-plus-swap ceiling and requires it to exceed `--memory`. The script sets `--memory=2147483648b` and `--memory-swap=2148532224b`, leaving exactly 1,048,576 bytes (1 MiB) for swap; it verifies `memory.swap.max=1048576` inside the container.
The initial script blob `b540bc93edbebebfc0c575a1958b6c871fab05d5` failed on the Deck at container creation with exit 125: `unknown mount option "uid=1000": invalid mount option`. The corrected script blob `4a18515eb8001370cd278b8548e992c4c7efad68` changes the application tmpfs mounts to `--mount type=tmpfs` with `U=true` and adds guarded reuse of the exact partial Stage 1 root, volume and internal network. On the second run, the user confirmed the corrected script passed `bash -n`; the image was already present and its architecture/source identity were reverified. Container ID `0ac3aba5cab0cbf7545ea677ce55c67a6a46761d21f7c59aa66acb8a71836715` was created and started. The installer completed its scoped checks: app health, process identity/MAP-F, zero effective capabilities, no-new-privileges, read-only root, data/tmpfs mount flags, `/dev/shm` and `/var/tmp` non-writable, cgroup memory/swap/CPU/PID values, blocked TCP connection to `1.1.1.1:443`, loopback-only listener `127.0.0.1:7011`, and data-marker persistence across stop/start. Its summary reports `NETWORK=bridge` from `.HostConfig.NetworkMode`; direct `.NetworkSettings.Networks` and internal-network inspection remain pending. Authenticated first login/readiness, one-time password-file removal, Agent shell/Python fail-closed behavior, MCP state and backup/restore remain untested. The one-time password is not included in the report. ShellCheck remains unavailable/not run.
### 18.21 Stage 1 network verification and MOUNT-02 audit-resource cleanup (2026-12-16)

**Network attachment — direct read-only inspection**

The user ran the following host commands as `deck`:

```bash
podman inspect --format 'NetworkMode={{.HostConfig.NetworkMode}} Networks={{json .NetworkSettings.Networks}}' odysseus-box
podman network inspect --format 'Name={{.Name}} Internal={{.Internal}} Driver={{.Driver}}' odysseus-internal
```

Observed results:

```text
NetworkMode=bridge Networks={"odysseus-internal":{"EndpointID":"","Gateway":"10.89.0.1","IPAddress":"10.89.0.3", ...}}
Name=odysseus-internal Internal=true Driver=bridge
```

The container is attached to the named `odysseus-internal` network. `NetworkMode=bridge` is the network-mode/driver label and does not mean that the container is attached to Podman's default bridge network. The network's `Internal=true` property is directly confirmed. This resolves the earlier attachment ambiguity and supports the configured internal-network boundary. It does **not** prove complete egress isolation: the installer's failed TCP connection to `1.1.1.1:443` is one scoped probe only. Broader egress policy and all remaining Stage 1 acceptance checks remain open. Do not close Gate 6 or Gate 7 on this evidence alone.

**Retirement of obsolete MOUNT-02 audit resources**

The old audit probe container was removed after inspection confirmed that its only mount was the dedicated volume `odysseus-mount02-data-20261109`. The user had already verified `MountCount=0` and that no containers referenced the volume.

Container removal:

```bash
podman rm odysseus-mount02-probe-20261109
```

Observed output:

```text
odysseus-mount02-probe-20261109
```

Exact volume removal and absence verification:

```bash
podman volume rm odysseus-mount02-data-20261109
podman volume inspect odysseus-mount02-data-20261109
```

Observed output:

```text
odysseus-mount02-data-20261109
[]
Error: no such volume odysseus-mount02-data-20261109
```

Both obsolete resources are confirmed removed. No broad prune was used. The current Stage 1 container, `odysseus-data` volume, `odysseus-internal` network and project root were preserved. This is scoped cleanup evidence, not a Gate 6/7 acceptance result.

**Other Stage 1 status**

The corrected installer completed its scoped checks and reported the restricted core UI/auth container running at `http://127.0.0.1:7011/`. The installer and network evidence are summarized in §18.20 and the [Installation Journey](../3.installation/ODYSSEUS-INSTALLATION-JOURNEY.md). Remaining work includes authenticated first login/readiness, one-time password-file removal, Agent shell/Python fail-closed behavior, MCP state, backup/restore, exact rollback and any further egress assessment required by the gate definitions.

## 19. Change log

Entries are ordered by version, newest first. Each row records one canonical-document revision; runtime-test results are distinguished from read-only reviews and documentation-only changes in the entry text.

| Version | Date | Change |
|---|---|---|
| 3.61 | 2026-12-16 | Recorded direct confirmation that `odysseus-box` is attached to `odysseus-internal` with `Internal=true`; clarified that `NetworkMode=bridge` is not default-bridge membership. Recorded exact removal and absence verification of the obsolete MOUNT-02 probe container and orphaned volume. Updated current handoff to post-install Stage 1 acceptance; Gate 6/7 remain open and no complete egress or application acceptance is inferred. |
| 3.60 | 2026-12-16 | Recorded the corrected Stage 1 run: container started and scoped health, MAP-F, capability, mount, cgroup, tested TCP-egress, loopback and persistence checks passed. Flagged `NetworkMode=bridge` for direct network-attachment inspection; authenticated login/readiness, Agent/MCP and backup/restore remain pending. Gate 6 OPEN; Gate 7 remains blocked pending its full scope. |
| 3.57 | 2026-12-16 | Added the exact Podman 6.0.2 `podman create` reference for total-memory-plus-swap semantics and recorded the byte-exact 2 GiB memory / 1 MiB swap calculation used by the Stage 1 script. |
| 3.56 | 2026-12-16 | Reconciled the audit's top-level authority/verdict language with the user's explicit 2026-12-16 Stage 1 authorization. Clarified that authorization does not pass Gate 6/7 or admit later capabilities; historical no-authorization statements remain tied to their dated decisions. |
| 3.55 | 2026-12-16 | Corrected the Stage 1 Podman memory-swap setting: Podman interprets --memory-swap as total memory plus swap and requires it to exceed --memory. The installer now sets 2049 MiB total against a 2048 MiB memory limit, capping swap at 1 MiB, and verifies memory.swap.max=1048576. |
| 3.54 | 2026-12-16 | Corrected the Stage 1 swap ceiling to 1 MiB above the 2 GiB memory limit, matching Podman's total-memory-plus-swap semantics; installer verifies memory.swap.max=1048576. This prevents the app container from consuming host swap during the restricted bootstrap; the installer verifies the cgroup value. No host execution yet. |
| 3.53 | 2026-12-16 | Tightened the Stage 1 installer to verify the generated one-time administrator password file's mode/ownership without exposing its value. Clarified that /dev/shm remains read-only in Stage 1; bounded writable shared memory is deferred until a browser/ML workload is separately admitted. No host execution yet. |
| 3.52 | 2026-12-16 | Committed the Stage 1 restricted installer script. Added strict SteamOS/kernel/Podman/MAP-F preflight, immutable digest/source verification, explicit five-segment UID/GID mapping, read-only root, noexec/nosuid/nodev persistent data, bounded tmpfs, read-only /dev/shm and /var/tmp, internal no-egress networking, loopback-only publication, cgroup/health/mount/egress/persistence tests, and failure preservation. No host execution yet; Gate 6 OPEN and Gate 7 blocked. |
| 3.51 | 2026-12-16 | Refreshed PF-06 to active upstream commit 0c0309a147b96bdae32bd158464147be22be5c75 (1.0.4-dev.s1), recorded the successful CI/native-test/CodeQL/publish runs and immutable multi-arch image digest sha256:4837cfad..., and defined a restricted Stage 1 core-app candidate. Captured direct non-root startup, exact writable-root contract, fail-closed Bubblewrap limitation, MCP/app_api restrictions, internal no-egress network and initial resource ceilings. No image pull, build, host resource creation or runtime test; Gate 6 OPEN and Gate 7 blocked. |
| 3.50 | 2026-12-16 | Superseded the historical conditional installation-authorization rule with the user's explicit authorization for staged Odysseus implementation. Defined scope boundaries, preserved unresolved gate statuses, and changed the next action to source-baseline reconciliation and a restricted core-app deployment contract. No technical gate was marked PASS by authorization alone. |
| 3.49 | 2026-12-06 | Added §18.17 targeted pinned-source inventory of additional temporary producers and distinct resource classes: local STT, scheduled email PDF attachment extraction, memory import, writing-style document extraction, LibreOffice conversion, PDF form render/export, persistent compose staging, optional GFPGAN model cache, browser subprocess output spooling, and detached shell/Cookbook artifacts. Distinguished ephemeral `/tmp` work from in-memory uploads/decoding, persistent caches/staging and operational logs; recorded response-background-cleanup and worker-lifetime reservation requirements. Defined the next Gate 6 task as an enabled-feature admission matrix and reservation/lifecycle interface, without selecting numeric limits. Kept Chroma 1.5.9 blocked, `/tmp` 256 MiB provisional, Gate 6 OPEN, Gate 7 blocked, runtime counter 3/5 and installation NOT AUTHORIZED. Read-only source review only; no runtime test or host/resource change. |
| 3.48 | 2026-12-06 | Added §18.16 to complete the targeted pinned-source Agent dispatch/worker trace. Confirmed tool blocks are sequential within one stream, detached runs are keyed/replaced per session and may coexist across sessions, and cancellation of an asyncio task does not terminate blocking `asyncio.to_thread` work. Clarified video temporary-directory cleanup can race an outstanding ffmpeg worker; PDF worker cleanup remains tied to worker completion. Corrected upload admission semantics: the setting named `max_concurrent_uploads=3` counts per-IP events in a 10-second window, with a separate 60-per-minute event cap; it is not an in-flight or global media-work limit. Defined the required process-wide workload, bounded queue, per-operation/aggregate storage, cancellation and ENOSPC contract without selecting unsupported numeric capacity. Rechecked official Chroma releases: 1.5.9 remains latest stable; 1.5.10.dev326 is a development prerelease; no fixed stable candidate accepted. Kept `/tmp` 256 MiB provisional, Chroma 1.5.9 BLOCKED — DO NOT PULL OR RUN, Gate 6 OPEN, Gate 7 blocked, runtime counter 3/5 and installation NOT AUTHORIZED. Read-only source/public-release review only; no runtime test or host/resource change. |
| 3.47 | 2026-11-24 | Added §18.15 pinned-source review of detached-run concurrency, chat integration, media tool dispatch, media-ingress limits, upload rate configuration and temporary-storage exhaustion behavior. Found only per-session run replacement and per-IP upload concurrency in the reviewed paths; no enforceable process-wide media semaphore or aggregate tmpfs budget was identified. Recorded cancellation/worker-lifetime and ENOSPC handling gaps, required an externally enforced global workload envelope, and scoped completeness limits because the full 1.8 MB agent loop and third-party internals were not exhaustively traced. Kept `/tmp` 256 MiB provisional, Chroma 1.5.9 blocked, Gate 6 OPEN, runtime counter 3/5, and installation NOT AUTHORIZED. Read-only source review only; no runtime test or host/resource change. |
| 3.46 | 2026-11-11 | Extended §18.14 with pinned-source input-limit/concurrency review: media ingress defaults permit 128 MiB video inputs and eight frames, while Agent media tools can inspect up to 64 video observations or 12 PDF pages; upload concurrency configuration does not establish a global media-tool semaphore. Explicitly left 256 MiB `/tmp` capacity unproven and required an enforceable concurrency envelope plus safe full-tmpfs behavior before runtime validation. No runtime test, image pull, build, resource creation or host change; counter remains 3/5 since v3.20; no archive snapshot due. Chroma 1.5.9 remains blocked and installation remains NOT AUTHORIZED. |
| 3.45 | 2026-11-11 | Added §18.14 targeted read-only temporary-filesystem compatibility review at the exact Phase 1.4 source pin. Recorded Python tempfile use for PDF OCR/rendering and video-frame extraction, source blob identities, absence of TMPDIR in the reviewed Dockerfile, and the limit of source-only evidence for the 256 MiB `/tmp` cap. Kept `/tmp` capacity provisional, `/var/tmp` non-writable, and `/dev/shm` bounded pending final image/runtime and workload validation. Gate 6 remains OPEN; Chroma 1.5.9 remains blocked and no fixed stable candidate was found in §18.13. No runtime test, image pull, build, resource creation or host change; counter remains 3/5 since v3.20; no archive snapshot due. Installation remains NOT AUTHORIZED. |
| 3.44 | 2026-11-11 | Added §18.13 CHROMA-RELEASE-REVIEW-01 after read-only official release/registry and upstream source review. No fixed stable release candidate was identified: 1.5.9 remains the latest stable release in the reviewed release page, while observed 1.5.10 tags are development builds. Confirmed upstream `main` contains HNSW resource-bound validation at commit `fd5a216ac3cc94451f1a010725ad68454e8c2809`, but did not treat that as proof a stable image includes the fix. Kept 1.5.9 BLOCKED — DO NOT PULL OR RUN; next step is read-only Gate 6 mount/runtime review independent of the final Chroma image. No image pull, build, runtime test, resource creation or host change; functional runtime-test count remains 3/5 since v3.20; no archive snapshot due. Installation remains NOT AUTHORIZED. |
| 3.43 | 2026-11-11 | Recovered and restored the missing historical §19 entries for v3.40 and v3.33 from their corresponding prior canonical audit revisions and verified the original descriptions against GitHub commits `778163efda22d2f73713bfac8daa01c6c48a9bd7` and `73fe9e9b74c3a1cd62785f0ada677e79dd9202ff`. Historical descriptions were preserved verbatim. No test, runtime resource, image, build or host action; functional runtime-test count remains 3/5 since v3.20. Installation remains NOT AUTHORIZED. |
| 3.42 | 2026-11-11 | Added §18.12 read-only reconciliation of the archived first-installation ChromaDB baseline: same 1.5.9 digest, loopback-only published listener observed at 127.0.0.1:8100, historical host bind mount, telemetry setting, initial unless-stopped policy later changed to no, and broad firewall-range limitation. Explicitly distinguished historical exposure reduction from vulnerability mitigation or proof of harmlessness; recorded no documented incident as absence of evidence, not proof of safety. Marked §18.10's retain/omit request superseded, updated DR-02 DB-05 to the accepted retention decision, and updated the current handoff/version. Gate 6 remains OPEN; 1.5.9 remains BLOCKED — DO NOT PULL OR RUN; runtime counter remains 3/5; no runtime test, image pull, resource or host change. Installation remains NOT AUTHORIZED. |
| 3.41 | 2026-11-10 | Recorded the user's decision to retain ChromaDB as a separate internal-only service and completed a read-only review of the pinned 1.5.9 image's public digest, upstream Rust Dockerfile/config and vulnerability evidence. CVE-2026-85664 blocks the exact 1.5.9 image pin; explicitly prohibited pull/run while retaining the architecture decision. Defined the tmpfs design policy: `/tmp` bounded 256 MiB rw,nosuid,nodev,noexec; `/var/tmp` non-writable; `/dev/shm` bounded at 65,536,000 bytes rw,nosuid,nodev,noexec. Gate 6 remains OPEN pending a non-blocked Chroma image candidate and runtime compatibility; Gate 7 must account for tmpfs memory. No runtime test, image pull, build, resource creation or host change; runtime counter remains 3/5. Installation remains NOT AUTHORIZED. |
| 3.40 | 2026-11-10 | Added pinned-source review of ChromaDB and temporary filesystem paths (§18.10). Confirmed Chroma is not required for core SQLite/JSON persistence but backs document RAG, semantic memory and vector tool retrieval; omission degrades those features. Retention design requires a separate service, `/data` named volume, private network and separate backup. Confirmed `/tmp` use for PDF temporary-image processing; no direct `/var/tmp` or `/dev/shm` use found in reviewed app files, with dependency compatibility still open. Updated Gate 6 row and §18 handoff. No runtime test or resource change; functional runtime counter remains 3/5. Installation remains NOT AUTHORIZED. |
| 3.39 | 2026-11-10 | Recorded MOUNT-02-RO-04 functional negative-write PASS: UID/GID 0:0, all five inspected capability sets zero, `/app` owner 0:0 mode 1755; exclusive create returned errno 30 / EROFS and marker remained absent. Exact container stopped and verified; SIGTERM timed out and Podman escalated to SIGKILL. Functional runtime-test counter advances from 2/5 to 3/5 since unchanged v3.20. Updated Gate 6 and handoff; ChromaDB and writable tmpfs policy remain open; Inspector deferred. Installation remains NOT AUTHORIZED. |
| 3.38 | 2026-11-10 | Recorded MOUNT-02-RO-03 root identity/capability inspection PASS: UID/GID 0:0, all five inspected capability sets zero, `/app` owner 0:0 mode 1755; no write attempted. Read-only inspection only; functional runtime-test counter remains 2/5. |
| 3.37 | 2026-11-10 | Recorded MOUNT-02-RO-02 live mount and path metadata inspection: UID/GID 1000:1000; /tmp, /var/tmp and /dev/shm are separate writable tmpfs mounts; /app is read-only fuse-overlayfs (mount ro and statvfs RO) but mode 1755 is DAC-confounded for a negative-write test; /app/data is separate writable ext4 named volume. Probe stopped and verified; SIGTERM timed out after 5 seconds and Podman escalated to SIGKILL. No writes. Acceptance-test counter remains 2/5; installation NOT AUTHORIZED. |
| 3.36 | 2026-11-09 | Recorded MOUNT-02-RO-01 read-only mount/tmpfs/image-volume/rootfs-diff inventory: exact stopped container verified; one explicit RW named volume at /app/data; Tmpfs empty; ShmSize 65536000 recorded without claiming live /dev/shm behavior; no image-declared volumes; rootfs diff only A /app and A /app/data. Runtime negative writes and temporary-path permissions remain untested. Runtime counter remains 2/5; installation NOT AUTHORIZED. |
| 3.35 | 2026-11-09 | Recorded MOUNT-02 Stage C runtime PASS for the exact disposable probe: /app/data mount activated; runtime UID/GID 1000:1000; marker write/readback and ownership passed; content and ownership persisted across restart. Preserved both SIGTERM timeout/SIGKILL escalations and final exited state. Container, volume and marker retained. Runtime counter advanced to 2/5 since v3.20; Gate 6 remains open for unresolved Inspector/negative-write/application compatibility questions; installation NOT AUTHORIZED. |
| 3.34 | 2026-11-09 | Recorded MOUNT-02 Stage B2 read-only inspection PASS: exact container ID/image, stopped state, user 1000:1000, equivalent effective UID/GID map after adjacent-range coalescing, read-only root, network none, no published ports, configured no-new-privileges and cap-drop-all, one RW named-volume attachment at /app/data, and volume UID/GID 1000:1000. Retained limitations: EffectiveCaps/BoundingCaps null while stopped; MountCount=0 and NeedsCopyUp=true; runtime mount/write/readback not demonstrated. Both resources retained. Runtime-test counter remains 1/5; installation NOT AUTHORIZED. Next: prepare Stage C command for separate approval. |
| 3.33 | 2026-11-09 | Recorded MOUNT-02 Stage B resource creation with the exact approved command and user-supplied completion output: dedicated named volume created and restricted container ID 9e8747dd89a928520beef95079077ddc815003c065b43b0bee0733e020e5577c created but not started. Python remains unexecuted; configuration and mount behavior await read-only Stage B2 inspection. No cleanup; resources intentionally retained. Runtime-test counter remains 1/5 since v3.20; installation remains NOT AUTHORIZED. |
| 3.32 | 2026-11-09 | Recorded MOUNT-02 Stage A read-only preflight PASS with exact user command/output: rootless Podman 6.0.2, cached Python image ID and linux/amd64, unused exact container/volume names, and current rootless UID/GID maps. No resources changed; preflight is not a runtime test; counter remains 1/5 since v3.20. Gate 6 runtime validation remains open; Stage B requires separate explicit approval. |
| 3.31 | 2026-11-09 | Recorded MOUNT-02-REVIEW-01 read-only source reconciliation at the pinned Odysseus commit; identified one provisional RW named-volume candidate at /app/data, excluded upstream convenience mounts, deferred the unselected Inspector mount and preserved ChromaDB as unresolved. Updated Gate 6 handoff and current 1/5 runtime-test counter. No runtime test or resource creation; installation remains NOT AUTHORIZED. |
| 3.30 | 2026-11-09 | Reconciled Phase 1.4 documentation with the shared Deck Engineering & Security Baseline; recorded alignment matrix, explicit /home/deck/odysseus-box/ durability convention and Distrobox dedicated-HOME reminder. Preserved v3.29 unchanged before restructuring. No runtime tests, host changes or installation authorization. |
| 3.29 | 2026-11-08 | Recorded VOL-05-MAP-G exact cleanup PASS with the exact command supplied and complete user-provided output. Both approved resources were removed and independently verified absent (exit code 1 for each absence check). Updated Gate 5, continuation handoff and next dependency to Gate 6 candidate mount allowlist. Cleanup is not a runtime test; count remains 1/5 since unchanged v3.20 snapshot. Repaired malformed literal newline between v3.28 and v3.27 changelog rows. Installation remains NOT AUTHORIZED. |
| 3.28 | 2026-11-08 | Corrected the Stage D actual-output transcript to preserve the complete user-supplied `podman volume inspect` JSON, including Labels, Scope, Options and LockNumber; no result or status changed. |
| 3.27 | 2026-11-08 | Recorded VOL-05-MAP-G Stage D read-only ownership inspection: `podman unshare stat/find` confirmed volume directory UID/GID 1000:1000 mode 755 and discovered `mapg-proof.txt` UID/GID 1000:1000 mode 600; ordinary host `ls -lan` returned Permission denied. Classified Stage D PARTIAL overall, preserving the successful namespace-view result and unavailable ordinary-host view. No resource cleanup or host permission change; runtime counter remains 1/5 since unchanged v3.20 snapshot. Next is exact disposable container/volume cleanup and independent absence verification. Installation remains NOT AUTHORIZED. |
| 3.26 | 2026-11-08 | Recorded VOL-05-MAP-G Stage C runtime probe PASS with exact user-supplied command and output: process UID/GID 1000:1000; volume directory ownership 1000:1000 mode 0755; readback match true; proof-file ownership 1000:1000 mode 0600; start/attach and container exit code 0; OOM false; logs repeat successful output. Did not claim separately observed fsync or infer proof-file path. Container and volume remain present; no cleanup/restart. Runtime counter advanced to 1/5 since unchanged v3.20 checkpoint. Updated §12 and §18 handoff; next is read-only host-side ownership inspection through podman unshare, then separate cleanup. Recorded user's conditional rule: installation status changes from NOT AUTHORIZED to AUTHORIZED only after every required gate and final acceptance is evidence-backed GREEN/PASS with no unresolved blocker; this isolated PASS does not authorize installation. |
| 3.25 | 2026-11-08 | Recorded VOL-05-MAP-G Stage B2 read-only inspection: exact container ID/name and stopped state verified; cached image/digest, process identity, normalized UID/GID maps, no-network/read-only-root/capability/no-new-privileges settings and read/write /probe volume mount matched the intended design. Volume metadata reported UID/GID 1000:1000, MountCount 0 and NeedsCopyUp true; explicitly retained that these do not prove application-process write access. Python probe remains unexecuted. Stage B2 is read-only, so runtime-test count remains 0/5 since the unchanged v3.20 archive checkpoint. Authorized next gate is Stage C bounded execution in the existing disposable container, followed by result inspection before cleanup. No resource or host configuration changed. |
| 3.24 | 2026-11-08 | Recorded VOL-05-MAP-G Stage B: created the disposable named volume with UID/GID 1000 and created the stopped restricted probe container using the MAP-F-validated explicit UID/GID maps, exact cached image, no network, read-only root, dropped capabilities, no-new-privileges and UID/GID 1000:1000. Recorded full container ID; container was not started. Stage B2 read-only inspection is next; runtime-test count remains 0/5 since v3.20. No image pull, package/service/host configuration change. |
| 3.23 | 2026-11-08 | Corrected the §18 handoff's stale canonical-version reference (v3.21 → v3.23) and clarified the current 0/5 runtime-test counter since the unchanged v3.20 checkpoint. Marked the DR-02 checklist's 3/5 count explicitly historical. Formalized VOL-05-MAP-G as the next dependency with a read-only preflight followed by separate explicit approval before any volume/container creation. No runtime test or resource/host change. |
| 3.22 | 2026-11-08 | Added §18.5.7 as a transcript supplement preserving the complete user-executed shell wrappers for VOL-05-MAP-F Stages B, B2, C and D, including headings, status capture and completion markers. The runtime result, cleanup, v3.20 archive snapshot and next gate are unchanged. Documentation-only correction; no new test or resource/host operation. |
| 3.21 | 2026-11-08 | Completed the five-test consistency review and created the unchanged v3.20 archive checkpoint at archive/2026-11-08/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT-v3.20.md. Fetched the archived file and verified its content exactly matches the v3.20 canonical snapshot (blob SHA 4f7200fdb94f80a21e28a7a6d9a0db38e51d036e). Incremented the active canonical version to 3.21 and reset runtime-test accounting to 0/5 since the v3.20 checkpoint. Next gate remains a separately approved disposable named-volume ownership/write compatibility probe using the validated explicit map; no resource creation is authorized by this documentation update. |
| 3.20 | 2026-11-08 | Recorded VOL-05-MAP-F Stages B, B2, C and D: Podman 6.0.2 accepted the five explicit UID/GID map segments without --userns; inspection confirmed the restricted created configuration and normalized maps; runtime process reported UID/GID 1000:1000 and matching /proc maps with exit code 0; exact container removal and independent name/full-ID absence checks passed. Marked MAP-F PASS for parser/engine acceptance and runtime namespace identity, while keeping volume ownership/write compatibility and application-image numeric ownership unresolved. Runtime-test count advances to 5/5 since v1.2; consistency review and unchanged v3.20 archive snapshot are due before another runtime test. Next proposed gate is a separately approved disposable named-volume ownership/write probe using the validated map. No image pull, volume, network, package, service or host configuration change. |
| 3.19 | 2026-11-08 | Recorded VOL-05-MAP-F Stage A read-only preflight exactly as supplied: Podman 6.0.2, exact cached Python image ID present (linux/amd64), and unique temporary container name available. All four checks passed; no container or other resource was created and no image was pulled. Runtime-test count remains 4/5 because Stage A is a read-only preflight. Recorded that the user's conditional approval is now cleared by review of the passing preflight; Stage B create may proceed under the exact previously approved command, with Stage C held until the create result is reviewed. No installation or host configuration change. |
| 3.18 | 2026-11-08 | Recorded VOL-05-MAP-E read-only local verification: identified the exact installed Podman 6.0.2 build and confirmed the CLI exposes `--uidmap strings`, `--gidmap strings` and `--userns string`; this does not prove repeated-map parser/engine acceptance. The pinned Compose application image `ghcr.io/odysseus-dev/odysseus:latest` is not cached, so no application-image numeric ownership inspection was possible and no pull was attempted. Advanced to VOL-05-MAP-F exact disposable runtime-probe proposal, pending separate approval. No resources or host settings changed; runtime-test count remains 4/5; no archive snapshot triggered. |
| 3.17 | 2026-11-08 | Recorded VOL-05-MAP-D design-only explicit UID/GID mapping arithmetic. Candidate full map uses parent namespace IDs 1–65536, maps container root to host 100000, and maps application 1000:1000 to host 100999:100999, matching the VOL-04 unshare ownership arithmetic. Candidate is not release-verified or runtime-approved; local parser verification is next. No runtime resources or host settings changed; count remains 4/5; no archive snapshot triggered. |
| 3.16 | 2026-11-08 | Recorded VOL-05-MAP-C read-only official documentation/source semantics review. Explicit --uidmap/--gidmap are documented as creating a new user namespace and conflicting with --userns; source model descriptions require IDMappings for UserNS=private, consistent with VOL-04's error. Exact v6.0.2-tagged source retrieval remained unavailable, so the version-pin limitation is explicit. No runtime or host changes; count remains 4/5; no archive snapshot triggered. |
| 3.15 | 2026-11-08 | Recorded VOL-05-MAP-B read-only Podman configuration/package review. No active user-namespace or ID-map override was found in the inspected config locations; userns = "host" in the packaged main config is commented out. Local help does not define --userns=private semantics. Pinned-release documentation/source review is the next gate. No resource or host configuration changed; runtime-test count remains 4/5; no archive snapshot triggered. |
| 3.14 | 2026-11-08 | Recorded VOL-05-MAP-A read-only mapping inspection: reconfirmed Podman's rootless UID/GID maps and subordinate-ID allocation, distinguished host and podman-unshare namespace views, recorded explicit mapping CLI options and helper metadata, and retained the private-namespace cause and named-volume writability as unresolved. No resources or host configuration changed; runtime-test count remains 4/5 and no archive snapshot is triggered. |
| 3.13 | 2026-11-08 | Recorded the approved VOL-04 disposable runtime attempt. Final preflight passed on x86_64/rootless Podman with the exact cached image and names clear. Named-volume creation with `--uid 1000 --gid 1000` succeeded; `podman volume inspect` reported UID/GID 1000 and `podman unshare stat` reported 1000:1000, mode 755. Container creation failed because the explicit `--userns=private` invocation supplied no UID/GID mapping; no container was created and the write/readback probe did not run. Start attempt returned 125 because the container did not exist. Exact volume cleanup and independent container/volume absence checks passed. Overall VOL-04 is PARTIAL/INCONCLUSIVE, not a volume-write failure. Runtime-test count advances to 4/5 since v1.2; no five-test snapshot yet. Updated §18 handoff to a read-only user-namespace/mapping review; no installation or host configuration change. |
| 3.12 | 2026-11-08 | Recorded VOL-04-NAME-PREFLIGHT: exact proposed volume and container names both returned CLEAR in read-only Podman listings. Added the exact executed command/output, scope and evidence limits; advanced VOL-04 to exact sequence review pending explicit approval. Corrected the continuation handoff version to 3.12. No resources created or changed; this is not a runtime test, so count remains 3/5 since v1.2 and no five-test archive snapshot is triggered. |
| 3.11 | 2026-11-08 | Recorded VOL-04-PREFLIGHT-2: exact cached Python image exists and reports linux/amd64, empty configured user, no entrypoint, default command python3, and two repository digests. Image was inspected but not run. Prepared next gate as a proposed disposable named-volume experiment requiring exact command review and separate explicit approval. No runtime test, container, volume, image execution, pull or host change. Runtime-test count remains 3/5; no archive snapshot triggered. |
| 3.10 | 2026-11-08 | Recorded VOL-04-PREFLIGHT cached-image inventory. Python 3 Alpine and Debian 12 slim are already cached and unreferenced by containers according to the image listing; Python Alpine is the provisional probe candidate by exact local image ID and digest, pending read-only image-config inspection. Recorded a volume-accounting discrepancy between six named volumes and higher per-container LOCAL VOLUMES counts; all existing resources remain protected. No image/container/volume/network operation or host change. Runtime-test count remains 3/5; no archive snapshot triggered. |
| 3.9 | 2026-11-08 | Recorded VOL-03 and corrected VOL-03-R local documentation review. SteamOS man rejected the unsupported -P option; corrected man -c requests found no entries for the three Podman manuals, and the local manual-file search found no matching pages. Marked the documentation route inconclusive without inferring a Podman feature failure or UID/GID namespace semantics. Defined VOL-04 as a disposable named-volume experiment proposal only, requiring separate explicit approval and a cached suitable probe image. Updated the continuation handoff; no volume/container/runtime test or host/resource change. Completed runtime-test count remains 3/5 since v1.2; no archive snapshot triggered. |
| 3.8 | 2026-11-08 | Recorded VOL-02 read-only capability review: installed Podman 6.0.2 exposes named-volume `--uid`/`--gid`, volume inspection, rootless `podman unshare`, and container user-namespace/ID-map controls. Confirmed the unshare UID/GID maps match VOL-01. Marked native volume ownership as a promising but unproven mechanism because help output does not resolve numeric-ID namespace semantics or prove non-root write access. Advanced to VOL-03 local documentation review; no volume/container was created or changed. Runtime-test count remains 3/5; no archive snapshot triggered. |
| 3.7 | 2026-11-08 | Recorded VOL-01 read-only rootless Podman storage preflight: Podman 6.0.2, subordinate UID/GID map (container 0 → host 1000; container 1–65536 → host 100000–165535), graph/run/volume paths, six existing volumes and storage inventory. Clarified that container UID/GID 1000 maps to host 100999 and that named-volume ownership remains unproven. Defined VOL-02 as a read-only Podman volume/user-namespace capability review; no volume/container was created or changed. Runtime-test count remains 3/5; no archive snapshot triggered. |
| 3.6 | 2026-11-08 | Targeted read-only closure review found that `AuthManager.setup()` can be called without importing the database module, but auth/session JSON writes do not explicitly enforce 0600, corrupt existing auth state can be treated as unconfigured, and setup locking is process-local. Also recorded the separate `.app_key` and `.key` secrets, post-write chmod behavior, import-time database initialization/migrations (including a potentially destructive legacy table drop), and warning-only DB chmod failure. Strengthened bootstrap, key backup, migration and fail-closed permission requirements. No code or runtime action; completed-test count remains 3/5; no archive snapshot triggered. |
| 3.5 | 2026-11-08 | Consolidated DR-02 into a traceable implementation checklist covering fixed non-root identity and volume ownership, one-root storage/database consistency, fail-closed startup and offline bootstrap, Agent/API execution-surface removal, network/service policy, immutable build inputs, release acceptance and rollback. Retained UID-04's scoped FAIL and six unresolved design blockers. Corrected the next gate to targeted read-only closure review. Documentation-only change; no code, build, image pull, dependency download, runtime test, container, volume, package or host/resource change; completed-test count remains 3/5; no archive snapshot triggered. |
| 3.4 | 2026-11-08 | Targeted source follow-up confirmed SQLAlchemy's relative SQLite URL normalization against the app root and identified `AuthManager.setup()` as a candidate for a one-shot offline first-admin bootstrap; its lock is process-local, so the HTTP route remains unsuitable as the sole race boundary. Replaced the vague next step with a DR-02 implementation-checklist gate. No code was written or executed; no build, image pull, dependency download, runtime test or host/resource change; completed-test count remains 3/5; no archive snapshot triggered. |
| 3.3 | 2026-11-08 | Continued DR-02 read-only review at the exact pinned source: recorded the fixed non-root identity/volume-mapping dependency after UID-04, a single consistent DATA_DIR/database URL contract, the local-process race in HTTP first-admin bootstrap, and the need to remove shell/Python/Cookbook/custom-MCP/background execution from both route registration and Agent tool dispatch. Refined read-only-root and build-provenance requirements. No build, image pull, dependency download, runtime test or host/resource change; completed-test count remains 3/5; no archive snapshot triggered. |
| 3.2 | 2026-11-08 | Revalidated SRC-02–SRC-10 against the user-confirmed exact upstream pin. Confirmed the cache-path mismatch, default built-in MCP/npx behavior, setup failure suppression, incomplete MCP-disable scope, root-dependent entrypoint, custom-font image-tree path, DATA_DIR/DATABASE_URL divergence and first-admin bootstrap boundary. Corrected SRC-10: current Compose pins ChromaDB, SearXNG and ntfy by digest, but the base image lacks a digest, app image defaults to mutable `:latest`, and main Python dependencies are not hash-locked. Updated the gate and README. No build, image pull, dependency download, runtime test or host/resource change; completed-test count remains 3/5. |
| 3.1 | 2026-11-08 | User confirmed `odysseus-dev/odysseus` as the authoritative Phase 1.4 source. Read-only GitHub API verification pinned the observed `dev` head to `1c1509094963f9eb9445928d57f2856296057cf4` (2026-11-08T02:44:56Z; GitHub signature verification valid) and recorded tree/file blob identities plus updated startup/build observations. SRC-01 is resolved for Phase 1.4; historical Phase 1.3 pin remains unchanged. Created unchanged v3.0 archive snapshot before editing. SRC-02–SRC-10 and DR-02 require revalidation against the chosen pin. No build, image pull, dependency download, runtime test or host/resource change; completed-test count remains 3/5; no five-test checkpoint triggered. |
| 3.0 | 2026-11-08 | Strengthened the SRC-01 lineage record with the latest visible commit returned for `odysseus`: `1c1509094963f9eb9445928d57f2856296057cf4`, dated 2026-11-08, a calendar fix with associated tests. This confirms active development on the audit date and further supports (without proving ancestry or user intent) the interpretation that `odysseus-current` is an earlier snapshot/export and `odysseus` is the maintained upstream candidate. SRC-01 remains open and build-blocking pending user confirmation. No build, runtime test, repository change or host/resource change; completed-test count remains 3/5 since v1.2; no archive snapshot triggered. |
| 2.9 | 2026-11-08 | Added the read-only SRC-01 repository-lineage investigation: confirmed distinct public repository IDs under the same organization, the `odysseus-current` “Initial public snapshot” dated 2026-07-23, the later `odysseus` candidate commit dated 2026-10-30, README cross-link to the `odysseus` repository, branch/commit activity observations, and differing pinned blobs for README, Dockerfile, app.py, requirements.txt and entrypoint. Recorded the evidence-based interpretation that `odysseus-current` appears to be an earlier snapshot/export and that `odysseus` is the better-supported maintained-upstream candidate, while explicitly leaving Git ancestry and user intent unproven. SRC-01 remains open and build-blocking pending user confirmation. No build, runtime test, repository change or host/resource change; completed-test count remains 3/5 since v1.2; no archive snapshot triggered. |
| 2.8 | 2026-11-08 | Reconciled the current-verdict summary with NET-04 by removing the stale statement that peer-to-peer behavior remained untested; NET-04 had already confirmed bidirectional peer DNS/TCP communication. Reordered the 2.6/2.7 changelog entries chronologically and repaired the malformed line break between entries 1.4 and 1.5. Updated the canonical version to 2.8. Documentation-only change: no tests, runtime resources or host state changed; completed-test count remains 3/5 since the v1.2 checkpoint; no archive snapshot triggered. |
| 2.7 | 2026-11-08 | Expanded DR-02 into a source-integrity/deployment-contract discrepancy review. Reconciled the wording of the Phase 1.3 historical repository candidate versus its final Authority Matrix and Phase 1.4 source pin; recorded SRC-01 as unresolved and build-blocking, including distinct Dockerfile blob SHAs. Added SRC-02–SRC-10 for the unused Dockerfile cache path, stale MCP docs/default npx behavior, setup.py failure masked by entrypoint, incomplete MCP disable scope, root-dependent ownership-repair entrypoint, custom-font image-tree writes, DATA_DIR/DATABASE_URL divergence, first-admin local race, and mutable build inputs. Corrected next gate to source-authority resolution; no runtime test or host/resource change; test count remains 3/5 since v1.2 checkpoint; no archive snapshot triggered. |
| 2.6 | 2026-11-08 | Extended DR-02 startup/write-path tracing: inspected config and app initializers, readiness probe, search analytics, built-in MCP and custom-font route. Confirmed data-dir writes for directory creation, readiness probes and search logs; found built-in MCP is enabled by default and browser MCP can run npx install on first start, so initial profile must set `ODYSSEUS_DISABLE_MCP=1`; custom-font additions write to `static/fonts/custom` outside `DATA_DIR` and must be disabled or redesigned for read-only root. Updated source table and disabled-feature gate. No runtime test/resource/host change; test count remains 3/5 since v1.2 checkpoint; no archive snapshot triggered. |
| 2.5 | 2026-11-08 | Extended DR-02 startup review: inspected `routes/auth_routes.py` and `core/auth.py`. Confirmed a first-run `/api/auth/setup` route creates the initial admin only when no account exists and is rate-limited; a missing auth file loads as empty config. `core/database.py` initializes schema on import. Recorded a possible non-root bootstrap path that omits upstream `setup.py` and uses loopback-only first-admin setup, with LAN/peer exposure prohibited until authentication is verified. This is source evidence only; no runtime confirmation. No resources changed; test count remains 3/5 since v1.2 checkpoint; no archive snapshot triggered. |
| 2.4 | 2026-11-08 | Extended DR-02 source review for ChromaDB. Inspected the HTTP client, memory vector store and RAG vector initialization. Confirmed ChromaDB is a separate optional service for vector memory/RAG; vector subsystem initialization catches failures and marks itself unhealthy, so a minimal profile may omit ChromaDB only by explicitly accepting degraded/unavailable vector features. If retained, ChromaDB requires its own service, volume and backup policy. Updated open review question and handoff. No runtime test or resource/host change; test count remains 3/5 since v1.2 checkpoint; no archive snapshot triggered. |
| 2.3 | 2026-11-08 | Extended DR-02 source tracing: inspected the active search-cache implementation and pinned threat model. Confirmed search/content caches are under `DATA_DIR/cache/`, while Dockerfile's `services/cache/search` pre-created path appears unused by the reviewed implementation; confirmed the threat model explicitly acknowledges no shell/filesystem sandbox for admin Agent tools. Refined remaining source-trace questions and handoff. No runtime test or resource/host change; test count remains 3/5 since v1.2 checkpoint; no archive snapshot triggered. |
| 2.2 | 2026-11-08 | Added DR-02 read-only source review at the exact Phase 1.4 pinned commit. Recorded storage paths, sensitive contents and `.app_key` co-location, Agent access to `DATA_DIR`, active log destination, optional Cookbook SSH/Hugging Face/`.local` requirements, ChromaDB separation, Compose DB-path interaction, and root-dependent entrypoint / non-root setup `.env` failure risk. Defined a one-volume `/app/data` contract as a candidate only, with deployment-specific build-time identity/entrypoint/setup adaptations and further source tracing still open. Updated handoff. No runtime test or host/resource change; test count remains 3/5 since v1.2 checkpoint; no archive snapshot triggered. |
| 2.1 | 2026-11-08 | Reconciled the canonical header/handoff version with the prior 2.0 UID-04 record. Added DR-01: user-approved design direction to investigate Podman-managed named volumes with a fixed non-root application identity first, explicitly PROPOSED pending read-only source validation. Recorded minimum storage-path review, omission candidates (`/app/.ssh`, optional cache/local state), stdout/stderr logging consideration, fallback strategies, rejected shortcuts and the no-runtime-change boundary. Updated the continuation handoff to read-only pinned-source review. No test, container, volume, directory, image, package, service or host change; completed-test count remains 3/5 since the v1.2 checkpoint. No five-test snapshot triggered. |
| 2.0 | 2026-11-08 | Recorded UID-04 runtime results: cached-image rootless `nomap` probe created the exact disposable container and scratch directory; container-root ownership repair failed with EPERM and application UID/GID 1000:1000 write failed with EACCES. Recorded namespace-relative maps, observed 65534:65534 mount ownership, exact executed-operation/capability differences from the broader proposal, evidence limits, SIGTERM timeout/SIGKILL escalation, and independently verified cleanup. Marked Gate 5 runtime probe complete with a scoped FAIL and changed the next action to a design-only ownership/mount strategy review. Test count advances from 2/5 to 3/5 since the v1.2 checkpoint; no five-test archive snapshot triggered. |
| 1.9 | 2026-11-08 | Added read-only Gate 5 source review at the Phase 1.4 pinned commit: candidate defaults to PUID/PGID 1000:1000; root-started entrypoint performs ownership repair on five writable mounts and drops to the app user with gosu. Recorded source blob SHAs, the unresolved Phase 1.3 repository discrepancy, and the gap between UID-03/MOUNT-01 and application-identity compatibility. Defined UID-04 as a proposed disposable numeric ownership/write probe; approval remains pending. No runtime test, container, scratch directory, image build or host change. Test count remains 2/5 since the v1.2 checkpoint; no archive snapshot triggered. |
| 1.8 | 2026-11-07 | Recorded NET-06 Stage D exact cleanup command and output: Podman escalated from SIGTERM to SIGKILL after 10 seconds, then removed the exact probe container and temporary network; independent absence checks passed. Marked NET-06 complete, updated Gate 4 and the handoff to Gate 5 (candidate UID/application identity). Two completed tests since the v1.2 checkpoint (NET-05 and NET-06); no five-test snapshot triggered. |
| 1.7 | 2026-11-07 | Recorded NET-06 Stage C2 route tables and numeric TCP probes: no default route in either address family; public numeric IPv4/IPv6 TCP probes returned `connect_ex=101`; both internal DNS gateway TCP port-53 probes returned `connect_ex=0`. Updated gate and handoff; temporary resources retained pending cleanup. No five-test checkpoint triggered. |
| 1.6 | 2026-11-07 | Recorded NET-06 Stage C1 DNS results: container resolver points to both internal gateways; both gateways returned NXDOMAIN for the tested external A/AAAA queries over UDP/TCP; direct public DNS endpoints were network-unreachable. Updated remaining gate and handoff to Stage C2 numeric connectivity. No five-test checkpoint triggered. |
| 1.5 | 2026-11-07 | Recorded approved NET-06 Stage B setup: cached-image guard, dedicated `--internal --ipv6` Netavark bridge, assigned IPv4 and ULA IPv6 addresses, DNS plugin enabled, restricted disposable container configuration, and inspection limitations. Temporary network/container remain in place for Stage C; DNS and IPv6 packet behavior are not yet tested. No five-test checkpoint triggered. |
| 1.4 | 2026-11-07 | Added NET-06 Stage A read-only host preflight evidence: global IPv6 addressing/default route and kernel support, Netavark IPv6 option availability, existing IPv4-only default Podman network, resolver configuration and host DNS listeners. Recorded the missing `hostname` utility and explicit DNS-service protection boundary. No resource or host state changed; no completed-test count increment and no archive snapshot triggered. |
| 1.3 | 2026-11-07 | Recorded NET-05: loopback-only published listener returned HTTP 200 from the host while the same published port was refused through the host LAN address; recorded distinct internal-IP timeout and container gateway/host probe results; preserved final configuration inspection limitations; recorded exact Stage D cleanup command/output, SIGTERM timeout/SIGKILL escalation, successful resource removal and independent port-release verification. Advanced the next dependency to IPv6/DNS behavior. One completed test since the v1.2 checkpoint; no five-test snapshot triggered. |
| 1.2 | 2026-11-07 | Recorded NET-04 immediately after execution: two disposable peers resolved and reached each other bidirectionally; both peers were blocked from the named host/router/public/DNS probes; inspection confirmed internal bridge membership and restricted container settings; cleanup independently verified. Recorded SIGTERM timeout/SIGKILL escalation as a lifecycle caveat. Advanced the next gate to NET-05. No five-test snapshot triggered. |
| 1.1 | 2026-11-07 | Recorded NET-03 immediately after execution: dedicated internal bridge confirmed; host SSH, router DNS, public HTTPS and DNS-name-resolution probes blocked; temporary network removal recorded; peer-to-peer communication explicitly left untested. Updated the dependency gate and continuation handoff. No five-test snapshot triggered. |
| 1.0 | 2026-11-06 | Created the canonical Phase 1.4 deployment-feasibility audit. Consolidated the 1.4.0–1.4.14 journey, recorded confirmed UID/mount/network/cgroup/runtime evidence, distinguished Podman/Distrobox/LXC/LXD/Incus/VM architectures, established test and decision schemas, five-test review/archive cadence, anti-repetition protocol and new-chat handoff. Original source exports preserved unchanged under the dated archive. |