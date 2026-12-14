# Architecture Evaluation and Decision Lessons

**Project:** Windows on Steam Deck / QEMU-KVM  
**Document type:** Architectural decision record and reusable engineering guidance  
**Status:** Retrospective and future-project evaluation standard  
**Recorded:** 2026-12-14

## 1. Purpose

This document records the architectural lessons from the Windows virtual-machine work on the Steam Deck and establishes a rule for future projects:

> **Evaluate the viable approaches before committing to an architecture. Compare the complete operational cost and capabilities—not just how quickly the first working result can be produced.**

The goal is not to select the most sophisticated design, nor to reject useful abstractions. It is to select the simplest architecture that meets the actual requirements while preserving security, flexibility, maintainability and room for future change.

This is a retrospective, not a claim that the initial experiment was wasted or that every project should use native virtualization.

## 2. Executive conclusion

The current native architecture—**QEMU/KVM managed through libvirt and VMM/virt-manager**—is the better operational architecture for the Windows VM environment established in this project.

It is more flexible and easier to manage and troubleshoot because VM configuration and lifecycle are handled directly through the virtualization management stack. It avoids an additional container-orchestration layer between the operator and the VM.

However, the earlier **Podman + Dockur + QEMU/KVM** implementation was valuable. It provided practical experience that could not have been obtained merely by reading documentation:

- It validated hardware-accelerated KVM execution on SteamOS.
- It demonstrated that rootless Podman could expose the required KVM capability to a containerized QEMU workload.
- It exposed real device, permission, storage, networking, lifecycle and console integration concerns.
- It provided a working Windows deployment and a concrete architecture against which native VMM could later be compared.
- It made the operational cost of an extra abstraction layer visible through actual deployment and troubleshooting.

**The prize was the knowledge gained through implementation, operation, troubleshooting and comparison—not the continued use of Dockur.**

A successful experiment does not have to become the final production architecture to have been worthwhile.

## 3. How the architecture evolved

### 3.1 Experimental phase — Podman + Dockur + QEMU/KVM

The initial design used the following execution chain:

```text
Steam Deck / SteamOS
        |
        v
   Rootless Podman
        |
        v
 Dockur Windows image
        |
        v
      QEMU
        |
        v
      KVM
        |
        v
   Windows guest
```

The design was reasonable for the original experimental objective: deploy a manually managed Windows laboratory on SteamOS, use persistent host-backed storage, expose a browser console, and keep the deployment reproducible and disposable.

Dockur supplied a packaged Windows/QEMU deployment workflow. Podman supplied container creation, configuration and lifecycle management. QEMU/KVM remained the actual virtualization engine.

The important technical distinction is that **Dockur was not an alternative hypervisor**. It added a container and deployment-management layer around QEMU/KVM.

### 3.2 Native VMM and remote management

The later VMM work established a native libvirt management path for the Steam Deck's QEMU/KVM user session. Remote access from Linux Mint was implemented through a dedicated SSH identity and restricted dispatch path, with SPICE console access relayed separately.

Conceptually:

```text
Linux Mint
  | virsh / virt-manager
  |
  | dedicated SSH identity
  v
Steam Deck OpenSSH
  |
  v
Restricted helper dispatch
  |
  v
Flatpak VMM / libvirt user session
  |
  v
QEMU/KVM
  |
  v
Virtual machines
```

The remote-management work did not itself deploy Windows; it made the Steam Deck's native VMM session manageable from Linux Mint. The SSH boundary was deliberately restricted and did not provide a general-purpose shell or unrestricted port forwarding.

Separately, the Windows guest was migrated to native QEMU/KVM/libvirt management on Linux Mint. These are distinct developments: remote management of the Deck's VMM session, and native Windows VM operation on Mint.

### 3.3 Operational conclusion

Once native VMM was available and validated, it provided a more direct route for ordinary VM operation. The Dockur approach no longer offered enough additional value to justify keeping it as the default long-term VM architecture for this environment.

In retrospect, the architecture should have been reassessed as soon as the native VMM path was proven—not only after the Windows migration was complete.

## 4. Comparing the approaches

