# PB-005 Intune policy or app not applying

| Field | Value |
|---|---|
| Owner | <security/ops lead> |
| Severity | Low/Medium |
| Trigger | Device non-compliant, app install failure, policy shows Pending/Error/Conflict |
| Incident lead | <ONCALL> |
| Last reviewed | YYYY-MM-DD |
| Last exercised | YYYY-MM-DD |

## 1. Triage questions
1. Is the device enrolled and checking in? (Last check-in time)
2. Is the user/device in the assigned group or matching the filter?
3. Is there a conflict from GPO, another profile, or a security baseline?

## 2. Steps
1. Intune > Devices > device > **Device configuration / Apps** for per-setting status.
2. Force sync (Company Portal, Settings > Accounts > Access work or school > Info > Sync) or remotely:
   ```powershell
   Sync-MgDeviceManagementManagedDevice -ManagedDeviceId <id>
   ```
3. Client diagnostics:
   ```powershell
   dsregcmd /status
   Get-WinEvent -LogName 'Microsoft-Windows-DeviceManagement-Enterprise-Diagnostics-Provider/Admin' -MaxEvents 50
   ```
   IME logs: `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs`
4. Win32 app failing: check detection rule, install command, return codes, requirement rules, dependencies, and run package manually as SYSTEM (`psexec -s -i`).
5. Compliance failing: review the failing setting; fix device (BitLocker, TPM, OS version, Defender) or policy.
6. Policy conflict: use Settings catalog, remove overlapping profile, or set GPO vs MDM priority (`MDMWinsOverGP`).
7. Last resort: re-enroll or reset device (data impact; user consent).

## 3. Close
Record cause in knowledge base and, if a policy bug, fix via pull request in the config repo.
