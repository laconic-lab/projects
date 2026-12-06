# ODYSSEUS
# The Personal AI Environment — Product Vision & Capability Blueprint

> **A product vision for an AI environment that can think, remember, understand, create and act — without owning the machine beneath it.**
>
> **Document ID:** ODYSSEUS-PRODUCT-VISION  
> **Version:** 1.0  
> **Record date:** 2026-12-06  
> **Status:** PRODUCT VISION — SOURCE-INFORMED / DEPLOYMENT NOT AUTHORIZED  
> **Product direction:** Local-first, owner-directed, modular personal AI environment  
> **Canonical path:** `odysseus/docs/second.installation/ODYSSEUS-PRODUCT-VISION-AND-CAPABILITY-BLUEPRINT.md`

---

## The ambition

Odysseus is not meant to be another chat window. It is not meant to be a pile of containers, a dashboard of disconnected utilities, or a chatbot that forgets everything the moment a conversation ends.

**Odysseus is envisioned as a personal AI environment: one coherent place where intelligence meets knowledge, where knowledge meets media, and where useful work can move from conversation into action.**

It should be able to understand a question, consult relevant information, inspect documents, interpret media, remember what matters, use selected tools, and help complete a workflow. Its capabilities should feel connected rather than bolted together.

The ambition is substantial: a capable digital companion and working environment, shaped around its owner's needs, running with deliberate control over its data, services and authority.

The name is a promise of exploration. The product should be curious, resourceful and adaptable — but never reckless.

> **Think broadly. Remember intelligently. Work across formats. Act deliberately. Remain under the owner's control.**

---

## 1. What Odysseus is

Odysseus is a modular personal AI platform built around an Agent and an expanding set of capabilities.

At its centre is a conversational interface. Around it sits a capability ecosystem:

- **Intelligence:** reasoning, conversation, tool selection and multi-step task orchestration.
- **Knowledge:** documents, retrieval, semantic search and persistent memory.
- **Media understanding:** images, PDFs, video, audio, OCR and transcription.
- **Connected work:** selected browser, email and application workflows.
- **Execution and automation:** carefully selected tools that can turn an intention into a completed task.
- **Continuity:** sessions, background work, durable data and the ability to pick up useful context.

The product is the experience created by these capabilities working together — not any one model, framework, container or API.

Odysseus is intended to be **local-first**, with the Steam Deck serving as the planned host platform for this deployment. Local-first is a product direction, not a claim that the current installation is complete or that every model and external integration must run locally. The architecture should make deliberate choices about what stays local, what may connect externally, and what data is allowed to cross that boundary.

### The product in one sentence

**Odysseus is an owner-controlled personal AI environment that brings conversation, memory, knowledge, media intelligence and useful workflows together in one extensible system.**

---

## 2. The experience we are building

A good product is not defined by the number of endpoints it exposes. It is defined by what a person can accomplish with it.

The intended experience is fluid:

1. Start with a natural conversation rather than a rigid command syntax.
2. Let the Agent understand the goal and identify the knowledge or tools that may help.
3. Bring relevant documents, memories or media into the task.
4. Show meaningful progress while work is happening.
5. Keep long-running work observable and controllable.
6. Return a useful result — an explanation, a summary, a transformed asset, a draft or a completed workflow.
7. Preserve the information that should remain useful later.

The user should not need to know whether a result came from a Python library, a route handler, a vector database or a background worker. Those are implementation details. The product should present a coherent capability, explain uncertainty, and make its actions understandable.

### A few illustrative journeys

These are product scenarios, not claims that every workflow is already enabled or validated.

**The researcher**  
Ask a question, bring in a collection of documents, extract relevant passages, compare their contents and build a useful synthesis. The system should make the source material traceable rather than inventing certainty.

**The archivist**  
Provide a PDF, image or recording. Odysseus should be able to extract information, make it searchable, transcribe speech where supported, and help turn a loose collection of files into usable knowledge.

**The creator**  
Work with images and video, inspect frames, transform assets and combine the results with conversational guidance. The user should remain in charge of the original material and any generated output.

**The everyday operator**  
Ask Odysseus to prepare an email response, summarize an attachment, investigate a web page or help complete a repetitive workflow. Connected actions should be explicit, scoped and reviewable.

**The long-running collaborator**  
Start a task, see its progress, stop it when necessary, and understand whether it continues after the browser or conversation disconnects. Background work should never become invisible work.

---

## 3. The capability constellation

Odysseus should feel like one environment with several complementary intelligences.

### 3.1 Agent intelligence — the navigator

The Agent is the conversational and orchestration core.

