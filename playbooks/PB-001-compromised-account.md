# PB-001 Compromised user account

| Field | Value |
|---|---|
| Owner | <security/ops lead> |
| Severity | High |
| Trigger | Impossible travel, risky sign-in, unexpected MFA prompts, user report, suspicious inbox rules |
| Incident lead | <ONCALL> |
| Last reviewed | YYYY-MM-DD |
| Last exercised | YYYY-MM-DD |

## 1. Detect and triage
- Confirm in Entra sign-in logs and Defender alerts. Is the user privileged? **If yes, escalate to Critical.**

## 2. Contain (first 15 minutes)
```powershell
Connect-MgGraph -Scopes User.ReadWrite.All,UserAuthenticationMethod.ReadWrite.All
Update-MgUser -UserId <upn> -AccountEnabled:$false
Revoke-MgUserSignInSession -UserId <upn>
```
- Reset password (on-prem: `Set-ADAccountPassword`, then sync).
- Remove all MFA methods the attacker may have added; re-register under supervision.
- Isolate user's device in Defender for Endpoint if malware suspected.

## 3. Investigate
```powershell
Get-InboxRule -Mailbox <upn> | fl Name,ForwardTo,ForwardAsAttachmentTo,RedirectTo,DeleteMessage
Get-Mailbox <upn> | fl ForwardingAddress,ForwardingSmtpAddress
Get-MgUserAppRoleAssignment -UserId <upn>
Get-MgOauth2PermissionGrant -Filter "principalId eq '<userObjectId>'"
```
- Review sign-in logs (IP, app, user agent), audit logs, mailbox audit, sent items and OAuth consents.
- Did the attacker send phishing internally or access sensitive data? Check Purview audit.

## 4. Eradicate and recover
- Remove malicious inbox rules, forwarding, and OAuth grants; remove unknown registered devices.
- Re-enable account with new credentials; require passkey/FIDO2 where possible.
- Search and purge malicious emails (Defender Threat Explorer or content search).

## 5. Communicate
| Audience | When | Owner |
|---|---|---|
| Manager and user | After containment | Service desk |
| Security and management | If privileged or data accessed | Incident lead |
| Legal/privacy | If personal data exposed | Incident lead |

## 6. Post-incident
Root cause (phish, password reuse, MFA fatigue), fix gaps (CA policy, authentication strengths, awareness), document timeline.
