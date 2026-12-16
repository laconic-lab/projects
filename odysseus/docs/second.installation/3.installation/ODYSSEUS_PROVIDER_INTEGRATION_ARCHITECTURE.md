# ODYSSEUS — Provider Integration Architecture

**Document:** ODYSSEUS_PROVIDER_INTEGRATION_ARCHITECTURE.md  
**Project:** Odysseus  
**Purpose:** Permanent architectural reference for secure multi-provider integration  
**Initial implementation target:** Groq  
**Architecture target:** Seven cloud providers  
**Discovery status:** 56-step investigation completed  
**Implementation status:** Not started  
**Canonical repository path:** `odysseus/docs/second.installation/3.installation/ODYSSEUS_PROVIDER_INTEGRATION_ARCHITECTURE.md`  
**Deployment relationship:** Future capability; excluded from the restricted Stage 1 deployment  
**Credential boundary:** Provider Broker proposed; Phase 1.4 Gate 10 remains NOT TESTED  
**Current host project root:** `/home/deck/odysseus-box/` (host directory)  
**Current Podman container:** `odysseus-box` (container object; same name, separate object)  
**Container application root:** `/app/`

---

## 1. Mission and architectural objective

This document records the findings, constraints, security decisions, and proposed architecture resulting from the 56-step investigation of the existing Odysseus codebase.

The objective is to integrate multiple cloud AI providers into Odysseus without compromising its existing architecture, credential security, session handling, or local functionality.

Groq is the first implementation target.

However, the architecture must be designed once and support seven providers:

1. Groq
2. Cloudflare
3. OpenAI
4. Gemini
5. Mistral
6. Cerebras
7. OpenRouter

The intention is not to build seven independent integrations.

The intention is to build one shared provider architecture, then onboard each provider through its configuration and provider-specific transport requirements.

### Core principles

- Diagnose before modifying.
- Reuse existing architecture wherever possible.
- Centralize credential resolution.
- Keep provider secrets outside the project repository.
- Never persist host-file credentials in unencrypted session data.
- Preserve existing custom endpoint and OAuth functionality.
- Keep provider selection manual.
- Never automatically switch providers.
- Never automatically consume paid API allowance.
- Keep model discovery separate from connection authentication.
- Keep API availability separate from web-search or grounding availability.
- Preserve existing local providers and functionality.
- Make changes incrementally and test each step.

### 1.1 Current deployment boundary and document authority

This document describes a **future provider-integration capability**. It does not describe the restricted Stage 1 runtime and does not authorize provider access, code changes, credential access, new mounts, network changes or background services.

The current installation design is direct rootless Podman, not Distrobox. Stage 1 exposes the application only through its approved loopback endpoint, uses the dedicated internal no-egress network, has no host bind mounts or host-home mount, and does not expose provider credentials to the application container or allow external provider connectivity. Provider integration is therefore deferred until its own security and acceptance gates are satisfied.

The governing documents are the [Installation & Deployment Guide](ODYSSEUS-INSTALLATION-GUIDE.md) and the [Phase 1.4 Deployment Feasibility & Security Audit](../2.audit/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT.md). The audit remains authoritative for evidence, blockers and gate status. Its target architecture has a Policy Gateway and Provider Broker; the Broker is the sole reader of host-side provider credentials and performs approved provider requests without returning raw keys to the Agent. Gate 10 (broker/credential isolation) remains **NOT TESTED**. This document must not present that target as implemented or accepted.

---

## 2. Discovery history — 56-step investigation

The investigation was deliberately performed before implementation.

Its purpose was to understand the existing application rather than introduce a second, competing provider system.

The following discovery milestones record the verified architectural findings. They are grouped by subject rather than reconstructing unverified command-by-command chronology.

### 2.1 Project and runtime discovery

**Historical discovery snapshot — not the current Stage 1 deployment.** The following values describe the earlier project/runtime inspected during the 56-step investigation. In that older environment, `/home/deck/OdysseusProject` was the project root and `odysseus-box` was the container name. Stage 1 replaced that host project-root layout with `/home/deck/odysseus-box/` while retaining `odysseus-box` as the Podman container name. Do not treat the two host paths as interchangeable or use the older path as a current instruction.

Verified at that discovery snapshot:

- Project root: `/home/deck/OdysseusProject`
- Container: `odysseus-box`
- Container operating system: Ubuntu 24.04
- Project Python environment: `.venv`
- Project interpreter: `/home/deck/OdysseusProject/.venv/bin/python`
- Python version: 3.12.3
- Web interface: `http://192.168.1.161:7011/`
- ChromaDB container: `odysseus-chromadb`
- ChromaDB host binding: `127.0.0.1:8100`

Important runtime rule:

The project must be entered before running Python imports that depend on the `src` package.

Correct pattern:

```bash
cd /home/deck/OdysseusProject || exit 1
./.venv/bin/python -c "..."
```

