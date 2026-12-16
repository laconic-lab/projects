# Odysseus — Second Rebuild

This directory contains the documentation for the Odysseus second rebuild. The name `second.installation` is retained as a historical project identifier.

## Current status

**Staged installation is authorized (2026-12-16).** The restricted Stage 1 core UI/auth container is running at `127.0.0.1:7011`; initial installer checks and internal-network attachment are verified. Stage 1 application acceptance remains partial, and Phase 1.4 technical gates remain open.

## Start here

| Document | Purpose |
|---|---|
| [Product Vision & Capability Blueprint](./ODYSSEUS-PRODUCT-VISION-AND-CAPABILITY-BLUEPRINT.md) | Intended product and capability scope |
| [Audit 1 — Phase 1.3](./1.audit/archive/ODYSSEUS%20%E2%80%94%20Phase%201.3%20Reset%20%26%20Security%20Audit.md) | Closed source-level security audit |
| [Audit 2 — Phase 1.4](./2.audit/ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT.md) | Active deployment-feasibility audit; authoritative technical evidence, blockers and gate status |
| [Installation & Deployment Guide](./3.installation/ODYSSEUS-INSTALLATION-GUIDE.md) | Current deployment design, prerequisites, stages and procedures |
| [Installation Journey](./3.installation/ODYSSEUS-INSTALLATION-JOURNEY.md) | Chronological record of installation decisions, attempts and outcomes |

## Document boundaries

- **Audit 1** records the original source-level review. Its closure does not establish runtime security.
- **Audit 2** is the source of truth for security findings, test evidence, unresolved blockers and gate status.
- **Installation Guide** defines the current approved deployment approach and the procedures to follow.
- **Installation Journey** records what happened during implementation. It does not replace the guide or duplicate the audit ledger.

If documents disagree, stop and reconcile them. Use the canonical Phase 1.4 audit for technical findings and gate status; use the installation guide for the current permitted procedure.

## Directory map

```text
second.installation/
├── README.md
├── ODYSSEUS-PRODUCT-VISION-AND-CAPABILITY-BLUEPRINT.md
├── 1.audit/
│   └── archive/
├── 2.audit/
│   ├── ODYSSEUS-PHASE-1.4-DEPLOYMENT-FEASIBILITY-AUDIT.md
│   └── archive/
└── 3.installation/
    ├── ODYSSEUS-INSTALLATION-GUIDE.md
    ├── ODYSSEUS-INSTALLATION-JOURNEY.md
    └── scripts/
```

Historical audit exports and versioned snapshots remain in their archive directories. Detailed test evidence belongs in Audit 2, not in this README.
