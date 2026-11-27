# IT Operations Handbook: Runbooks and Playbooks

Operational documentation for **Windows Server, Active Directory, Entra ID, Intune/Windows 11, Windows 365, Microsoft 365 and PowerShell automation**.

## Runbook vs Playbook

| | **Runbook** | **Playbook** |
|---|---|---|
| Purpose | Repeatable, routine procedure | Response to a scenario or incident with decisions |
| Trigger | Schedule or request (daily, weekly, new hire) | Alert, outage, or security event |
| Style | Step-by-step checklist | Decision tree: detect, contain, fix, recover, review |
| Folder | `runbooks/` | `playbooks/` |
| ID prefix | `RB-###` | `PB-###` |

## Index

### Runbooks
| ID | Title | Cadence |
|---|---|---|
| [RB-001](runbooks/RB-001-daily-health-check.md) | Daily health check | Daily |
| [RB-002](runbooks/RB-002-weekly-maintenance.md) | Weekly maintenance | Weekly |
| [RB-003](runbooks/RB-003-monthly-patch-cycle.md) | Monthly patch cycle | Monthly |
| [RB-004](runbooks/RB-004-quarterly-annual-review.md) | Quarterly and annual review | Quarterly/Annual |
| [RB-005](runbooks/RB-005-new-server-build.md) | New Windows Server build | As needed |
| [RB-006](runbooks/RB-006-user-onboarding.md) | User onboarding | As needed |
| [RB-007](runbooks/RB-007-user-offboarding.md) | User offboarding | As needed |
| [RB-008](runbooks/RB-008-lockout-password-reset.md) | Account lockout and password reset | As needed |
| [RB-009](runbooks/RB-009-autopilot-device-deploy.md) | Autopilot device deployment | As needed |

### Playbooks
| ID | Title | Severity |
|---|---|---|
| [PB-001](playbooks/PB-001-compromised-account.md) | Compromised user account | High |
| [PB-002](playbooks/PB-002-suspected-ransomware.md) | Suspected ransomware | Critical |
| [PB-003](playbooks/PB-003-domain-controller-failure.md) | Domain controller failure | High |
| [PB-004](playbooks/PB-004-ad-replication-failure.md) | AD replication failure | Medium |
| [PB-005](playbooks/PB-005-intune-policy-not-applying.md) | Intune policy or app not applying | Low/Medium |
| [PB-006](playbooks/PB-006-bad-patch-rollback.md) | Bad patch / rollback | Medium/High |
| [PB-007](playbooks/PB-007-mail-delivery-failure.md) | Mail delivery failure | Medium |

### Scripts
See [`scripts/`](scripts/). All scripts target **PowerShell 7.2+**, support `-WhatIf` where they change anything, and are linted in CI.

## Using this repo
1. Fork or clone, then replace placeholders like `<TENANT>`, `<DOMAIN>`, `<ONCALL>` in each file (search for `<`).
2. Copy templates from `docs/` for new documents.
3. Change docs through pull requests; at least one reviewer approves.
4. Each document has an **Owner**, **Last reviewed** date and **Review cycle**. Review at least every 6 months.
5. Never commit secrets, tenant IDs of sensitive tenants, passwords, keys or customer data.

## Rendering options
GitHub and GitLab render Markdown natively. For a searchable site, add MkDocs Material or GitLab/GitHub Pages later.