The Steam Deck host Python is not the Odysseus project interpreter.

**Current Stage 1 installation identity — authoritative for the present deployment**

The old project root listed above is historical. Stage 1 now uses the same name, `odysseus-box`, for two separate objects:

| Object | Current identity | Meaning |
|---|---|---|
| Host project root | `/home/deck/odysseus-box/` | Durable host directory created by the Stage 1 installer. It contains host-side deployment configuration, reports and backup locations. |
| Podman container | `odysseus-box` | Running application container created from the pinned image. This is a container name, not a host directory. |
| Container application root | `/app/` | Application filesystem root visible inside the container. |
| Persistent application data | `odysseus-data` mounted at `/app/data/` | Podman-managed named volume for persistent application state. |
| Internal network | `odysseus-internal` | Dedicated Podman internal network used by Stage 1. |
| Host UI endpoint | `127.0.0.1:7011` | Loopback-only published application endpoint. |

The host project root and the Podman container share a label but are **not the same object**. The project root is not mounted wholesale into the container. Host-side provider configuration/log directories proposed below remain host-side unless a separately reviewed architecture explicitly approves otherwise.

### 2.2 Existing project state

The project already contains a substantial provider architecture.

Relevant areas include:

- `src/llm_core.py`
- `src/endpoint_resolver.py`
- `src/api_key_manager.py`
- `src/secret_storage.py`
- `src/foreground_model_routing.py`
- `src/service_health.py`
- `core/database.py`
- `core/session_manager.py`
- `routes/model_routes.py`
- `routes/session_routes.py`
- `routes/chat_routes.py`
- `routes/chat_helpers.py`
- `routes/research/research_routes.py`
- `routes/memory/memory_routes.py`
- `routes/history/history_routes.py`
- `routes/compare/compare_routes.py`
- `routes/webhook/webhook_routes.py`

The existing provider architecture was extensive in the inspected discovery snapshot.

The integration must extend it, not replace it. However, the listed code paths and behaviors are not a substitute for revalidation against the exact upstream source/image revision selected by the current installation guide. Before implementation, re-check each relevant symbol and call path against the approved source commit; do not assume every discovery observation still matches the current image.

### 2.3 Existing Groq support

Verified existing Groq-related behavior:

- Provider detection already recognizes `groq.com`.
- Provider labeling already recognizes Groq.
- The application already uses OpenAI-compatible request handling.
- Groq has a curated model list.
- The webhook provider registry already contains Groq.
- The provider specification already describes its OpenAI-compatible transport.

Existing Groq base URL:

```text
https://api.groq.com/openai/v1
```

Existing curated models include:

- `openai/gpt-oss-120b`
- `openai/gpt-oss-20b`
- `groq/compound`
- `groq/compound-mini`
- `llama-3.1-8b-instant`
- `llama-3.3-70b-versatile`
- `llama-4-scout-17b-16e-instruct`
- `llama-4-maverick-17b-128e-instruct`

Important distinction:

A curated model list is not proof that a provider is reachable or that its API key is valid.

Model availability and provider authentication must be treated as separate concerns.

### 2.4 Existing credential storage

Two existing credential systems were discovered.

**A. ModelEndpoint credentials**

The `ModelEndpoint` database model contains:

```python
api_key = Column(EncryptedText, nullable=True)
```

The `EncryptedText` type uses `src.secret_storage`.

Its encryption key is:

```text
/home/deck/OdysseusProject/data/.app_key
```

This protects database credentials at rest.

**B. API key manager**

`src/api_key_manager.py` uses a separate encrypted file:

```text
data/api_keys.json
```

Its encryption key is:

```text
data/.key
```

These are two existing storage systems with different purposes in the original discovery snapshot. The absolute project-data path above belongs to that historical project layout; the current deployment's application state is inside the container at `/app/data`, backed by the Podman-managed named volume documented in the installation guide.

The provider integration must not introduce an unnecessary third general-purpose secret store.

The new host-file provider credentials are a deliberately defined, separate mechanism for managed provider keys.

### 2.5 Important encryption finding

The `DbSession.headers` database column is:

```python
headers = Column(JSON, default=dict)
```

It is ordinary JSON, not encrypted.

This is a critical security discovery.

Authentication headers containing bearer tokens or API keys must not be written into this column.

The future architecture must resolve credentials at request time and keep host-file secrets out of persisted session metadata.

### 2.6 Existing endpoint resolution

The existing shared resolver is:

```python
resolve_endpoint_runtime(ep, owner)
```

It currently:

- Normalizes endpoint URLs.
- Reads the endpoint's database API key.
- Resolves OAuth/session-backed credentials when `provider_auth_id` is present.
- Returns the resolved base URL and API key.

This is the existing application-side foundation for endpoint credential resolution. It is not the host-provider-key reader; that responsibility belongs only to the separately gated Provider Broker.

