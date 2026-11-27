# PB-007 Mail delivery failure

| Field | Value |
|---|---|
| Owner | <security/ops lead> |
| Severity | Medium |
| Trigger | NDRs, delayed mail, missing messages, spoofing complaints |
| Incident lead | <ONCALL> |
| Last reviewed | YYYY-MM-DD |
| Last exercised | YYYY-MM-DD |

## 1. Triage
- Inbound, outbound, or both? One user, domain, or all? Read the NDR code (e.g. 5.1.1 bad address, 5.7.x policy/auth, 4.x.x temporary).

## 2. Investigate
```powershell
Get-MessageTrace -SenderAddress <addr> -StartDate (Get-Date).AddDays(-2) -EndDate (Get-Date) | Select Received,SenderAddress,RecipientAddress,Status
Get-MessageTraceDetail -MessageTraceId <id> -RecipientAddress <addr>
Resolve-DnsName <domain> -Type MX
Resolve-DnsName <domain> -Type TXT          # SPF
Resolve-DnsName selector1._domainkey.<domain> -Type CNAME   # DKIM
Resolve-DnsName _dmarc.<domain> -Type TXT   # DMARC
```
Check: quarantine, mail flow rules, connectors, mailbox full or over quota, recipient blocked sender, DNS changes, IP blocklists.

## 3. Fix by cause
| Cause | Fix |
|---|---|
| Missing/incorrect SPF/DKIM/DMARC | Correct DNS records; enable DKIM in Defender |
| In quarantine | Release and add allow only if legitimate; tune policies |
| Connector/transport rule | Fix or disable the rule; test with trace |
| Recipient side block | Ask recipient admin; check blocklist (delist) |
| Mailbox full | Increase quota or archive |

## 4. Close
Verify with a test message; document cause; add monitoring for DNS/SPF changes.
