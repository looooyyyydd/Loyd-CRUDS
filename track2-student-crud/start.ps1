$ErrorActionPreference = "Stop"

$runAll = Join-Path $PSScriptRoot "scripts\run-all.ps1"
if (-not (Test-Path $runAll)) {
    Write-Error "Not found: $runAll"
    exit 1
}

# Launch the launcher in a new PowerShell window and keep it open on errors
Start-Process powershell -ArgumentList @('-NoLogo','-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-File', $runAll) -WindowStyle Normal
