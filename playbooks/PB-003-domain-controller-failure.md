# PB-003 Domain controller failure

| Field | Value |
|---|---|
| Owner | <security/ops lead> |
| Severity | High |
| Trigger | DC offline, authentication failures, replication errors, hardware loss |
| Incident lead | <ONCALL> |
| Last reviewed | YYYY-MM-DD |
| Last exercised | YYYY-MM-DD |

## 1. Triage
```powershell
Get-ADDomainController -Filter * | Select Name,Site,IsGlobalCatalog
netdom query fsmo
Test-NetConnection <DC> -Port 389
```
- Are other DCs reachable? Did the failed DC hold FSMO roles?

## 2. Decision tree
- **Other DCs healthy, failed DC recoverable soon:** repair hardware/VM and bring back; check replication.
- **DC holds FSMO roles and outage is short:** wait. Seize only if the DC will never return.
- **DC will never return:** seize roles and clean up metadata.

## 3. Recovery steps
1. Seize FSMO roles (only if the old DC will never return online):
   ```powershell
   Move-ADDirectoryServerOperationMasterRole -Identity <HealthyDC> -OperationMasterRole 0,1,2,3,4 -Force
   ```
2. Remove failed DC metadata:
   ```powershell
   Remove-ADDomainController -Identity <FailedDC> -ForceRemoval -Confirm:$false
   ```
   Then clean DNS records and AD Sites and Services leftovers.
3. Deploy a new DC; promote; confirm DNS and replication.
   ```powershell
   Install-ADDSDomainController -DomainName <DOMAIN> -InstallDns -Credential (Get-Credential)
   ```
4. Restore from System State backup only if **all** DCs are lost (authoritative restore via DSRM).
5. Never restore a VM snapshot of a DC unless VM-GenerationID is supported and the process is verified.

## 4. Verify
```powershell
dcdiag /v
repadmin /replsummary
```
- [ ] Clients resolve via remaining DCs; DHCP DNS option updated; Time source correct (PDC emulator).

## 5. Post-incident
Update DR docs; check DC count and site coverage; test backups.