Its role is to:
- understand natural-language requests;
- reason through a task and identify useful steps;
- select from the tools made available to it;
- coordinate tool calls and report progress;
- manage work associated with a conversation/session;
- return results in a form the user can understand and use.

The pinned source contains an Agent loop, tool dispatch and session-associated run handling. Within one Agent stream, tool blocks are awaited sequentially. Detached runs can continue beyond a browser/SSE subscriber disconnect, and a new run for the same session replaces the previous run. Independent sessions can still run concurrently; this is not a process-wide workload governor.

**Product aspiration:** an assistant that feels capable and continuous, not a thin wrapper around a model response.

**Design expectation:** progress, cancellation, run ownership and concurrency must be visible and reliable. A task that continues after a client disconnect must remain discoverable and controllable.

### 3.2 Knowledge and memory — the library

A useful assistant needs more than a conversation transcript. It needs ways to work with information.

The knowledge layer is intended to bring together:
- document ingestion and extraction;
- PDF processing and OCR;
- searchable content;
- retrieval-augmented generation (RAG);
- semantic/vector retrieval;
- persistent memory and recall;
- the ability to connect a current question with previously stored material.

The selected architecture retains ChromaDB as a separate internal-only vector service, with its own `/data` persistent volume and independent backup/recovery. This is an architectural decision, not a statement that the service is currently deployed or cleared for use. The pinned Chroma 1.5.9 image candidate is blocked; do not pull or run it. A reviewed, non-blocked stable image and immutable digest are still required.

**Product aspiration:** Odysseus should become a useful personal knowledge companion — able to find, connect and explain information across a growing body of material.

**Design expectation:** memory must be inspectable, maintainable and recoverable. Retrieval should support answers, not manufacture facts.

### 3.3 Media intelligence — eyes, ears and document senses

The source inventory shows media processing across several parts of the application, not just one Agent tool.

The reviewed capability families include:
- PDF page and document processing;
- OCR and embedded-image text extraction;
- image handling and transformation;
- video frame extraction through FFmpeg;
- local speech-to-text using faster-whisper;
- PDF attachment extraction in email workflows;
- document conversion, rendering and export.

These capabilities create an important product distinction: Odysseus is not limited to text-in/text-out interaction. It is being shaped to work with the materials people actually use — documents, pictures, recordings and video.

**Product aspiration:** provide one conversational entry point to inspect, understand and transform different kinds of media.

**Design expectation:** media work must be bounded and observable. The source review identified worker-cancellation and temporary-storage lifecycle concerns across multiple paths. A cancelled coroutine does not automatically stop a blocking worker thread. Shared admission control, aggregate storage budgets and worker-aware cleanup remain design requirements, not completed features.

### 3.4 Connected workflows — from answers to useful work

An assistant becomes more valuable when it can help move work forward.

The source inventory identifies workflow families including:
- email attachment text extraction for summarization and reply drafting;
- browser-related identity and screenshot support;
- detached shell/Cookbook operational paths;
- document export and email-compose attachment handling;
- background task execution and progress streaming.

Not every upstream route should automatically become a product feature. Some execution surfaces may remain disabled, excluded or separately brokered in the Steam Deck deployment. In particular, autonomous shell, Python, Cookbook, custom MCP and similar execution authority must not be treated as safe merely because upstream source contains them.

**Product aspiration:** connect the Agent to useful workflows without turning every integration into unrestricted machine access.

**Design expectation:** each integration has a clear purpose, narrow permissions, understandable effects and an owner-controlled authorization model.

### 3.5 Continuity — work that does not evaporate

Odysseus should support more than isolated question-and-answer exchanges.

The product direction includes:
- session-aware work;
- progress reporting;
- explicit Stop behaviour;
- durable knowledge and application state;
- background task visibility;
- recoverable persistent data.

Continuity is not the same as uncontrolled autonomy. Long-running work must have an identifiable owner, a clear lifecycle and a reliable way to stop or inspect it.

---

## 4. What makes Odysseus distinctive

The product should be shaped by a few strong principles.

### Owner-directed, not platform-directed

The owner decides what Odysseus is for, what it may access and which capabilities are worth enabling. The platform should adapt to the intended work rather than forcing the project into a generic enterprise workflow.

### Local-first, not local-at-any-cost

The system should favour local control and keep data close to its owner where practical. External services may still be useful, but their role must be deliberate, visible and bounded. “Local-first” must not become an excuse to ignore updates, provenance, resource limits or security.

### Modular, not fragmented

Services may be separate internally, but their capabilities should combine into one understandable experience. Modularity exists to improve maintainability, isolation and choice — not to make the user operate a small data centre.

### Capable, not omnipotent

