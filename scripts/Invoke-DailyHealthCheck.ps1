#Requires -Version 7.2
<#
.SYNOPSIS  Daily server health check (disk, memory, services, recent errors).
.EXAMPLE   ./Invoke-DailyHealthCheck.ps1 -ComputerName SRV01,SRV02 -OutputPath ./output
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string[]]$ComputerName,
    [string]$OutputPath = './output',
    [int]$DiskWarnPercent = 15,
    [int]$MemWarnPercent = 10
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null

$results = $ComputerName | ForEach-Object -Parallel {
    $c = $_
    try {
        Invoke-Command -ComputerName $c -ErrorAction Stop -ScriptBlock {
            $os = Get-CimInstance Win32_OperatingSystem
            $memFree = [math]::Round($os.FreePhysicalMemory / $os.TotalVisibleMemorySize * 100, 1)
            $disks = Get-Volume | Where DriveType -eq 'Fixed' | Where DriveLetter | ForEach-Object {
                [pscustomobject]@{ Drive = $_.DriveLetter; PctFree = [math]::Round($_.SizeRemaining / $_.Size * 100, 1) }
            }
            $svc = Get-Service | Where { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' } | Select -ExpandProperty Name
            $err = (Get-WinEvent -FilterHashtable @{LogName = 'System', 'Application'; Level = 1, 2; StartTime = (Get-Date).AddDays(-1)} -ErrorAction SilentlyContinue | Measure-Object).Count
            [pscustomobject]@{
                Computer = $env:COMPUTERNAME; Uptime = [int]((Get-Date) - $os.LastBootUpTime).TotalDays
                MemFreePct = $memFree; Disks = ($disks | ForEach-Object { "$($_.Drive):$($_.PctFree)%" }) -join ' '
                MinDiskPct = ($disks | Measure-Object PctFree -Minimum).Minimum
                StoppedAutoServices = $svc -join ','; Errors24h = $err; Status = 'OK'
            }
        }
    } catch {
        [pscustomobject]@{ Computer = $c; Status = "UNREACHABLE: $($_.Exception.Message)" }
    }
} -ThrottleLimit 10

$results | ForEach-Object {
    $flag = @()
    if ($_.PSObject.Properties.Name -contains 'MinDiskPct') {
        if ($_.MinDiskPct -lt $DiskWarnPercent) { $flag += 'LOW DISK' }
        if ($_.MemFreePct -lt $MemWarnPercent) { $flag += 'LOW MEMORY' }
        if ($_.StoppedAutoServices) { $flag += 'SERVICES' }
    } else { $flag += 'UNREACHABLE' }
    $_ | Add-Member -NotePropertyName Flags -NotePropertyValue ($flag -join ';') -Force -PassThru
} | Tee-Object -Variable final | Format-Table -AutoSize

$file = Join-Path $OutputPath ("HealthCheck_{0:yyyyMMdd_HHmm}.csv" -f (Get-Date))
$final | Export-Csv $file -NoTypeInformation
Write-Host "Saved: $file"
