# RB-001 Daily health check

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | Daily, start of shift |
| Systems | Windows Server, AD, Entra, Intune, M365 |
| Required access | Server Operator, Intune Reader, Security Reader |
| Estimated time | 15-30 min |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Purpose
Catch failures early: services, disks, replication, backups, sync, security alerts, device compliance.

## Procedure
1. **Service health:** M365 admin center > Health > Service health. Note incidents in the ticket channel.
2. **Security:** Defender portal incidents and alerts; Entra > Protection > Risky users / risky sign-ins. Triage anything High.
3. **Servers:** run the health script.
   ```powershell
   ./scripts/Invoke-DailyHealthCheck.ps1 -ComputerName (Get-Content ./servers.txt) -OutputPath ./output
   ```
   Investigate: disk < 15% free, memory < 10% free, stopped automatic services, critical/error events in 24h.
4. **AD replication:**
   ```powershell
   repadmin /replsummary
   dcdiag /q
   ```
   Any failure: open [PB-004](../playbooks/PB-004-ad-replication-failure.md).
5. **Entra Connect sync (if hybrid):**
   ```powershell
   Get-ADSyncScheduler
   ```
   Confirm last sync is within 30 min and no export errors.
6. **Backups:** confirm last night's jobs succeeded; retry or raise a ticket for failures.
7. **Intune:** Devices > Monitor > Device compliance, Failed apps, Autopilot deployment failures.
8. **Mail flow:** Exchange admin center > Mail flow and Defender > Quarantine.
9. **Queue:** process lockouts and resets per [RB-008](RB-008-lockout-password-reset.md).

## Verification
- [ ] All checks completed and exceptions ticketed
- [ ] Output file saved to the ops share (not this repo)

## Escalation
Critical service down or active security incident: page <ONCALL>, start the matching playbook.
