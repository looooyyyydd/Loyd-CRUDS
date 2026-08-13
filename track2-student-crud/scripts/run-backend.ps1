$ErrorActionPreference = "Stop"
$root = Join-Path $PSScriptRoot ".."
$envFile = Join-Path $root ".env"

if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $parts = $line.Split("=", 2)
            [Environment]::SetEnvironmentVariable($parts[0].Trim(), $parts[1].Trim(), "Process")
        }
    }
}

# Use an embedded local database when PostgreSQL is not running. Supplying a
# DB_URL always takes precedence, so deployed and Docker setups keep using PostgreSQL.
if ([string]::IsNullOrWhiteSpace($env:DB_URL)) {
    $postgresAvailable = Test-NetConnection -ComputerName "localhost" -Port 5432 -InformationLevel Quiet -WarningAction SilentlyContinue
    if (-not $postgresAvailable) {
        $env:SPRING_PROFILES_ACTIVE = "local"
        Write-Host "PostgreSQL is not running; using the local database instead."
    }
}

Set-Location (Join-Path $root "backend")

# Prefer a system Maven installation, but also support the portable Maven
# folder shipped beside the project download.
$maven = Get-Command mvn.cmd -ErrorAction SilentlyContinue
if ($maven) {
    & $maven.Source spring-boot:run
    exit $LASTEXITCODE
}

$downloadFolder = Split-Path $root -Parent
$portableMaven = Get-ChildItem -Path $downloadFolder -Directory -Filter "apache-maven-*" -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending |
    Select-Object -First 1

if ($portableMaven) {
    $mvnCommand = Join-Path $portableMaven.FullName "bin\\mvn.cmd"
    if (Test-Path $mvnCommand) {
        & $mvnCommand spring-boot:run
        exit $LASTEXITCODE
    }
}

Write-Error "Maven was not found. Install Maven 3.9+ or keep an apache-maven-* folder beside this project."
