$ErrorActionPreference = "Stop"

$runBack = Join-Path $PSScriptRoot "scripts\run-backend.ps1"
if (-not (Test-Path $runBack)) {
    Write-Error "Not found: $runBack"
    exit 1
}

# Launch backend launcher in a new PowerShell window and keep it open on errors
Start-Process powershell -ArgumentList @('-NoLogo','-NoProfile','-ExecutionPolicy','Bypass','-NoExit','-File', $runBack) -WindowStyle Normal
