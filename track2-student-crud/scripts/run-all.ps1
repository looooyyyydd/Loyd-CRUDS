$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Set-Location $root

$downloadFolder = Split-Path $root -Parent
$portableMaven = Get-ChildItem -Path $downloadFolder -Directory -Filter "apache-maven-*" -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending |
    Select-Object -First 1
$mavenAvailable = $null -ne (Get-Command mvn.cmd -ErrorAction SilentlyContinue) -or
    ($portableMaven -and (Test-Path (Join-Path $portableMaven.FullName "bin\\mvn.cmd")))

Write-Host "Checking tools..."
$tools = @{
    java = "Java 21";
    mvn = "Maven";
    node = "Node.js";
    npm = "npm";
    git = "Git";
}

$missing = @()
foreach ($tool in $tools.Keys) {
    if ($tool -eq "mvn" -and $mavenAvailable) {
        continue
    }
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        $missing += $tool
        Write-Warning "Missing tool: $tool ($($tools[$tool]))"
    }
}

if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "Created .env from .env.example"
}

if (Get-Command docker -ErrorAction SilentlyContinue) {
    Write-Host "Starting PostgreSQL with Docker..."
    docker compose up -d postgres
} else {
    Write-Warning "Docker was not found. Make sure PostgreSQL is running locally and the track2_crud database is available."
}

$backendScript = Join-Path $PSScriptRoot "run-backend.ps1"
$frontendScript = Join-Path $PSScriptRoot "run-frontend.ps1"

$backendReady = $false
$frontendReady = $false

if ((Get-Command java -ErrorAction SilentlyContinue) -and $mavenAvailable) {
    Write-Host "Starting backend..."
    Start-Process powershell -ArgumentList "-NoLogo", "-NoExit", "-ExecutionPolicy", "Bypass", "-File", $backendScript
    $backendReady = $true
} else {
    Write-Warning "Backend not started because Java or Maven is missing. Install Java 21 and Maven, then run .\start-backend.ps1"
}

if ((Get-Command node -ErrorAction SilentlyContinue) -and (Get-Command npm -ErrorAction SilentlyContinue)) {
    Write-Host "Starting frontend..."
    Start-Process powershell -ArgumentList "-NoLogo", "-NoExit", "-ExecutionPolicy", "Bypass", "-File", $frontendScript
    $frontendReady = $true
} else {
    Write-Warning "Frontend not started because Node.js or npm is missing. Install Node.js 20+ and npm, then run .\start-frontend.ps1"
}

Write-Host ""
if ($frontendReady) {
    Write-Host "Waiting for the frontend to become available..."
    $maxAttempts = 30
    $attempt = 0
    do {
        Start-Sleep -Seconds 2
        $attempt++
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:5173" -Method Get -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
            if ($response.StatusCode -eq 200) {
                $frontendReady = $true
                break
            }
        } catch {
            $frontendReady = $false
        }
    } while ($attempt -lt $maxAttempts)
}

if ($frontendReady) {
    Write-Host "Opening the app in your browser..."
    Start-Process "http://localhost:5173"
    Write-Host "The app should be available at: http://localhost:5173"
} else {
    Write-Host "The frontend did not start yet. Check the terminal window for Vite output."
}

if ($backendReady) {
    Write-Host "Backend API: http://localhost:8080"
    Write-Host "Swagger UI: http://localhost:8080/swagger-ui.html"
}

Write-Host ""
Write-Host "Login with: admin / admin123"