Both approaches ultimately rely on QEMU/KVM. The difference is the management and packaging layers placed around that engine.

| Area | Podman + Dockur + QEMU/KVM | Native QEMU/KVM + libvirt + VMM |
|---|---|---|
| Virtualization engine | QEMU/KVM | QEMU/KVM |
| VM management | Dockur entrypoint and container configuration | libvirt domain configuration |
| Additional layer | Podman container plus Dockur | No container layer required |
| Configuration | Environment variables, container creation options and mounts | VM definition and libvirt configuration |
| Lifecycle | Container lifecycle also controls the packaged VM process | VM lifecycle managed directly through libvirt |
| Hardware access | Device exposure and permissions cross the container boundary | Direct host/libvirt/QEMU device configuration |
| Networking | Container and Dockur networking/forwarding model | libvirt networking and VM interface configuration |
| Storage | Host bind mounts exposed inside the container | VM disks and storage pools managed directly |
| Console | Dockur's web console/noVNC workflow | Native VMM console, including SPICE where configured |
| Resource changes | May require container recreation depending on the setting | Normally changed through VM configuration while respecting guest state |
| Troubleshooting | Host → Podman → Dockur → QEMU → guest | Host → libvirt/QEMU → guest |
| Reproducibility | Strong when image, environment and mounts are pinned and documented | Strong when domain XML, disk layout and supporting configuration are documented |
| Best fit | Packaged, reproducible, isolated or disposable container-managed VM workflows | General-purpose VM management and flexible ongoing operation |

This comparison is specific to the requirements and implementations evaluated here. It is not a universal performance or security benchmark.

## 5. What the Dockur experiment taught us

The experimental architecture delivered value in several distinct areas.

### 5.1 Hardware and platform validation

We did not merely assume that SteamOS could run the intended guest. We tested the actual host's KVM capability and the path by which QEMU could use it.

The successful containerized KVM test demonstrated that the Deck's virtualization capability could be used from a rootless Podman workload under the permissions and device configuration established for the experiment.

### 5.2 Container and hypervisor boundaries

The work made the distinction between these components concrete:

- SteamOS is the host operating system.
- KVM is the kernel virtualization facility.
- QEMU is the virtual machine process and device model.
- Dockur packages and orchestrates a Windows/QEMU workflow.
- Podman manages the container object and its isolation boundary.
- Windows is the guest operating system.

This layered understanding is reusable even when the final design does not use containers.

### 5.3 Operational troubleshooting

The implementation exposed the fact that a problem can originate at several different boundaries:

- Host device availability and permissions.
- Container device mapping and process identity.
- Container mounts and persistent storage.
- Environment variables and image behavior.
- Network publication and forwarding.
- QEMU startup and guest boot.
- Guest operating-system configuration.

That experience is useful when evaluating any system built from multiple layers.

### 5.4 Reproducibility and disposability

The project also explored pinned images, protected environment files, persistent host-backed guest storage, manual lifecycle scripts and explicit installation-media rules.

Those are useful engineering practices in their own right. They should be retained where appropriate even when the container deployment mechanism is no longer used.

## 6. Why native VMM became the preferred operational architecture

For the ongoing Windows VM environment, native VMM offers a shorter and more transparent management path.

1. **Fewer abstractions:** the operator works with libvirt and QEMU rather than managing a container that in turn launches QEMU.
2. **Direct VM control:** CPU, memory, disks, devices, network interfaces and console configuration are represented in the VM management layer.
3. **Clearer diagnostics:** fewer boundaries need to be inspected when a VM fails to start or behaves unexpectedly.
4. **More flexible management:** VM configuration and lifecycle are not coupled to a container's creation-time configuration.
5. **Native console integration:** VMM and SPICE provide a direct management and graphical-console workflow.
6. **Remote management:** the tested restricted SSH integration allows Linux Mint to manage the Deck's libvirt user session without requiring a general shell or installing native system packages on SteamOS.

This is a choice based on the actual operating requirements, not a claim that containers are inherently unsuitable for virtualization.

## 7. When a containerized VM approach can still be appropriate

Podman + Dockur should not be categorically rejected. It may be a good choice when its particular benefits are required.

