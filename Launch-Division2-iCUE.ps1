# The Division 2 + Corsair iCUE one-click launcher
# Purpose: run the user's tested, READ-ONLY Corsair Game SDK prewarm, then
# launch the game through Ubisoft Connect. Does not modify iCUE, the game,
# device settings, security software, Windows services, or game files.
# Run using the adjacent Launch-Division2-iCUE.cmd (no admin required).

$ErrorActionPreference = 'Stop'

function Stop-Launcher([string] $Message) {
    Write-Host "" 
    Write-Host "Cannot launch: $Message" -ForegroundColor Red
    exit 1
}

Write-Host "The Division 2 / iCUE one-click launcher" -ForegroundColor Cyan
Write-Host "======================================="

# Don't send a second launch request if Ubisoft still considers the game running.
$gameProcesses = @('TheDivision2', 'TheDivision2_BE', 'TheDivision2_EAC')
$runningGame = Get-Process -Name $gameProcesses -ErrorAction SilentlyContinue | Select-Object -First 1
if ($runningGame) {
    Stop-Launcher "a Division 2 process ($($runningGame.ProcessName), PID $($runningGame.Id)) is already running. Exit the game or end a stuck process in Task Manager before trying again."
}

# iCUE must be available before files are read and the SDK client starts.
if (-not (Get-Process -Name 'iCUE' -ErrorAction SilentlyContinue)) {
    Stop-Launcher 'iCUE is not running. Start iCUE, wait until your normal lighting profile appears, then double-click the launcher again.'
}

# Use the exact prewarm script previously tested successfully on this PC.
$prewarmScript = Join-Path $PSScriptRoot 'Prewarm-iCUE-Division2-SDK.ps1'
if (-not (Test-Path -LiteralPath $prewarmScript -PathType Leaf)) {
    Stop-Launcher "the accompanying prewarming script is missing: $prewarmScript"
}

# Optional: a copy of the user's *original*, known-working game shortcut
# takes precedence, e.g. on installations launched via Steam/Epic instead.
$originalShortcut = Join-Path $PSScriptRoot 'Division2-original.lnk'
$useOriginalShortcut = Test-Path -LiteralPath $originalShortcut -PathType Leaf
$ubisoftUri = 'uplay://launch/4932/0'

if (-not $useOriginalShortcut -and -not (Test-Path 'Registry::HKEY_CLASSES_ROOT\uplay')) {
    Stop-Launcher 'Windows has no registered uplay:// protocol handler. Open Ubisoft Connect and sign in, or copy the original game shortcut into this folder as Division2-original.lnk.'
}

Write-Host ''
Write-Host '[1/2] Prewarming the iCUE Game SDK effect files...' -ForegroundColor Yellow
$windowsPowerShell = Join-Path $PSHOME 'powershell.exe'
& $windowsPowerShell -NoProfile -ExecutionPolicy Bypass -File $prewarmScript
$prewarmExitCode = $LASTEXITCODE
if ($prewarmExitCode -ne 0) {
    Stop-Launcher "prewarming failed (exit code $prewarmExitCode); the game was not launched."
}

Write-Host ''
Write-Host '[2/2] Launching The Division 2...' -ForegroundColor Yellow
try {
    if ($useOriginalShortcut) {
        # Keep the store/launcher chosen by the user's own Ubisoft/game shortcut.
        $launchInfo = New-Object System.Diagnostics.ProcessStartInfo
        $launchInfo.FileName = $originalShortcut
        $launchInfo.UseShellExecute = $true
        [void][System.Diagnostics.Process]::Start($launchInfo)
        Write-Host 'Launched your original Division 2 shortcut.' -ForegroundColor Green
    } else {
        # Windows hands this URI to Ubisoft Connect; no direct exe/anti-cheat bypass.
        $launchInfo = New-Object System.Diagnostics.ProcessStartInfo
        $launchInfo.FileName = $ubisoftUri
        $launchInfo.UseShellExecute = $true
        [void][System.Diagnostics.Process]::Start($launchInfo)
        Write-Host 'Launch request handed to Ubisoft Connect.' -ForegroundColor Green
    }
    Write-Host 'Watch for your Division 2 RGB lighting profile to activate.'
} catch {
    Stop-Launcher "Windows couldn't open the game launch link: $($_.Exception.Message)"
}