Odysseus should have enough capability to be genuinely useful and no more authority than its approved purpose requires.

This is a defining product quality. If the Agent is manipulated, processes hostile content or behaves incorrectly, its effective authority must remain bounded by enforceable controls. Prompts and good intentions are not security boundaries.

### Transparent, not theatrical

The system should distinguish what it knows, what it inferred, what it did, what failed and what remains uncertain. A confident interface must never conceal experimental internals or unverified results.

### Extensible, not disposable

The architecture should make it possible to add models, tools, media handlers and integrations without rebuilding the entire product each time. Extensions must still fit the system's data, security and lifecycle principles.

---

## 5. The architecture behind the experience

The user should experience one product. Under the surface, Odysseus is a collection of cooperating components with distinct responsibilities.

| Product layer | Purpose | Intended relationship |
|---|---|---|
| Conversational interface | The user's primary point of interaction | Presents the system as one assistant |
| Agent and orchestration | Reasoning, tool selection, task flow and progress | Coordinates approved capabilities |
| Knowledge and memory | Documents, retrieval and durable recall | Supplies relevant context to the Agent |
| Media services | PDF, OCR, image, video and audio processing | Converts varied inputs into usable information |
| Workflow integrations | Email, browser and selected application actions | Extends the assistant into practical work |
| Persistent data services | Application state, vector data and user-created content | Keeps durable information separate and recoverable |
| Runtime and host boundary | Process, storage, network and execution restrictions | Constrains the system independently of Agent behaviour |

The planned deployment target is a project-contained environment on SteamOS, with durable project data under `/home/deck/odysseus-box/`. The host should remain an infrastructure platform, not the Agent's unrestricted workspace.

The current deployment design direction includes:
- a fixed non-root application identity;
- a read-only application root where compatible;
- one dedicated application data volume at `/app/data`;
- Chroma as a separate internal-only service with its own data volume;
- no broad host-home or source-tree mount;
- no unrestricted runtime/container-management socket;
- deliberately limited network access;
- manual lifecycle rather than automatic host startup.

These are design directions and evidence-backed partial findings, not a declaration of deployment readiness. The Phase 1.4 audit remains the authoritative record of exact technical evidence, test scope, blockers and gate status.

---

## 6. Product maturity — ambition with honest labels

Odysseus should be ambitious in its vision and exacting in its claims. The following labels prevent source presence from being mistaken for a finished, deployed feature.

| Label | Meaning |
|---|---|
| **Source-present** | The pinned upstream source contains the relevant implementation path |
| **Source-reviewed** | The path has been inspected at the pinned revision; runtime behaviour is not thereby proven |
| **Runtime-validated** | A defined behaviour passed a test in the exact stated environment and scope |
| **Architecture-selected** | The project direction has been chosen, but implementation or validation may remain open |
| **Experimental** | Available for investigation, not yet accepted as a dependable product capability |
| **Blocked** | A known issue prevents adoption in the current design |
| **Planned** | Part of the intended product direction, not yet demonstrated |
| **Excluded / deferred** | Not part of the current deployment profile unless separately reconsidered |

### Current source-informed snapshot

| Capability / area | Current understanding | Product maturity |
|---|---|---|
| Agent loop and tool dispatch | Present in pinned source; sequential tool blocks within one stream | Source-reviewed |
| Session-associated runs | Present; detached work can outlive a client connection | Source-reviewed; lifecycle controls need further validation |
| PDF and OCR paths | Present across Agent, document, memory and email flows | Source-reviewed |
| Image and video processing | Present in media paths, including FFmpeg frame work | Source-reviewed; workload lifecycle remains open |
| Speech-to-text | Local faster-whisper path identified | Source-reviewed |
| Email attachment extraction | PDF attachment extraction used in email workflows | Source-reviewed |
| Browser identity/screenshot support | Helpers identified; live screenshot-helper caller at the pinned revision not confirmed | Inconclusive / further trace required |
| Chroma vector service | Retention architecture selected; image candidate blocked | Architecture-selected / blocked image |
| Persistent semantic memory | Intended through the vector-memory architecture | Planned pending deployable service and end-to-end validation |
| Broad automation/execution | Upstream paths exist, but are not automatically accepted for the target deployment | Excluded or separately brokered pending design |
| Steam Deck deployment | Target architecture under feasibility/security audit | Not deployed; installation not authorized |

This table is a product-level summary. It does not replace the canonical technical evidence ledger.

---

## 7. The roadmap — from source capability to trusted product

The roadmap is expressed in product outcomes rather than a list of containers to install.

### Horizon I — Establish the core

**Outcome:** a minimal, dependable Odysseus environment.