Examples include:

- A disposable or short-lived VM laboratory.
- A repeatable packaged Windows deployment for a defined workflow.
- A workload that benefits from container-level packaging and separation.
- A deployment where the Dockur web console and predefined configuration are specifically useful.
- An environment where the operator wants to manage the VM as a project-specific container and accepts the additional operational layer.
- A workflow where container image pinning and recreation are more valuable than direct VM configurability.

The key question is not whether the container approach can run a VM. It can. The question is whether the container layer provides a meaningful benefit that outweighs its additional complexity for the intended use.

## 8. Reusable architecture evaluation method

Future projects should not begin with an assumed technology simply because it is familiar, quick to deploy or already present in an earlier project.

Before selecting an architecture, perform the following evaluation.

### Step 1 — Define the actual requirement

Record:

- What outcome must the project deliver?
- Is it experimental, disposable, temporary, long-running or production-like?
- Who operates it, and from where?
- Does it require remote access, automation, graphical access or unattended operation?
- What are the expected workload, performance and availability requirements?
- Which host, operating system, hardware and security boundaries must be preserved?
- What must remain persistent, and what may be recreated?

Separate mandatory requirements from preferences and conveniences.

### Step 2 — Identify plausible approaches

List the realistic alternatives before implementing one.

Include, where relevant:

- Native platform capabilities.
- Direct deployment on the host.
- A dedicated management framework.
- Containers or packaged application environments.
- Virtual machines or hypervisors.
- Hybrid approaches.

Do not create artificial alternatives just to make a comparison look comprehensive. Evaluate approaches that could genuinely satisfy the requirements.

### Step 3 — Compare the complete architecture

For each candidate, identify every layer between the user/operator and the workload.

Evaluate:

| Criterion | Questions to answer |
|---|---|
| Functional fit | Does it satisfy every mandatory requirement? |
| Complexity | How many components and boundaries must be operated? |
| Flexibility | How easily can configuration, devices and resources be changed? |
| Troubleshooting | How many layers must be inspected to isolate a fault? |
| Security | What privileges, exposed interfaces, secrets and trust boundaries are introduced? |
| Host impact | Does it change system packages, services, kernel settings or protected files? |
| Performance | Are there measurable overheads or resource constraints? |
| Persistence | Where does state live, and can it be preserved independently of the deployment layer? |
| Reproducibility | Can the environment be recreated from controlled, documented inputs? |
| Portability | Can it move to another host or platform without redesign? |
| Lifecycle | How are installation, upgrades, start, stop, recovery and removal handled? |
| Maintenance | Who maintains each component, and how are versions and compatibility managed? |
| Exit strategy | Can the workload be migrated away without losing data or becoming dependent on proprietary state? |

### Step 4 — Distinguish useful abstraction from unnecessary layering

For every additional component, write down:

- What concrete capability does it provide?
- Is that capability already provided by the underlying platform?
- Does it simplify the operator's work or merely move complexity elsewhere?
- What new failure modes and security boundaries does it introduce?
- Can the same outcome be achieved with fewer components?
- Is the additional layer required by a real constraint or only by convenience?

An abstraction is justified when its benefits are real, relevant and greater than its operational cost.

### Step 5 — Validate with a bounded experiment

When the choice is uncertain, run a small proof of concept before committing to a full deployment.

A proof of concept should:

- Test the highest-risk technical assumption first.
- Use the actual target hardware and operating system where possible.
- Keep host changes minimal and reversible.
- Use disposable data unless persistence is itself being tested.
- Record commands, configuration, versions and observable results.
- Separate verified facts from assumptions and proposals.
- Define success and failure criteria before the test.
- Avoid turning an experiment into permanent infrastructure by default.

The experiment should produce evidence that helps choose an architecture—not merely demonstrate that one candidate can be made to work.

### Step 6 — Reassess after new capabilities become available

Architecture decisions are not irreversible.

Reopen the decision when:

- A native platform capability becomes available.
- A previously unavailable management tool is installed and validated.
- The requirements change from experimental to operational.
- The current design introduces recurring troubleshooting or maintenance cost.
- A migration or alternative implementation demonstrates a simpler route.
- New evidence invalidates an original assumption.

