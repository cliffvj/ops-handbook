#Requires -Version 7.2
#Requires -Modules Microsoft.Graph.DeviceManagement
<#
.SYNOPSIS  List non-compliant Intune devices via Microsoft Graph (read-only).
#>
[CmdletBinding()]
param([string]$OutputPath = './output')
Connect-MgGraph -Scopes 'DeviceManagementManagedDevices.Read.All' -NoWelcome
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
$devices = Get-MgDeviceManagementManagedDevice -Filter "complianceState eq 'noncompliant'" -All |
    Select DeviceName, UserPrincipalName, OperatingSystem, OsVersion, LastSyncDateTime
$file = Join-Path $OutputPath ("Noncompliant_{0:yyyyMMdd}.csv" -f (Get-Date))
$devices | Export-Csv $file -NoTypeInformation
$devices | Sort LastSyncDateTime | Format-Table -AutoSize
Write-Host "$($devices.Count) non-compliant devices. Saved: $file"
