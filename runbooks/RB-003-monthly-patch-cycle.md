# RB-003 Monthly patch cycle

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | Monthly, after Patch Tuesday (2nd Tuesday) |
| Systems | WUfB/Autopatch, WSUS or Azure Update Manager, Servers |
| Required access | Intune Admin, Server Admin |
| Estimated time | Spread across 3 weeks |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Timeline
| Day | Action |
|---|---|
| T+0 (Tue) | Patches released. Read release notes and known issues. |
| T+1 to T+3 | Pilot ring (IT + volunteers, ~5%). Monitor. |
| T+7 | Broad ring workstations (Intune update rings). |
| T+10 to T+14 | Non-critical servers, then critical servers in maintenance windows. |
| T+21 | Report and clean up stragglers. |

## Procedure
1. Review CVEs; decide if any need **expedited** deployment (zero-day exploited in the wild).
2. Confirm update rings and deferrals in Intune; adjust deadlines.
3. Take checkpoints/backups of servers before the window.
4. Patch servers in order: test, non-critical, DCs one at a time, then critical apps.
   ```powershell
   # Cluster-Aware Updating example
   Invoke-CauRun -ClusterName <CLUSTER> -CauPluginName Microsoft.WindowsUpdatePlugin -MaxFailedNodes 1 -Force
   ```
5. After reboot validate services, replication (`repadmin /replsummary`) and application health checks.
6. Record installed KBs:
   ```powershell
   Get-HotFix | Where InstalledOn -gt (Get-Date).AddDays(-30)
   ```

## Rollback
Use [PB-006](../playbooks/PB-006-bad-patch-rollback.md).

## Verification
- [ ] Compliance >= 95% by T+21
- [ ] Exceptions documented