The existing resolver remains the application-side boundary for the credential mechanisms it already owns: encrypted endpoint credentials and OAuth/session-backed credentials. It must **not** be extended to open the host-side managed provider key files. Under the Phase 1.4 target architecture, only the Provider Broker reads those files and performs the approved provider request. The application/Agent communicates through the Policy Gateway and Broker contract; it never receives the raw key.

### 2.7 Existing application call paths

The investigation identified multiple paths that use endpoint credentials.

Important examples:

- Model discovery and refresh
- Main chat requests
- Session creation
- Session switching
- Chat route reconciliation
- Research
- Memory operations
- History compaction
- Compare requests
- Background monitoring
- Agent session tools
- Webhooks

Some discovery and refresh paths already use the shared endpoint resolver.

Other paths directly access `ep.api_key` or use session headers.

These differences must be addressed carefully and revalidated against the exact approved source revision before implementation.

A provider integration that only supports model discovery would be incomplete. Any future provider-backed operation must be admitted through the reviewed Gateway/Broker boundary; no call path may bypass it by directly opening host credential files or inheriting a secret.

### 2.8 Existing model discovery and health behavior

The existing `_probe_endpoint()` function:

- Calls provider model discovery.
- Uses provider-specific handling where necessary.
- May fall back to curated model lists.
- Does not independently provide a reliable authentication result.

The existing `_ping_endpoint()` function:

- Checks endpoint reachability.
- Exposes HTTP status information.
- Treats certain unsuccessful HTTP responses as unreachable.
- Does not currently provide the complete provider-specific status classification required by this architecture.

The existing `providers_health()` function:

- Uses model discovery.
- Treats nonempty model results as success.
- Is part of the general service-health system.

The general service-health system must retain its existing semantics. Provider-specific status is reported from the Broker's approved test result; an application-local model-list or curated fallback cannot substitute for a Broker-authenticated provider test.

A separate provider connection-test mechanism is required.

### 2.9 Existing endpoint listing behavior

The `/model-endpoints` listing route is intentionally cache-only.

It derives its status from cached model inventory and endpoint state.

It does not perform a live provider connection test.

This behavior should remain unchanged.

The user interface must distinguish:

- Model inventory information
- Live provider connection health
- Credential availability

An endpoint with cached models is not necessarily online.

An endpoint with no cached models is not necessarily offline.

### 2.10 Existing frontend behavior

Relevant frontend file:

```text
static/js/admin.js
```

Existing endpoint rendering uses fields such as:

- `online`
- `status`
- `has_key`
- `api_key_fingerprint`
- model count

Some existing UI logic assumes that `online` describes model inventory.

The integration must preserve backward compatibility for existing endpoints.

Host-file credentials will need their own non-secret metadata.

The UI must never receive the actual provider key.

The investigation also established that broad rewrites of:

```text
static/index.html
static/js/app.js
```

are not part of the preferred approach.

Any required provider interface changes should be isolated and reversible.

---

## 3. Security architecture

### 3.1 Host-side provider key storage

The agreed host-side directory structure is:

```text
/home/deck/.config/odysseus/
└── providers/
    ├── groq/
    │   └── odysseus-groq.key
    ├── cloudflare/
    │   └── odysseus-cloudflare.key
    ├── openai/
    │   └── odysseus-openai.key
    ├── gemini/
    │   └── odysseus-gemini.key
    ├── mistral/
    │   └── odysseus-mistral.key
    ├── cerebras/
    │   └── odysseus-cerebras.key
    └── openrouter/
        └── odysseus-openrouter.key
```

The files are stored outside the Odysseus Git repository.

Expected permissions:

- Files owned by `deck`.
- Key files mode `600`.
- Provider directories restricted appropriately.
- No API keys in source files.
- No API keys in YAML configuration.
- No API keys in logs.
- No API keys in prompts.
- No API keys exposed to browser JavaScript.

| Area | Location / identity | Role | Stage 1 status |
|---|---|---|---|
| Host deployment project root | `/home/deck/odysseus-box/` | Durable host directory; current Stage 1 deployment root | Created by installer; not mounted wholesale into the container |
| Podman application container | `odysseus-box` | Running Odysseus application container | Current Stage 1 container; separate from the host directory with the same name |
| Container application root | `/app/` | Application runtime and code | Inside the rootless Podman container |
| Persistent application state | `/app/data/` (`odysseus-data` named volume) | Application database, session/authentication state and user data | Mounted into Odysseus; not a host-provider-credential store |
| Host provider credentials | `/home/deck/.config/odysseus/providers/` | Existing managed provider key files, outside the repository | Host-side only; not mounted or exposed to the application container |
| Host provider configuration/log area | `/home/deck/odysseus-box/providers/` | Proposed non-secret provider configuration and sanitized Broker logs | Future directory; not created by Stage 1 and not mounted into the application container |
| Provider Broker | Placement not selected | Future sole reader of host provider keys; performs approved provider requests | Disabled; Gate 10 NOT TESTED |

