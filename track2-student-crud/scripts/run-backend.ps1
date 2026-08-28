$ErrorActionPreference = "Stop"
$root = Join-Path $PSScriptRoot ".."
$envFile = Join-Path $root ".env"

function Resolve-JavaHome {
    $javaHome = $null

    if ($env:JAVA_HOME) {
        $candidate = [System.IO.Path]::TrimEndingDirectorySeparator($env:JAVA_HOME)
        if (Test-Path (Join-Path $candidate 'bin\java.exe')) {
            return $candidate
        }
    }

    $candidateRoots = @(
        'C:\Program Files\Microsoft',
        'C:\Program Files\Eclipse Adoptium',
        'C:\Users\SBC-MLANG\AppData\Local\Programs\Eclipse Adoptium',
        'C:\Program Files\Java'
    )

    foreach ($candidateRoot in $candidateRoots) {
        if (-not (Test-Path $candidateRoot)) { continue }

        $javaHome = Get-ChildItem -Path $candidateRoot -Directory -ErrorAction SilentlyContinue |
            Where-Object { Test-Path (Join-Path $_.FullName 'bin\java.exe') } |
            Sort-Object FullName -Descending |
            Select-Object -First 1

        if ($javaHome) {
            return $javaHome.FullName
        }
    }

    return $null
}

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

$javaHome = Resolve-JavaHome
if ($javaHome) {
    $env:JAVA_HOME = $javaHome
    $env:PATH = "$javaHome\bin;$env:PATH"
    Write-Host "Using Java from: $javaHome"
} else {
    Write-Error "Java not found. Install JDK 21+ and reopen PowerShell."
    exit 1
}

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
