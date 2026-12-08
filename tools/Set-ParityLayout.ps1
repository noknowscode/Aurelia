<#
.SYNOPSIS
    Arranges the visual-parity-loop workspace: terminal and target design stacked on the
    left, the running Uno app flush right.

.DESCRIPTION
    Sizes the app by its CLIENT area, not its window frame. Every parity screenshot from
    uno_app_get_screenshot captures the client area, so pinning the client to a known size
    is what makes captures comparable to the design across the whole run.

    Default client size is 1152x768 - exactly 0.75x the 1536x1024 target design, so a
    screenshot scales to the design by a clean 4/3 with no awkward resampling.

    Run this ONCE after the app launches, then leave the window alone. Resizing mid-loop
    changes every subsequent screenshot's dimensions and makes the agent chase a moving
    target.

.PARAMETER AppTitle
    Substring matched against window titles to find the running Uno app.

.PARAMETER DesignTitle
    Substring matched to find the image viewer showing the target design.

.PARAMETER TerminalProcess
    Process names to search for the terminal window, in priority order.

.PARAMETER ClientWidth / ClientHeight
    Desired app CLIENT area in pixels.

.PARAMETER List
    Print every visible top-level window and exit. Use this when a match fails.

.EXAMPLE
    .\Set-ParityLayout.ps1
    .\Set-ParityLayout.ps1 -List
    .\Set-ParityLayout.ps1 -ClientWidth 1024 -ClientHeight 683
#>
[CmdletBinding()]
param(
    [string]   $AppTitle        = 'Aurelia',
    [string]   $DesignTitle     = '01-target-design',
    [string[]] $TerminalProcess = @('WindowsTerminal', 'pwsh', 'powershell', 'Code'),
    [int]      $ClientWidth     = 1152,
    [int]      $ClientHeight    = 768,
    [switch]   $List
)

$ErrorActionPreference = 'Stop'

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class ParityWin32
{
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left, Top, Right, Bottom; }

    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr after,
        int x, int y, int cx, int cy, uint flags);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT r);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool GetClientRect(IntPtr hWnd, out RECT r);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int cmd);

    [DllImport("user32.dll")]
    public static extern bool IsIconic(IntPtr hWnd);
}
'@

$SWP_NOZORDER   = 0x0004
$SWP_NOACTIVATE = 0x0010
$SW_RESTORE     = 9

function Get-Windows {
    Get-Process |
        Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle } |
        Select-Object Id, ProcessName, MainWindowTitle, MainWindowHandle
}

if ($List) {
    Get-Windows | Sort-Object ProcessName | Format-Table -AutoSize
    return
}

$windows = Get-Windows

# --- resolve the three windows -------------------------------------------------
$app = $windows | Where-Object { $_.MainWindowTitle -like "*$AppTitle*" } | Select-Object -First 1
$design = $windows | Where-Object { $_.MainWindowTitle -like "*$DesignTitle*" } | Select-Object -First 1

$terminal = $null
foreach ($name in $TerminalProcess) {
    $terminal = $windows | Where-Object { $_.ProcessName -eq $name } | Select-Object -First 1
    if ($terminal) { break }
}

$missing = @()
if (-not $app)      { $missing += "app (title like '*$AppTitle*')" }
if (-not $design)   { $missing += "design viewer (title like '*$DesignTitle*')" }
if (-not $terminal) { $missing += "terminal (process: $($TerminalProcess -join ', '))" }

if ($missing) {
    Write-Warning "Could not find: $($missing -join '; ')"
    Write-Host "Run with -List to see every visible window, then pass the right title." -ForegroundColor Yellow
}

Add-Type -AssemblyName System.Windows.Forms
$work = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea

function Set-ClientSize {
    param([IntPtr] $Handle, [int] $X, [int] $Y, [int] $W, [int] $H)

    if ([ParityWin32]::IsIconic($Handle)) {
        [void][ParityWin32]::ShowWindow($Handle, $SW_RESTORE)
        Start-Sleep -Milliseconds 120
    }

    # Measure the frame's non-client padding, then size so CLIENT lands on W x H.
    $frame  = New-Object ParityWin32+RECT
    $client = New-Object ParityWin32+RECT
    [void][ParityWin32]::GetWindowRect($Handle, [ref] $frame)
    [void][ParityWin32]::GetClientRect($Handle, [ref] $client)

    $padW = ($frame.Right - $frame.Left) - ($client.Right - $client.Left)
    $padH = ($frame.Bottom - $frame.Top) - ($client.Bottom - $client.Top)

    $flags = $SWP_NOZORDER -bor $SWP_NOACTIVATE
    [void][ParityWin32]::SetWindowPos($Handle, [IntPtr]::Zero,
        $X, $Y, ($W + $padW), ($H + $padH), $flags)

    [pscustomobject]@{ FrameWidth = $W + $padW; FrameHeight = $H + $padH }
}

function Set-Frame {
    param([IntPtr] $Handle, [int] $X, [int] $Y, [int] $W, [int] $H)

    if ([ParityWin32]::IsIconic($Handle)) {
        [void][ParityWin32]::ShowWindow($Handle, $SW_RESTORE)
        Start-Sleep -Milliseconds 120
    }
    $flags = $SWP_NOZORDER -bor $SWP_NOACTIVATE
    [void][ParityWin32]::SetWindowPos($Handle, [IntPtr]::Zero, $X, $Y, $W, $H, $flags)
}

# --- right column: the app, flush to the right edge ----------------------------
$leftWidth = [int]($work.Width * 0.4)   # fallback if the app is missing

if ($app) {
    $size = Set-ClientSize -Handle $app.MainWindowHandle `
                           -X 0 -Y $work.Top -W $ClientWidth -H $ClientHeight

    $appX = $work.Right - $size.FrameWidth
    Set-Frame -Handle $app.MainWindowHandle `
              -X $appX -Y $work.Top -W $size.FrameWidth -H $size.FrameHeight

    $leftWidth = $appX
    Write-Host ("app       {0,4} x {1,-4} client  ->  frame {2} x {3} at x={4}" -f `
        $ClientWidth, $ClientHeight, $size.FrameWidth, $size.FrameHeight, $appX) -ForegroundColor Green
}

# --- left column: terminal on top, design underneath ---------------------------
# The design is 3:2, so its pane gets the height it needs and the terminal takes the rest.
$designHeight = [int]([math]::Round($leftWidth / 1.5)) + 88   # + viewer chrome
if ($designHeight -gt [int]($work.Height * 0.6)) {
    $designHeight = [int]($work.Height * 0.6)
}
$terminalHeight = $work.Height - $designHeight

if ($terminal) {
    Set-Frame -Handle $terminal.MainWindowHandle `
              -X 0 -Y $work.Top -W $leftWidth -H $terminalHeight
    Write-Host ("terminal  {0,4} x {1,-4} at 0,{2}   [{3}]" -f `
        $leftWidth, $terminalHeight, $work.Top, $terminal.ProcessName) -ForegroundColor Green
}

if ($design) {
    Set-Frame -Handle $design.MainWindowHandle `
              -X 0 -Y ($work.Top + $terminalHeight) -W $leftWidth -H $designHeight
    Write-Host ("design    {0,4} x {1,-4} at 0,{2}   [{3}]" -f `
        $leftWidth, $designHeight, ($work.Top + $terminalHeight), $design.ProcessName) -ForegroundColor Green
}

Write-Host ""
Write-Host "Layout set. Do not resize the app window for the rest of the run -" -ForegroundColor Cyan
Write-Host "every uno_app_get_screenshot after this point should be $ClientWidth x $ClientHeight." -ForegroundColor Cyan
