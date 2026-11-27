# RB-009 Autopilot device deployment

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | New or reassigned device |
| Systems | Intune, Entra, Autopilot |
| Required access | Intune Admin |
| Estimated time | 20 min admin, 60 min device provisioning |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Prerequisites
- [ ] Device meets Windows 11 requirements (TPM 2.0, Secure Boot, supported CPU)
- [ ] Autopilot profile, ESP, dynamic group, and apps assigned to a group tag

## Procedure
1. **Register hardware hash** (OEM/partner, or manually):
   ```powershell
   Install-Script Get-WindowsAutopilotInfo
   Get-WindowsAutopilotInfo -Online -GroupTag <TAG>
   ```
2. Wait for registration (Intune > Devices > Enrollment > Windows Autopilot devices). Confirm profile status **Assigned**.
3. Confirm the device is in the dynamic group:
   `(device.devicePhysicalIDs -any (_ -contains "[OrderID]:<TAG>"))`
4. Hand device to user: connect to network, sign in with work account, complete ESP.
5. For reuse: Intune > Devices > select device > **Autopilot reset** or **Wipe**; reassign group tag if role changed.

## Troubleshooting
```powershell
dsregcmd /status
mdmdiagnosticstool.exe -area Autopilot;DeviceEnrollment;DeviceProvisioning -zip C:\Temp\mdm.zip
```
Logs: `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs`. See [PB-005](../playbooks/PB-005-intune-policy-not-applying.md).

## Verification
- [ ] Device shows compliant, BitLocker key escrowed, required apps installed
