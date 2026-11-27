# RB-008 Account lockout and password reset

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | Service desk request |
| Systems | AD, Entra |
| Required access | Helpdesk Admin (scoped), Account Operator |
| Estimated time | 5-10 min |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Procedure
1. **Verify identity** per policy (callback, manager approval, or ID check). No exceptions for high-privilege accounts.
2. Find lockout source:
   ```powershell
   Search-ADAccount -LockedOut | Select Name,SamAccountName
   Get-WinEvent -ComputerName <PDC> -FilterHashtable @{LogName='Security';Id=4740} -MaxEvents 5 | Select TimeCreated,@{n='Caller';e={$_.Properties[1].Value}}
   ```
3. Unlock:
   ```powershell
   Unlock-ADAccount -Identity <sam>
   ```
4. Reset if needed:
   ```powershell
   Set-ADAccountPassword <sam> -Reset -NewPassword (Read-Host -AsSecureString)
   Set-ADUser <sam> -ChangePasswordAtLogon $true
   ```
5. Fix the root cause: stale saved credentials, mapped drives, mobile mail profiles, scheduled tasks or services using old password.
6. Cloud-only user: Entra > Users > Reset password, or `Update-MgUser`.
7. If repeated lockouts from unknown IPs, treat as attack and start [PB-001](../playbooks/PB-001-compromised-account.md).

## Verification
- [ ] User can sign in; lockouts stop for 30 min
