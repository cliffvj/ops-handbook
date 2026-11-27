# RB-004 Quarterly and annual review

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | Quarterly / Annual |
| Systems | All |
| Required access | Global Reader plus relevant admin roles |
| Estimated time | 1 day per review |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Quarterly checklist
- [ ] Full DR test or restore of a critical workload (record RTO/RPO achieved)
- [ ] Review all privileged role assignments (Entra PIM, AD admin groups)
- [ ] Review Conditional Access policies (report-only results, exclusions, break-glass)
- [ ] Review Entra access reviews results for guests and privileged groups
- [ ] Review certificates and tokens expiring in 90 days (internal CA, SSL, Apple push, VPP/ABM, Autopilot connectors)
  ```powershell
  Get-ChildItem Cert:\LocalMachine\My | Where NotAfter -lt (Get-Date).AddDays(90) | Select Subject,NotAfter
  ```
- [ ] Refresh golden images and Autopilot profiles
- [ ] Review Intune baselines against latest Microsoft releases
- [ ] Vulnerability scan findings remediated or accepted
- [ ] Review GPO inventory and Intune policy overlaps

## Annual checklist
- [ ] BCP/DR plan update and tabletop exercise
- [ ] Rotate KRBTGT password twice (wait for replication and max ticket lifetime between rotations)
- [ ] Test break-glass accounts and their alerts
- [ ] Hardware lifecycle and OS end-of-support audit
- [ ] Licensing true-up and cost review (M365, Windows 365 right-sizing)
- [ ] Review AD functional levels and plan upgrades
- [ ] PKI health check (CA expiry, CRL publication)
- [ ] Update all runbooks and playbooks (owners confirm Last reviewed)