Do not keep an architecture solely because time has already been invested in it. Preserve the knowledge and evidence, then choose the best current solution.

### Step 7 — Record the decision and the rejected alternatives

For the selected architecture, document:

- The decision and date.
- Requirements and constraints.
- Alternatives evaluated.
- Reasons for selection.
- Known disadvantages and accepted trade-offs.
- Validation evidence.
- Migration or exit strategy.
- Conditions that would trigger a future review.

Rejected approaches should not be described as failures unless they actually failed their stated objectives. An approach can be technically successful and still be rejected because another approach is better for the operational requirements.

## 9. Lightweight decision matrix

Use this matrix during future architecture reviews. Score each candidate from 1 (poor) to 5 (strong), and record evidence for each score. Mark criteria that are mandatory separately; a high total score must never compensate for failure to meet a mandatory requirement.

| Criterion | Weight | Candidate A | Candidate B | Evidence / notes |
|---|---:|---:|---:|---|
| Functional fit | Mandatory | — | — | |
| Security and boundary clarity | High | — | — | |
| Operational simplicity | High | — | — | |
| Troubleshooting clarity | High | — | — | |
| Flexibility | Medium | — | — | |
| Host impact | High | — | — | |
| Reproducibility | Medium | — | — | |
| Performance | As required | — | — | |
| Portability | As required | — | — | |
| Maintenance burden | High | — | — | |
| Exit / migration path | Medium | — | — | |

The matrix is a decision aid, not a substitute for engineering judgement. Do not calculate a misleading aggregate score when requirements, weights or evidence are not comparable.

## 10. Decision record for this project

| Item | Decision / finding |
|---|---|
| Initial experimental architecture | Rootless Podman + Dockur + QEMU/KVM on SteamOS |
| Experimental outcome | Successful and valuable for platform validation and practical learning |
| Later management capability | Native VMM/libvirt QEMU/KVM session on SteamOS, remotely manageable from Mint through restricted SSH |
| Separate Windows migration | Windows guest subsequently operated through native QEMU/KVM/libvirt on Linux Mint |
| Preferred ongoing VM architecture | Native QEMU/KVM + libvirt + VMM/virt-manager |
| Dockur status | Retain as historical experimental implementation and technical reference; not the default ongoing VM architecture |
| Primary reason for final choice | Fewer layers, direct VM configuration, flexibility and easier management/troubleshooting |
| Main lesson | Evaluate alternatives and reassess when evidence or platform capabilities change |

### Documentation treatment

The Dockur implementation, deployment evidence and troubleshooting history should be preserved as project history. They explain how the team validated KVM on SteamOS and why the final operational architecture changed.

Historical documents should be clearly labelled as historical where their instructions no longer describe the current deployment. They should not be silently rewritten to make the earlier experiment appear to have used native VMM.

The current Windows project README and older Dockur operating guides may therefore need a separate status/architecture refresh so that readers can distinguish the original experiment from the later native VMM architecture. This document does not itself change those other files.

## 11. Final engineering principle

> **Explore broadly, test deliberately, compare honestly, then operate simply.**

We should not confuse the first working solution with the best long-term solution. Nor should we confuse a superseded experiment with wasted work.

The Podman + Dockur phase gave us practical knowledge, evidence and a reference implementation. The native QEMU/KVM + libvirt + VMM architecture is now the more appropriate operational choice for this environment.

For future projects, the standard is clear: evaluate all realistic approaches before committing, validate uncertain assumptions with bounded experiments, account for every added abstraction, and preserve the lessons even when the final architecture changes.

---

*Project: laconic-lab / projects / windows*  
*Related documents: [Windows VM Installation Guide](./WINDOWS-VM-INSTALLATION-GUIDE.md), [Windows VM Lifecycle and Script Philosophy](./WINDOWS-VM-LIFECYCLE-AND-SCRIPT-PHILOSOPHY.md), [Windows VM Connections and Credentials](./WINDOWS-VM-CONNECTIONS-AND-CREDENTIALS.md).*
