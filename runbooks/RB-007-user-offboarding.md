# RB-007 User offboarding

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | Termination/transfer ticket |
| Systems | AD/Entra, Exchange, OneDrive, Intune |
| Required access | User Admin, Exchange Admin, Intune Admin |
| Estimated time | 30-60 min |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Prerequisites
- [ ] HR confirmation, effective time, data owner/manager, legal hold status

## Procedure
1. **Disable and revoke** (at the effective time):
   ```powershell
   ./scripts/Offboard-User.ps1 -UserPrincipalName <upn> -WhatIf
   ./scripts/Offboard-User.ps1 -UserPrincipalName <upn>
   ```
   The script disables sign-in, revokes sessions, removes licensed groups and logs actions.
2. Reset password and remove MFA methods if not done by script.
3. Mailbox: convert to shared (if retained) or place on hold; set auto-reply and delegate access.
   ```powershell
   Set-Mailbox <upn> -Type Shared
   ```
4. OneDrive: grant manager access; retain 30 to 90 days per policy.
5. Devices: retire or wipe in Intune; collect hardware; BitLocker keys retained until reimage.
6. Remove from groups, Teams, distribution lists; reassign ownerships (groups, flows, apps).
7. After retention: remove licenses, delete account, archive ticket.

## Verification
- [ ] `Get-MgUser -UserId <upn> -Property AccountEnabled` returns False
- [ ] No active sign-ins in the last hour
- [ ] Ticket documents data handover
