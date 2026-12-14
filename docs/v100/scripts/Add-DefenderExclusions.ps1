#Requires -Version 5.1
<#
.SYNOPSIS
    Add or remove Windows Defender path exclusions for the package and cache folders.

.DESCRIPTION
    Requires an elevated PowerShell window. Each path must exist. The script checks for
    duplicates and can remove the same paths again. Keep real-time protection on; exclude
    only the folders you actually use.

.PARAMETER Path
    One or more folders to exclude.

.PARAMETER Remove
    Remove the exclusions instead of adding them.

.EXAMPLE
    .\Add-DefenderExclusions.ps1 -Path 'X:\Game','X:\Game\vodka-cache'

.EXAMPLE
    .\Add-DefenderExclusions.ps1 -Path 'X:\Game','X:\Game\vodka-cache' -Remove
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string[]]$Path,
    [switch]$Remove
)

$ErrorActionPreference = 'Stop'

function Test-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($id)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-Admin)) {
    throw 'This script must be run as administrator. Open PowerShell with "Run as administrator" and try again.'
}

$resolved = @()
foreach ($item in $Path) {
    if ([string]::IsNullOrWhiteSpace($item)) {
        throw 'Empty path.'
    }
    $full = [System.IO.Path]::GetFullPath($item).TrimEnd('\')
    if (-not (Test-Path -LiteralPath $full)) {
        throw "Path not found: $full"
    }
    $resolved += $full
}
$resolved = @($resolved | Select-Object -Unique)

try {
    $existing = @((Get-MpPreference).ExclusionPath)
} catch {
    throw "Cannot read Windows Defender preferences: $($_.Exception.Message)"
}

foreach ($item in $resolved) {
    $isPresent = $existing -contains $item

    if ($Remove) {
        if (-not $isPresent) {
            Write-Host "Not present: $item"
            continue
        }
        if ($PSCmdlet.ShouldProcess($item, 'Remove Defender exclusion')) {
            Remove-MpPreference -ExclusionPath $item
            Write-Host "Removed: $item" -ForegroundColor Green
        }
    } else {
        if ($isPresent) {
            Write-Host "Already excluded: $item" -ForegroundColor DarkGray
            continue
        }
        if ($PSCmdlet.ShouldProcess($item, 'Add Defender exclusion')) {
            Add-MpPreference -ExclusionPath $item
            Write-Host "Added: $item" -ForegroundColor Green
        }
    }
}

Write-Host ''
Write-Host 'Current exclusions:'
Get-MpPreference | Select-Object -ExpandProperty ExclusionPath