- Establish a reproducible, reviewed application build.
- Confirm the exact runtime identity, filesystem and network profile.
- Preserve the conversational Agent experience.
- Establish durable application state and a recoverable data layout.
- Keep the initial capability set focused; do not enable every upstream integration by default.

**Success looks like:** Odysseus starts predictably, performs its approved core tasks, survives expected lifecycle events and cannot cross its intended host boundary.

### Horizon II — Give it a library

**Outcome:** useful document knowledge and persistent recall.

- Resolve the Chroma image blocker with a reviewed stable immutable candidate.
- Validate independent storage, backup and restore.
- Complete document ingestion and retrieval paths.
- Establish transparent memory creation, retrieval and maintenance.
- Test retrieval quality and source traceability.

**Success looks like:** Odysseus can use a growing body of personal knowledge without confusing retrieval with truth or sacrificing recoverability.

### Horizon III — Open its senses

**Outcome:** dependable work across media.

- Map every enabled media/document path to a shared resource-admission model.
- Bound active work, queue depth, per-operation inputs and aggregate temporary storage.
- Tie cancellation and cleanup to actual worker and subprocess completion.
- Validate PDF, OCR, image, video and speech workflows under representative workloads.

**Success looks like:** media tasks are useful, predictable and safe under both normal load and failure conditions.

### Horizon IV — Connect the working world

**Outcome:** selected workflows that turn assistance into action.

- Choose integrations by practical value, not by upstream availability.
- Introduce narrow interfaces and explicit permissions.
- Keep sensitive actions reviewable and owner-controlled.
- Make long-running tasks observable, stoppable and recoverable.
- Keep high-authority execution surfaces excluded unless a separate enforceable design justifies them.

**Success looks like:** Odysseus can help complete real work without becoming an unrestricted operator of its host.

### Horizon V — Make it feel like one product

**Outcome:** a coherent personal AI environment rather than a technical assembly.

- Bring capabilities together through consistent interaction patterns.
- Make progress, sources, uncertainty and actions understandable.
- Improve continuity and memory management.
- Add extensions without compromising the core.
- Refine the interface around actual workflows.

**Success looks like:** the user thinks in terms of what they want to accomplish, not which service or subsystem must be operated.

---

## 8. The promise — power with ownership

Odysseus should earn trust through the way it is designed and the way it behaves.

It should aim to provide:

- **Ownership:** the owner controls its scope, data, integrations and lifecycle.
- **Privacy:** data access and external connections are deliberate, not accidental.
- **Containment:** Agent capability does not imply host authority.
- **Reliability:** tasks, failures and resource limits have defined behaviour.
- **Recoverability:** important data has a proven backup and restore path.
- **Clarity:** the system distinguishes evidence, inference, action and uncertainty.
- **Adaptability:** new capabilities can be introduced without surrendering the principles that make the environment trustworthy.

The central promise is not that Odysseus can do everything.

It is that Odysseus can become exceptionally useful while remaining understandable, bounded and owned.

> **A personal AI environment with the reach of a capable assistant — and the discipline to know where its authority ends.**

---

## 9. What this document is — and what it is not

This is the product vision and capability blueprint for the second Odysseus rebuild. It describes the intended product, the capability landscape, the experience, the design philosophy and the path from upstream source to a dependable environment.

It is not:
- a legal or corporate governance charter;
- a division of responsibilities between fictional project departments;
- a deployment recipe;
- proof that every source capability is enabled or secure;
- an installation authorization;
- a replacement for the technical audit.

The project owner remains the decision-maker. This document expresses the product direction; the technical audit establishes what the evidence currently supports.

### Documentation relationship

| Document | Role |
|---|---|
| **Product Vision & Capability Blueprint** (this document) | What Odysseus is meant to become, why it matters and what capabilities define it |
| [Phase 1.4 Deployment Feasibility & Security Audit](./2.audit/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT.md) | Technical source of truth for evidence, tests, blockers and deployment gates |
| [Second Rebuild README](./README.md) | Navigation, current status and continuity |
| [Future Installation & Deployment Guide](./3.installation/ODYSSEUS-INSTALLATION-GUIDE.md) | Future deployment design and procedure, subject to approval |
| [Deck Engineering & Security Baseline](../../../deck/docs/ENGINEERING-AND-SECURITY-BASELINE.md) | Shared engineering and security principles |

**Current project status:** Phase 1.4 remains ACTIVE — AUDIT ONLY. Gate 6 remains OPEN. Gate 7 is blocked until Gate 6 formally closes. Installation remains **NOT AUTHORIZED**.

---

*Odysseus is the destination. The source code is the starting point. The product is what we make of it.*
