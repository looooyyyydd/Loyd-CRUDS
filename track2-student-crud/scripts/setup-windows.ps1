$ErrorActionPreference = "Stop"
$root = Join-Path $PSScriptRoot ".."
Set-Location $root

Write-Host "Checking required tools..."
$required = @("java", "mvn", "node", "npm", "git")
foreach ($tool in $required) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "Missing required tool: $tool. Install it, reopen PowerShell, and run this script again."
    }
}

if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "Created .env from .env.example"
}

if (Get-Command docker -ErrorAction SilentlyContinue) {
    docker compose up -d postgres
    Write-Host "PostgreSQL container started."
} else {
    Write-Warning "Docker was not found. Make sure PostgreSQL is installed and the track2_crud database is available."
}

Set-Location (Join-Path $root "frontend")
npm install

Write-Host ""
Write-Host "Setup complete. Open two PowerShell terminals:"
Write-Host "  1) .\\scripts\\run-backend.ps1"
Write-Host "  2) .\\scripts\\run-frontend.ps1"