The host credential store and the application's persistent data volume are separate storage domains. Do not copy provider keys into `/app/data` or expose the host credential directory through a container mount.

### 3.2 Container access and the credential boundary

The Distrobox/home-mount observations in the historical discovery are **not the current deployment architecture**.

Under the current installation design:

- Odysseus runs directly in rootless Podman; Distrobox is not in the application runtime path.
- The application container has no host-home mount, no host credential-directory mount, and no broad host bind mount.
- The application runs as the fixed non-root container identity under the explicit MAP-F user-namespace mapping. Container UID/GID `1000:1000` is not the SteamOS host account identity.
- The host-side provider key directory remains outside the application container. The application cannot directly read those files, and no permissions change or mount is approved to make it possible.
- The Stage 1 application container receives no provider credentials and has no external provider egress.

**Future access must be broker-mediated.** The Phase 1.4 target assigns the Provider Broker sole responsibility for reading host-side provider credentials. The Broker validates a fixed provider/operation request and performs the approved upstream request itself. It returns only the permitted, sanitized response—not the key, bearer token or authorization headers—to the Gateway/application/Agent.

The Broker is currently disabled and its isolation is not yet accepted. Its placement, runtime identity, host-file access mechanism, IPC/API boundary, egress allowlist, lifecycle, logging and failure behavior remain design and verification items under Phase 1.4 Gate 10 and the subsequent network/security gates. Do not assume that the Broker runs inside the Odysseus container, that it can mount the host key directory, or that a local service/socket is already approved.

Do not reintroduce Distrobox, mount the host home/provider directory, map the application to host UID 1000, copy provider keys into `/app/data`, or weaken permissions as a shortcut. Any proposed credential-access mechanism must return to the audit/design process before implementation.

### 3.3 Credential resolution principle

The intended future flow follows the Phase 1.4 Gateway/Broker boundary:

```text
ODYSSEUS UI / AGENT REQUEST
          |
          v
POLICY GATEWAY
  validates user approval, provider and operation
          |
          v
PROVIDER BROKER
  accepts fixed provider/operation identifiers
          |
          v
HOST-SIDE PROVIDER CREDENTIALS
  Broker is the sole reader
          |
          v
BROKER PERFORMS AUTHENTICATED PROVIDER REQUEST
  raw key remains inside the Broker boundary
          |
          v
SANITIZED RESPONSE TO GATEWAY / APPLICATION
          |
          v
ODYSSEUS UI / AGENT
```

The application and Agent must never receive the raw host-file key or bearer token. The Broker—not the application resolver—retrieves the secret and performs the provider request. The Agent must not choose arbitrary URLs or gain a general-purpose authenticated HTTP proxy.

This flow is a **proposed target**, not an implemented service. The Broker remains disabled; Gate 10 and the required network/egress acceptance are open.

### 3.4 Session protection

Session metadata should retain:

- Endpoint ID
- Endpoint URL
- Model
- Route identity
- Non-secret configuration

It should not contain host-file provider authentication headers.

Target:

```text
SESSION DATABASE
  |
  +-- endpoint_id
  +-- endpoint_url
  +-- model
  +-- route metadata
  |
  +-- NO host-file API key
  +-- NO persisted host-file bearer token
```

Existing custom endpoint credentials and OAuth behavior must continue to work.

Legacy session headers require a controlled compatibility and migration strategy.

Do not silently delete existing session credentials.

Do not blindly clear every session header: some existing functionality may depend on explicitly supplied custom headers.

### 3.5 Existing modifications that must be preserved

The original discovery recorded these local working-tree changes:

```text
M  src/builtin_mcp.py
?? decktools/
?? requirements-odysseus.txt
```

This is a **historical inventory**, not confirmation that the same working tree or files are present in the current Stage 1 image. Before any future source-tree operation, inspect the actual target checkout and preserve any still-present user changes. The running Stage 1 container is not a bind-mounted view of that old project directory.

Never use destructive Git cleanup or reset operations as part of this work.

---

## 4. Seven-provider architecture

### 4.1 Provider registry

The architecture must support:

| Provider | Provider ID |
|---|---|
| Groq | `groq` |
| Cloudflare | `cloudflare` |
| OpenAI | `openai` |
| Gemini | `gemini` |
| Mistral | `mistral` |
| Cerebras | `cerebras` |
| OpenRouter | `openrouter` |

Each provider should have a consistent configuration and logging location.

### 4.2 Host project-root provider directories

The Stage 1 host project root is `/home/deck/odysseus-box/`; the Podman container is separately named `odysseus-box`. This subsection describes a **future host directory beneath the project root**, not a directory inside the container.

