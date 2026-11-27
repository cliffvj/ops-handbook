# PB-004 AD replication failure

| Field | Value |
|---|---|
| Owner | <security/ops lead> |
| Severity | Medium |
| Trigger | repadmin failures, Event IDs 1311/1388/1988/2042, stale objects |
| Incident lead | <ONCALL> |
| Last reviewed | YYYY-MM-DD |
| Last exercised | YYYY-MM-DD |

## 1. Detect
```powershell
repadmin /replsummary
repadmin /showrepl * /csv | ConvertFrom-Csv | Where {$_.'Number of Failures' -gt 0}
dcdiag /test:replications /v
```

## 2. Common causes and fixes
| Cause | Check | Fix |
|---|---|---|
| DNS (SRV, stale records) | `dcdiag /test:dns`, `nslookup` | Fix DNS records; ensure DCs point to partners |
| Time skew > 5 min | `w32tm /monitor` | Correct PDC emulator time source |
| Firewall/ports | `Test-NetConnection <DC> -Port 135,389,445` | Open RPC, LDAP, SMB, dynamic RPC |
| Lingering objects / tombstone | Event 1388/1988 | `repadmin /removelingeringobjects`, strict replication |
| USN rollback | Event 2095 | Demote and rebuild the DC |
| SYSVOL (DFSR) | `dfsrdiag`, event 4012 | Authoritative/non-authoritative DFSR sync |
| Network/site links | AD Sites and Services | Fix subnets and site links |

## 3. Force replication after fix
```powershell
repadmin /syncall /AdeP
```

## 4. Verify and close
- [ ] `repadmin /replsummary` shows zero failures
- [ ] Document root cause; add monitoring alert
