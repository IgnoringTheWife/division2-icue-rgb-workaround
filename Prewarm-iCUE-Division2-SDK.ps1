# Diagnostic experiment: warm Windows file cache for Corsair Game SDK effects.
# READ-ONLY: no files, settings, services, permissions or profiles are modified.
# Use with iCUE open and The Division 2 closed, then launch the game immediately.
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:ProgramData 'Corsair\CUE5\GameSdkEffects'
$folders = @('Common', 'TheDivision2')
$paths = [System.Collections.Generic.List[string]]::new()
foreach ($name in $folders) {
    $folder = Join-Path $root $name
    if (-not (Test-Path -LiteralPath $folder -PathType Container)) {
        Write-Host "Missing SDK folder: $folder" -ForegroundColor Red
        exit 1
    }
    Get-ChildItem -LiteralPath $folder -File -ErrorAction Stop |
        Where-Object { $_.Extension -in @('.cueprofile', '.cfg') } |
        ForEach-Object { $paths.Add($_.FullName) }
}
if ($paths.Count -eq 0) { Write-Host 'No SDK effect files found.'; exit 1 }
Write-Host "SDK effect/config files found: $($paths.Count)"
foreach ($pass in 1..2) {
    $watch = [System.Diagnostics.Stopwatch]::StartNew()
    [long]$bytes = 0
    $failures = 0
    foreach ($path in $paths) {
        try {
            $stream = [System.IO.File]::Open($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
            try {
                $buf = New-Object byte[] (65536)
                while (($count = $stream.Read($buf, 0, $buf.Length)) -gt 0) { $bytes += $count }
            } finally { $stream.Dispose() }
        } catch {
            $failures++
            Write-Host "Could not read: $path ($($_.Exception.Message))" -ForegroundColor Yellow
        }
    }
    $watch.Stop()
    Write-Host ("Read pass {0}: {1} files, {2:N1} MB, {3:N2} seconds, {4} errors" -f $pass, $paths.Count, ($bytes/1MB), $watch.Elapsed.TotalSeconds, $failures)
}
Write-Host ''
Write-Host 'Read-only prewarming finished. Launch The Division 2 now and observe whether game RGB connects on the FIRST launch.' -ForegroundColor Cyan
Write-Host 'If it succeeds, repeat on another cold start to see if the result is reproducible.'
