# RB-002 Weekly maintenance

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | Weekly (e.g. Monday) |
| Systems | AD, Intune, M365, backup |
| Required access | Admin roles as per tasks |
| Estimated time | 1-3 hours |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Procedure
1. **Patch review:** check last Patch Tuesday deployment status (WUfB rings, WSUS, Azure Update Manager). Chase failed devices.
2. **Restore test:** restore one random file/VM sample to a scratch location; record result.
3. **Capacity:** review disk growth, Hyper-V host memory, storage pool health.
   ```powershell
   Get-StoragePool | Get-PhysicalDisk | Select FriendlyName,HealthStatus,OperationalStatus
   ```
4. **Privileged groups snapshot:**
   ```powershell
   ./scripts/Get-PrivilegedGroupSnapshot.ps1 -OutputPath ./output
   ```
   Compare with last week; any unexplained change goes to security.
5. **Stale objects:**
   ```powershell
   ./scripts/Get-StaleADObjects.ps1 -DaysInactive 90 -OutputPath ./output
   ```
6. **Intune:** app install failures, non-compliant devices, update ring status.
   ```powershell
   ./scripts/Get-IntuneNoncompliant.ps1
   ```
7. **M365:** license usage, guest users, new forwarding rules, Secure Score recommendations.
8. **Audit logs:** Entra audit logs and Purview audit for admin changes; AD events 4728/4732/4756 for group changes.

## Verification
- [ ] Weekly report filed
- [ ] Follow-up tickets raised
