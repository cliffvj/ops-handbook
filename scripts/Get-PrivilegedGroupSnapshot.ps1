#Requires -Version 7.2
#Requires -Modules ActiveDirectory
<#
.SYNOPSIS  Snapshot membership of privileged AD groups to CSV for week-over-week comparison.
#>
[CmdletBinding()]
param([string]$OutputPath = './output',
      [string[]]$Groups = @('Domain Admins', 'Enterprise Admins', 'Schema Admins', 'Administrators', 'Account Operators', 'Backup Operators'))
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
$rows = foreach ($g in $Groups) {
    Get-ADGroupMember -Identity $g -Recursive -ErrorAction SilentlyContinue |
        Select @{n = 'Group'; e = { $g } }, Name, SamAccountName, objectClass
}
$file = Join-Path $OutputPath ("PrivGroups_{0:yyyyMMdd}.csv" -f (Get-Date))
$rows | Export-Csv $file -NoTypeInformation
Write-Host "Saved $($rows.Count) rows to $file"