Proposed host-side organization for non-secret provider configuration and sanitized Broker logs. Stage 1 created the project root and its `config/`, `reports/` and `backups/` locations; it did **not** create this future `providers/` tree:

```text
/home/deck/odysseus-box/providers/
├── groq/
│   ├── config.yaml
│   └── logs/
│       ├── api.log
│       └── errors.log
├── cloudflare/
│   ├── config.yaml
│   └── logs/
│       ├── api.log
│       └── errors.log
├── openai/
│   ├── config.yaml
│   └── logs/
│       ├── api.log
│       └── errors.log
├── gemini/
│   ├── config.yaml
│   └── logs/
│       ├── api.log
│       └── errors.log
├── mistral/
│   ├── config.yaml
│   └── logs/
│       ├── api.log
│       └── errors.log
├── cerebras/
│   ├── config.yaml
│   └── logs/
│       ├── api.log
│       └── errors.log
└── openrouter/
    ├── config.yaml
    └── logs/
        ├── api.log
        └── errors.log
```

This is a proposed organization beneath the current durable host project root, not an instruction to create these directories now. It does not belong inside the application container and must not be made accessible through a broad host bind mount.

The separate host credential directory remains `/home/deck/.config/odysseus/providers/`, outside the repository and project tree. The Provider Broker is the only proposed reader of those key files. Non-secret configuration may identify provider metadata and fixed allowed operations; it must not contain secret values, arbitrary Agent-selected destinations or unrestricted proxy settings.

These directories are organizational. They do not imply seven separate binaries, runtimes, application instances or enabled provider connections. Actual Broker configuration/log destinations and access permissions remain subject to Gate 10 design and acceptance.



### 4.3 Shared provider services

The intended future shared architecture consists of:

1. Provider registry and non-secret provider metadata
2. Fixed provider/operation configuration and allowlists
3. Policy Gateway for operation authorization and user approval
4. Provider Broker as the sole host-credential reader
5. Broker-side credential resolution, request authentication and provider transport
6. Connection-test and model-discovery operations performed through the Broker
7. Provider status classification, separate from general service health
8. Sanitized Broker/Gateway logging
9. Frontend status interface that never receives credential material
10. Provider-specific tests and negative isolation tests

Provider-specific behavior should be isolated behind this common architecture. The application-side endpoint resolver remains responsible for existing application-owned credentials; it is not the reader for host-managed provider keys.

### 4.4 Manual provider selection

The provider selector must be manual.

Requirements:

- User explicitly selects the provider.
- User explicitly selects the model.
- No automatic provider switching.
- No automatic fallback to another cloud provider.
- No automatic paid API usage.
- A conversation should retain its selected provider unless the user changes it.
- Provider usage allowance and web-search allowance must be tracked separately.

---

## 5. Provider connection health

### 5.1 Required status values

The provider connection system must distinguish:

- `ONLINE`
- `DEGRADED`
- `OFFLINE`
- `AUTH ERROR`
- `NOT TESTED`

Rate limiting and server errors should also expose a useful reason within the degraded state.

### 5.2 HTTP and transport classification

| Result | Classification |
|---|---|
| Authenticated HTTP 2xx | ONLINE |
| HTTP 401 | AUTH ERROR |
| HTTP 403 | AUTH ERROR |
| HTTP 429 | DEGRADED — RATE LIMITED |
| HTTP 5xx | DEGRADED — SERVER ERROR |
| DNS failure | OFFLINE |
| TLS failure | OFFLINE |
| Connection refused | OFFLINE |
| Network timeout | OFFLINE |
| No connection test performed | NOT TESTED |

A provider returning HTTP 429 is reachable.

A provider returning HTTP 5xx is reachable but experiencing a server-side problem.

Neither should be incorrectly described as a network outage.

### 5.3 Authentication must be independently verified

A model list is not proof of authentication.

A curated model fallback must never produce an ONLINE result.

A successful future connection test must demonstrate that the Broker performed an authenticated request accepted by the selected provider. It must not require sending a raw key to the application or Agent.

Model discovery and authentication are related but separate operations.

### 5.4 Existing health system separation

Keep the existing general service-health vocabulary:

```text
ok
degraded
down
disabled
```

Do not silently change its meaning to the new provider-specific vocabulary.

The new provider test mechanism must be independent of the general service-health aggregate.

The existing cache-only endpoint listing must also remain cache-only.

### 5.5 Search and grounding availability

A successful API request performed by the Broker does not prove that web search or grounding is available.

These must be represented as separate capabilities.

Do not infer search availability from successful model authentication.

Do not infer model capabilities merely from a model ID.

---

## 6. Provider interface and logging requirements

### 6.1 Provider information displayed

The Command Center should eventually show:

- Provider name
- Connection status
- Credential availability
- Selected model
- Active provider
- Last connection test
- Test Connection action
- Provider-specific logs
- Useful error explanations

The interface must not display API keys.

