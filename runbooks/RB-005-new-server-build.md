# RB-005 New Windows Server build

| Field | Value |
|---|---|
| Owner | <team/person> |
| Cadence / Trigger | On request / change ticket |
| Systems | Windows Server 2022/2025 |
| Required access | Server Admin, domain join rights |
| Estimated time | 1-2 hours |
| Last reviewed | YYYY-MM-DD |
| Review cycle | 6 months |

## Prerequisites
- [ ] Approved change ticket, name, IP, role, owner, backup tier
- [ ] DNS record plan and firewall rules

## Procedure
1. Deploy from template or ISO (prefer **Server Core** for infrastructure roles).
2. Base config (`sconfig` or PowerShell):
   ```powershell
   Rename-Computer -NewName <SRV> -Restart
   New-NetIPAddress -InterfaceAlias Ethernet -IPAddress <IP> -PrefixLength 24 -DefaultGateway <GW>
   Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses <DNS1>,<DNS2>
   Set-TimeZone -Id '<TimeZone>'
   ```
3. Join domain into the correct OU:
   ```powershell
   Add-Computer -DomainName <DOMAIN> -OUPath 'OU=Servers,DC=...' -Credential (Get-Credential) -Restart
   ```
4. Install roles:
   ```powershell
   Install-WindowsFeature <Feature> -IncludeManagementTools
   ```
5. Apply baseline GPO/security baseline; enable Windows Firewall; disable SMBv1; enable Credential Guard where supported.
   ```powershell
   Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
   ```
6. Configure Windows LAPS or unique local admin, remove unneeded local admins.
7. Patch fully and reboot.
8. Onboard: monitoring agent, Defender for Endpoint/Server, backup, Azure Arc if used.
9. Update CMDB/inventory and document the build.

## Verification
- [ ] `Get-WindowsFeature | Where Installed` matches the design
- [ ] Appears in monitoring and backup, last backup successful
- [ ] Vulnerability scan clean
- [ ] Ticket closed with build notes

## Rollback
Delete VM/computer object and DNS records; free IP.
