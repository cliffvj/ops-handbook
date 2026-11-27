# PB-002 Suspected ransomware

| Field | Value |
|---|---|
| Owner | <security/ops lead> |
| Severity | Critical |
| Trigger | Mass file renames, encryption notes, EDR ransomware alert, backup deletion attempts |
| Incident lead | <ONCALL> |
| Last reviewed | YYYY-MM-DD |
| Last exercised | YYYY-MM-DD |

## 1. Detect and triage
- Declare incident. Assign incident lead, scribe, communications lead. Start a timeline log.

## 2. Contain (do not wait)
- **Isolate** affected hosts via Defender for Endpoint or disconnect network. **Do not power off** if forensic memory capture is wanted (decision for incident lead).
- Disable affected accounts and service accounts; block known IOCs at firewall/DNS.
- Protect backups: isolate backup infrastructure, confirm immutable copies are intact.
- Consider disabling VPN and inter-site links; shut down file shares if spreading.
- If AD compromise suspected: assume domain admin compromise; see Eradicate.

## 3. Investigate
- Identify patient zero, entry vector (phish, RDP, vulnerability), lateral movement, data exfiltration.
- Collect logs: EDR timeline, Security events (4624/4648/4672/4688/7045), firewall, proxy, Entra sign-ins.
- Engage incident response partner, cyber insurer, and legal per policy.

## 4. Eradicate and recover
1. Rebuild, do not clean: reimage endpoints and servers from known-good media.
2. Restore data from clean, verified backups (check backup date predates compromise).
3. If AD compromised: rotate KRBTGT twice, reset all privileged and service account passwords, rebuild or verify DCs, review GPOs, scheduled tasks, and persistence.
4. Patch the entry vector; enforce MFA and tiered admin model.
5. Bring services back in priority order with monitoring.

## 5. Communicate
| Audience | When | Owner |
|---|---|---|
| Executives | Within 1 hour | Incident lead |
| Staff | After containment scope known | Comms lead |
| Regulators/customers | Per legal obligations and deadlines | Legal |
| Law enforcement | As advised | Legal |

## 6. Post-incident
Full report, lessons learned, control improvements, tabletop update within 30 days.
