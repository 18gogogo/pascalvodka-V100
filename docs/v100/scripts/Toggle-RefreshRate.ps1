#Requires -Version 5.1
<#
.SYNOPSIS
    Switch the current display between 60 Hz and 120 Hz.

.DESCRIPTION
    Reads the current resolution and refresh rate, then applies the requested rate with
    ChangeDisplaySettings. The script refuses to change the mode while a known launcher
    process is running. Use -Test to check whether the mode is accepted without applying it.

.PARAMETER Target
    60 or 120. If omitted, the script toggles: 120 -> 60, otherwise -> 120.

.PARAMETER Test
    Ask Windows whether the mode is valid but do not change it.

.PARAMETER BlockProcess
    Process names that must not be running before a real change. Defaults to vodka and
    vodka-launcher. Add the title's process name if it differs.

.EXAMPLE
    .\Toggle-RefreshRate.ps1 -Target 60

.EXAMPLE
    .\Toggle-RefreshRate.ps1 -Target 120 -Test
#>
param(
    [ValidateSet(60, 120)]
    [int]$Target = 0,
    [switch]$Test,
    [string[]]$BlockProcess = @('vodka', 'vodka-launcher')
)

$ErrorActionPreference = 'Stop'

if (-not ('RefreshTool' -as [type])) {
    Add-Type @"
using System;
using System.Runtime.InteropServices;

public class RefreshTool {
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);

    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int ChangeDisplaySettings(ref DEVMODE dm, int flags);

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
        public int dmFields, dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
        public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels;
        public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
        public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
    }

    public static bool GetCurrent(out int w, out int h, out int hz) {
        DEVMODE dm = new DEVMODE();
        dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        bool ok = EnumDisplaySettings(null, -1, ref dm);
        w = dm.dmPelsWidth;
        h = dm.dmPelsHeight;
        hz = dm.dmDisplayFrequency;
        return ok;
    }

    public static int Apply(int w, int h, int hz, bool test) {
        DEVMODE dm = new DEVMODE();
        dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        dm.dmFields = 0x40000 | 0x80000 | 0x100000 | 0x400000;
        dm.dmBitsPerPel = 32;
        dm.dmPelsWidth = w;
        dm.dmPelsHeight = h;
        dm.dmDisplayFrequency = hz;
        return ChangeDisplaySettings(ref dm, test ? 2 : 1);
    }
}
"@
}

$w = 0; $h = 0; $hz = 0
if (-not [RefreshTool]::GetCurrent([ref]$w, [ref]$h, [ref]$hz)) {
    throw 'Cannot read the current display mode.'
}

if ($Target -eq 0) {
    $Target = if ($hz -ge 100) { 60 } else { 120 }
}

Write-Host ("Current : {0}x{1}@{2} Hz" -f $w, $h, $hz)
Write-Host ("Target  : {0}x{1}@{2} Hz" -f $w, $h, $Target)

if (-not $Test -and $BlockProcess.Count -gt 0) {
    $running = Get-Process -Name $BlockProcess -ErrorAction SilentlyContinue
    if ($running) {
        Write-Warning 'A launcher or game process is still running. Close it before changing the refresh rate.'
        $running | Select-Object Name, Id | Format-Table -AutoSize | Out-Host
        exit 1
    }
}

$rc = [RefreshTool]::Apply($w, $h, $Target, $Test.IsPresent)
$names = @{
    0  = 'DISP_CHANGE_SUCCESSFUL'
    1  = 'DISP_CHANGE_RESTART'
    -1 = 'DISP_CHANGE_FAILED'
    -2 = 'DISP_CHANGE_BADMODE'
    -3 = 'DISP_CHANGE_NOTUPDATED'
    -4 = 'DISP_CHANGE_BADFLAGS'
    -5 = 'DISP_CHANGE_BADPARAM'
    -6 = 'DISP_CHANGE_BADDUALVIEW'
}
$name = $names[[int]$rc]
if (-not $name) { $name = "code $rc" }

if ($Test) {
    Write-Host ("Test    : {0}" -f $name)
    exit $(if ($rc -eq 0) { 0 } else { 1 })
}

if ($rc -ne 0) {
    Write-Host ("Result  : {0}" -f $name)
    exit 1
}

Start-Sleep -Milliseconds 800
$w2 = 0; $h2 = 0; $hz2 = 0
[void][RefreshTool]::GetCurrent([ref]$w2, [ref]$h2, [ref]$hz2)
Write-Host ("Result  : {0}x{1}@{2} Hz  ({3})" -f $w2, $h2, $hz2, $name)

if ($hz2 -ne $Target) {
    Write-Warning "Requested $Target Hz but the display is now $hz2 Hz."
    exit 1
}

exit 0