### 6.2 Required log fields

Provider Broker logs should include, where available. Their eventual destination and retention are part of the Broker design; do not assume they are written into `/app/data` or any application-container path:

- Timestamp
- Provider
- Model
- Request ID
- HTTP status
- Latency
- Token usage
- Error category
- Sanitized error message

### 6.3 Logging security

Never log:

- API keys
- Authorization headers
- Bearer tokens
- Full secret-bearing request headers
- Secret-bearing configuration values

Technical errors should be sanitized before being shown to the user.

Authentication failures should be distinguishable from connectivity failures.

### 6.4 Frontend integration approach

Preferred order:

1. Inspect existing UI architecture.
2. Prefer existing settings and configuration mechanisms.
3. Add isolated provider dashboard components where appropriate.
4. Make isolated HTML/CSS/JavaScript changes only when required.
5. Preserve existing authentication and Content Security Policy.
6. Back up affected files before modifying them.
7. Verify reversibility and test behavior.

Avoid broad rewrites of existing application frontend files.

---

## 7. Proposed implementation sequence

Implementation is deliberately separate from discovery and documentation. The sequence below is a future plan only; it does not authorize code changes, credential access, runtime resources, mounts, services or network changes.

The Provider Broker boundary is a prerequisite, not an optional hardening step. The Phase 1.4 audit records Gate 10 (Broker/credential isolation) as **NOT TESTED**. Do not begin provider runtime integration or enable provider egress until the audit's broker, execution and network dependencies have been closed and the relevant scope separately approved.

### Step 1 — Host credential inventory and metadata

Confirm the approved host-side credential directory and provider file inventory without reading or printing secret contents.

Requirements:

- Keep provider keys outside the Git repository and outside the Odysseus application data volume.
- Preserve the existing host-side credential store; do not copy, rename, rotate, hash, print or mount key contents as part of this preparation step unless a separately approved credential-maintenance task requires it.
- Verify only approved metadata such as owner, mode and expected file presence.
- Keep key files mode `600` and parent directories appropriately restricted.
- No key values in source, YAML, logs, prompts, reports or browser responses.
- Do not expose this directory to the Stage 1 application container.

### Step 2 — Provider Broker and policy boundary

Complete the design and acceptance work required by Phase 1.4 Gate 10 before implementing provider calls.

Requirements:

- Provider Broker is the sole reader of host-side provider key files.
- Policy Gateway validates user approval and a fixed provider/operation identifier before Broker invocation.
- Broker performs the authenticated upstream request itself; it does not return keys or bearer tokens to Odysseus or the Agent.
- No arbitrary URL, general-purpose authenticated proxy, shell, or filesystem operation is exposed to the Agent.
- Define Broker placement, runtime identity, narrow host-file access, Gateway/Broker IPC, egress allowlist, lifecycle, timeout/cancellation, logging, secret redaction, resource limits and failure behavior.
- Prove negative cases: the application/Agent cannot read key files, inherit secrets, select arbitrary destinations or bypass the Gateway.
- Record evidence in the audit. A proposed diagram or code presence does not pass Gate 10.

### Step 3 — Preserve existing application credential mechanisms

Revalidate the existing application credential systems against the exact approved source revision.

Requirements:

- Preserve encrypted `ModelEndpoint.api_key` behavior.
- Preserve OAuth/session-backed credential behavior.
- Preserve explicitly supplied custom endpoint credentials and headers.
- Keep the existing endpoint resolver scoped to credentials owned by the application.
- Do not extend the application resolver to read host provider files.
- Do not introduce a third general-purpose secret store.
- Do not perform destructive migration or silently delete legacy session headers.

### Step 4 — Gateway/Broker runtime integration

Only after the Broker boundary is accepted, integrate approved provider operations.

Areas to classify and verify include:

- Main chat
- Session creation and switching
- Chat route reconciliation
- Research
- Memory
- History compaction
- Compare
- Background monitoring
- Agent session tools
- Webhooks
- Model discovery and refresh

Only paths explicitly admitted by the capability policy may invoke the Gateway/Broker. Disabled background, Agent, MCP and execution routes must remain disabled. Local providers and unrelated image-provider paths must remain unaffected.

### Step 5 — Groq connection testing through the Broker

Implement a dedicated fixed Groq connection-test operation only after the Broker and network boundaries are accepted.

Requirements:

- The Broker reads the host key and performs the authenticated request.
- Do not submit the actual key through an application form or pass it into the container.
- Do not persist the host key into `ModelEndpoint.api_key`.
- Do not automatically create or assign an endpoint.
- Distinguish authentication, rate limiting, server errors and transport failures.
- Never let curated model fallback prove authentication.
- Do not enable external provider egress in the current Stage 1 profile.

### Step 6 — Provider interface

Introduce the provider status and configuration interface only after an approved Gateway/Broker API exists.

Requirements:

