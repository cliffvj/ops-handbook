# Scripts

| Script | Purpose | Changes anything? |
|---|---|---|
| `Invoke-DailyHealthCheck.ps1` | Server disk, memory, services, error events | No |
| `Get-StaleADObjects.ps1` | Inactive AD users and computers | No |
| `Get-PrivilegedGroupSnapshot.ps1` | Privileged group membership snapshot | No |
| `Get-IntuneNoncompliant.ps1` | Non-compliant Intune devices (Graph) | No |
| `Offboard-User.ps1` | Disable, revoke sessions, remove groups | **Yes** (`-WhatIf` supported) |

Requirements: PowerShell 7.2+, RSAT ActiveDirectory module, Microsoft.Graph modules, and the least-privilege roles listed in each runbook. Review code before running in production and test in a lab first.
