# RB-006 User onboarding

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | New hire ticket |
| Systems | AD/Entra, M365, Intune |
| Required access | User Admin, Exchange Admin, Intune Admin |
| Estimated time | 30-45 min |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Prerequisites
- [ ] HR ticket with name, role, manager, start date, location, licenses, groups

## Procedure
1. Create account (on-prem AD synced, or cloud-only):
   ```powershell
   New-ADUser -Name '<Full Name>' -SamAccountName <sam> -UserPrincipalName <upn> -Path 'OU=Users,DC=...' -AccountPassword (Read-Host -AsSecureString) -Enabled $true -ChangePasswordAtLogon $true
   Start-ADSyncSyncCycle -PolicyType Delta
   ```
2. Set usage location; assign licenses (prefer group-based licensing).
3. Add to role groups (department, Teams, shared mailboxes, SharePoint).
4. Register authentication: issue Temporary Access Pass, user registers MFA/Windows Hello/passkey.
   ```powershell
   # Graph: create TAP
   New-MgUserAuthenticationTemporaryAccessPassMethod -UserId <upn> -LifetimeInMinutes 60 -IsUsableOnce $true
   ```
5. Assign device (Autopilot, see [RB-009](RB-009-autopilot-device-deploy.md)) with group tag.
6. Confirm mailbox, OneDrive, Teams, printers, VPN.
7. Send welcome pack via approved channel (never email passwords in plain text).

## Verification
- [ ] User signed in, MFA registered, device compliant
- [ ] Manager confirmed access

## Rollback
Disable account, remove licenses, delete after retention window.