- Manual provider selection.
- Manual model selection.
- Clear status information and test results.
- Sanitized logs and useful error explanations.
- No key or bearer-token exposure.
- No automatic fallback, switching or paid usage.
- No UI claim that a provider is online unless the Broker returned an authenticated result.

### Step 7 — Verification

Verify through tests and controlled runtime checks after separate scope approval.

Test categories:

- Host credential metadata and restrictive permissions without disclosing values.
- Broker-only credential-file access.
- Gateway authorization and fixed provider/operation allowlists.
- Rejection of arbitrary URLs and unapproved operations.
- Secret non-disclosure to application, Agent, environment, session data, logs and frontend.
- Existing database credential and OAuth compatibility.
- Request construction and provider-specific transport behavior inside the Broker.
- Chat/model discovery/connection status only through admitted routes.
- Cancellation, timeout, resource and lifecycle behavior.
- Local endpoint regression tests.
- Negative tests proving disabled Stage 1 capabilities remain unavailable.

The implementation must not be considered complete merely because a model appears in a model list or because a Broker process starts.

---

## 8. Testing and acceptance criteria

The provider integration is acceptable only when all relevant criteria are met **and** the applicable Phase 1.4 broker, execution, network and final security gates have been accepted. These criteria do not override the Stage 1 exclusions or authorize provider egress.

### Credential security

- [ ] Host keys remain outside the Git repository and outside the application data volume.
- [ ] Key files remain host-side with restrictive ownership and mode `600`; verification never prints or reads key values.
- [ ] The Stage 1 application container has no host-home or host-provider-credential mount.
- [ ] The Provider Broker is the only component permitted to read host provider key files.
- [ ] The Broker performs approved requests; raw keys and bearer tokens are never returned to the application or Agent.
- [ ] Gateway authorization, fixed provider/operation allowlists and arbitrary-URL denial are verified.
- [ ] Secrets do not appear in logs, reports, prompts, environment variables, session JSON or browser responses.
- [ ] Existing encrypted endpoint credentials still work.
- [ ] Existing OAuth/session credentials still work.

### Provider connection

- [ ] A valid authenticated request performed by the Broker produces ONLINE; the application and Agent never receive the credential.
- [ ] HTTP 401 produces AUTH ERROR.
- [ ] HTTP 403 produces AUTH ERROR.
- [ ] HTTP 429 produces DEGRADED — RATE LIMITED.
- [ ] HTTP 5xx produces DEGRADED — SERVER ERROR.
- [ ] DNS/TLS/refused connection produces OFFLINE.
- [ ] Untested provider produces NOT TESTED.
- [ ] Curated model fallback cannot produce ONLINE.

### Runtime integration

- [ ] Main chat uses the shared resolver.
- [ ] Session switching uses the shared resolver.
- [ ] Research and memory paths remain functional.
- [ ] Only separately admitted background/Agent paths are enabled after their own security gates; Stage 1 disabled paths remain unavailable.
- [ ] Existing local providers remain functional.
- [ ] Existing custom endpoint credentials remain functional.
- [ ] Existing endpoint inventory remains cache-only.

### User interface

- [ ] Provider status is understandable.
- [ ] Model selection is manual.
- [ ] Provider selection is manual.
- [ ] Test Connection works.
- [ ] Logs are sanitized.
- [ ] No automatic provider switching occurs.
- [ ] No automatic paid API usage occurs.

---

## 9. Future provider onboarding

Once the common architecture is proven with Groq, the remaining providers should be onboarded one at a time.

For every new provider:

1. Confirm its official API base URL.
2. Confirm authentication requirements.
3. Confirm model discovery behavior.
4. Confirm request and streaming compatibility.
5. Confirm provider-specific error behavior.
6. Add provider configuration.
7. Add provider-specific tests.
8. Verify the common connection-status classifier.
9. Verify secret handling.
10. Verify manual selection and model behavior.

Do not assume that every provider supports identical request parameters, streaming behavior, model discovery, tools, or search capabilities.

The common architecture should provide shared infrastructure without pretending provider capabilities are identical.

---

## 10. Protected project boundaries

The following rules apply throughout implementation.

- Do not delete or reset existing project changes.
- Preserve any still-present `src/builtin_mcp.py` modification, `decktools/` and `requirements-odysseus.txt` after inspecting the actual target checkout; these were recorded as historical discovery working-tree changes, not verified contents of the current Stage 1 container.
- Do not replace existing endpoint systems unnecessarily.
- Do not modify unrelated Pi-hole, SSH, Stable Diffusion, or Local AI projects.
- Do not enable automatic startup.
- Do not introduce automatic provider fallback.
- Do not expose API keys to the browser, application container or Agent.
- Do not mount the host home or provider credential directory into Odysseus.
- Do not bypass the Policy Gateway/Provider Broker or enable provider egress while Gate 10 and the required network gates remain open.
- Do not perform destructive database migrations without explicit review.
- Back up affected files before modifications.
- Verify each change before proceeding.

