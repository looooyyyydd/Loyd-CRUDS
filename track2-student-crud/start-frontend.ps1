$ErrorActionPreference = "Stop"

$runFront = Join-Path $PSScriptRoot "scripts\run-frontend.ps1"
if (-not (Test-Path $runFront)) {
    Write-Error "Not found: $runFront"
    exit 1
}

# Launch frontend launcher in a new PowerShell window and keep it open on errors
Start-Process powershell -ArgumentList @('-NoLogo','-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-File', $runFront) -WindowStyle Normal
