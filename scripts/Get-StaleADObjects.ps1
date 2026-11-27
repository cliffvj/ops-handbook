#Requires -Version 7.2
#Requires -Modules ActiveDirectory
<#
.SYNOPSIS  Report enabled users and computers inactive for N days (read-only).
#>
[CmdletBinding()]
param([int]$DaysInactive = 90, [string]$OutputPath = './output')
$cutoff = (Get-Date).AddDays(-$DaysInactive)
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null

$users = Get-ADUser -Filter 'Enabled -eq $true' -Properties LastLogonDate, PasswordLastSet |
    Where { $_.LastLogonDate -lt $cutoff } |
    Select Name, SamAccountName, LastLogonDate, PasswordLastSet, DistinguishedName
$computers = Get-ADComputer -Filter 'Enabled -eq $true' -Properties LastLogonDate, OperatingSystem |
    Where { $_.LastLogonDate -lt $cutoff } |
    Select Name, OperatingSystem, LastLogonDate, DistinguishedName

$stamp = Get-Date -Format yyyyMMdd
$users     | Export-Csv (Join-Path $OutputPath "StaleUsers_$stamp.csv") -NoTypeInformation
$computers | Export-Csv (Join-Path $OutputPath "StaleComputers_$stamp.csv") -NoTypeInformation
"{0} stale users, {1} stale computers written to {2}" -f $users.Count, $computers.Count, $OutputPath