---

## 11. Current implementation status

| Area | Status |
|---|---|
| 56-step discovery | COMPLETE — HISTORICAL SNAPSHOT; source/runtime findings require revalidation against the current approved source revision |
| Existing provider architecture inspection | COMPLETE — historical discovery; exact current-source revalidation required before implementation |
| Existing credential storage inspection | COMPLETE — historical discovery; current host/container access boundary documented separately |
| Session header security finding | VERIFIED in the historical discovery; revalidate against the current approved source revision before implementation |
| Provider status requirements | DEFINED |
| Current Stage 1 identity | Host project root `/home/deck/odysseus-box/`; Podman container `odysseus-box`; application root `/app/` |
| Current Stage 1 relationship | PROVIDER INTEGRATION EXCLUDED — no provider credentials exposed to the container, no Broker, provider API calls or external provider egress |
| Seven-provider architecture | PROPOSED — FUTURE, subject to Gate 10 and separate approval |
| Architecture documentation | THIS DOCUMENT |
| Host-side provider credential store | Existing host-side location recorded in Phase 1.4; values are not to be read or disclosed |
| Provider Broker / credential isolation | PROPOSED — DISABLED; Phase 1.4 Gate 10 NOT TESTED |
| Session protection changes | NOT STARTED |
| Gateway/Broker runtime integration | NOT STARTED — provider calls and external egress excluded from Stage 1 |
| Groq connection test | NOT STARTED |
| Provider interface | NOT STARTED |
| Remaining provider onboarding | NOT STARTED |

No source-code implementation is authorized merely by the completion of this document.

Implementation requires explicit approval of the relevant step.

---

## 12. Architectural decision record

The following decisions record the current design direction. ADR-011 and ADR-012 describe audit-aligned target constraints, not an accepted Broker implementation; Gate 10 remains open.

**ADR-001 — One shared provider architecture**

Build common provider infrastructure once for seven providers. Groq is the first implementation.

**ADR-002 — Host-side managed credentials**

Managed provider keys live outside the project repository under:

```text
/home/deck/.config/odysseus/providers/
```

**ADR-003 — Request-time credential resolution**

Host-file credentials are retrieved only by the Provider Broker. The Broker performs the approved provider request; raw keys are never returned to the application or Agent and are never stored in unencrypted session headers. This target remains subject to Phase 1.4 Gate 10 acceptance.

**ADR-004 — Preserve existing credential mechanisms**

Existing encrypted database credentials and OAuth/session-backed credentials must continue working.

**ADR-005 — Separate inventory from health**

Cached model inventory is not live provider connection health.

**ADR-006 — Authentication must be proven**

Curated models and successful model-list fallback cannot prove API authentication.

**ADR-007 — Explicit provider health states**

Use ONLINE, DEGRADED, OFFLINE, AUTH ERROR, and NOT TESTED, with meaningful reason classifications.

**ADR-008 — Manual provider selection**

No automatic switching, fallback, or paid usage.

**ADR-009 — Search is a separate capability**

API connectivity does not establish web-search or grounding availability.

**ADR-010 — Incremental implementation**

One small, verified implementation step at a time.

**ADR-011 — Broker-mediated host credentials**

The Provider Broker is the sole reader of host-side provider credential files and performs approved provider requests. The Agent and Odysseus application must never receive raw provider keys. This is aligned with the Phase 1.4 proposed target architecture; Gate 10 remains NOT TESTED and the Broker is disabled initially.

**ADR-012 — No direct host credential mount**

Do not mount the host home or provider credential directory into the Odysseus application container. Any future Broker access mechanism must be separately designed and tested; it must not weaken the Stage 1 host/application boundary.

---

## 13. Final note

This document is the future architectural reference for the Odysseus multi-provider integration; it is subordinate to the current Installation & Deployment Guide and Phase 1.4 audit for deployment constraints and security-gate status.

It records what was discovered, why the existing application architecture matters, what security risks were identified, and what a future implementation must preserve. Historical Distrobox/runtime assumptions are not current deployment instructions. Provider access remains deferred until the Gateway/Broker and network boundaries are accepted.

Future implementation changes should be compared against this document.

If the architecture changes, update this document deliberately and record the reason.

**The guiding principle: understand first, design once, implement carefully, verify everything.**

---

**Documentation alignment update — 2026-12-16:** reconciled the provider architecture with direct rootless Podman, the Stage 1 host/container boundary and the Phase 1.4 Gateway/Provider Broker target. Historical Distrobox observations are labeled as historical; host credentials are no longer described as directly readable by the application; Broker-mediated requests, Stage 1 exclusions and Gate 10's NOT TESTED status are explicit. Documentation-only change; no code, key, mount, service, network or host state changed.

---

**End of document.**
