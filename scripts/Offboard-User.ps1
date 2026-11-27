#Requires -Version 7.2
#Requires -Modules Microsoft.Graph.Users, Microsoft.Graph.Users.Actions, Microsoft.Graph.Groups
<#
.SYNOPSIS  Offboard a user: disable sign-in, revoke sessions, remove group memberships, log actions.
.NOTES     Always run with -WhatIf first. Mailbox, OneDrive and device steps are manual (see RB-007).
           On-prem synced users must be disabled in AD; Graph cannot change synced account state.
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)][string]$UserPrincipalName,
    [string]$LogPath = './output'
)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $LogPath -Force | Out-Null
$log = Join-Path $LogPath ("Offboard_{0}_{1:yyyyMMdd_HHmm}.log" -f ($UserPrincipalName -replace '@.*'), (Get-Date))
Start-Transcript -Path $log | Out-Null
try {
    Connect-MgGraph -Scopes 'User.ReadWrite.All', 'Group.ReadWrite.All' -NoWelcome
    $user = Get-MgUser -UserId $UserPrincipalName -Property Id, DisplayName, OnPremisesSyncEnabled
    if ($user.OnPremisesSyncEnabled) { Write-Warning 'User is synced from AD: disable in AD (Disable-ADAccount) and sync.' }

    if ($PSCmdlet.ShouldProcess($UserPrincipalName, 'Disable sign-in')) {
        if (-not $user.OnPremisesSyncEnabled) { Update-MgUser -UserId $user.Id -AccountEnabled:$false }
    }
    if ($PSCmdlet.ShouldProcess($UserPrincipalName, 'Revoke sign-in sessions')) {
        Revoke-MgUserSignInSession -UserId $user.Id | Out-Null
    }
    $groups = Get-MgUserMemberOf -UserId $user.Id -All | Where { $_.AdditionalProperties.'@odata.type' -eq '#microsoft.graph.group' }
    foreach ($g in $groups) {
        $name = $g.AdditionalProperties.displayName
        $dyn  = $g.AdditionalProperties.groupTypes -contains 'DynamicMembership'
        if ($dyn) { Write-Host "Skip dynamic group: $name"; continue }
        if ($PSCmdlet.ShouldProcess($name, "Remove $UserPrincipalName")) {
            try { Remove-MgGroupMemberByRef -GroupId $g.Id -DirectoryObjectId $user.Id } catch { Write-Warning "Could not remove from ${name}: $($_.Exception.Message)" }
        }
    }
    Write-Host "Done. Complete manual steps in RB-007 (mailbox, OneDrive, devices, licenses). Log: $log"
}
finally { Stop-Transcript | Out-Null }
