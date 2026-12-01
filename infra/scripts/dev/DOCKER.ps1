param(
    $GrafanaPort = 3000,
    [switch]$Install,
    [switch]$Start,
    [switch]$Stop,
    [switch]$Restart,
    [switch]$Update,
    [switch]$UpdateClean,
    [switch]$Status,
    [switch]$Logs,
    [switch]$Backup,
    [switch]$WithMonitoring,
    [switch]$StopMonitoring,
    [switch]$Prune,
    [switch]$PruneAll,
    [switch]$DeepClean,
    [switch]$Help,
    [switch]$NoPause,
    [switch]$Silent,  # Unattended mode: skip prompts (for installer integration)
    [switch]$NoShortcut  # Skip desktop shortcut creation (for installer integration)
)

# Robustly initialize $SCRIPT_DIR and $INSTALLER_LOG at the very top
if (-not (Get-Variable -Name SCRIPT_DIR -Scope Script -ErrorAction SilentlyContinue)) {
    $SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$INSTALLER_LOG = Join-Path $SCRIPT_DIR "DOCKER_INSTALL.log"

function Write-InstallerLog {
    param([string]$Message, [switch]$IsError)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $prefix = if ($IsError) { "[ERROR]" } else { "[INFO]" }
    try {
        Add-Content -Path $INSTALLER_LOG -Value ("[$timestamp] $prefix $Message") -ErrorAction Stop
    } catch {
        # If the log file is temporarily locked, don't fail installation
        # Best-effort logging only
    }
}

function Write-DebugInfo {
    param([string]$Message)
    Write-InstallerLog "[DEBUG] $Message"
    Write-Verbose $Message -Verbose
}
<#
.SYNOPSIS
    Student Management System - Docker Deployment & Management

.DESCRIPTION
    Complete Docker deployment script for SMS. Handles:
    - First-time installation with prerequisite checks
    - Start/Stop/Restart application
    - Fast & clean updates with automatic backups
    - Monitoring stack (Prometheus, Grafana)
    - Database backups
    - Docker cleanup & maintenance
    - Health checks and logging

.PARAMETER Install
    First-time installation (checks Docker, creates env files, builds image)

.PARAMETER Start
    Start the application (builds image if needed)

.PARAMETER Stop
    Stop the application cleanly

.PARAMETER Restart
    Restart the application

.PARAMETER Update
    Fast update (cached build + backup)

.PARAMETER UpdateClean
    Clean update (no-cache build + backup)

.PARAMETER Status
    Check application status

.PARAMETER Logs
    Show application logs (follow mode)

.PARAMETER Backup
    Create manual database backup

.PARAMETER WithMonitoring
    Start with monitoring stack (Grafana, Prometheus)

.PARAMETER StopMonitoring
    Stop monitoring stack only

.PARAMETER Prune
    Prune Docker caches and old images (safe)

.PARAMETER PruneAll
    Prune caches, images, and unused networks

.PARAMETER DeepClean
    Deep cleanup: remove ALL Docker build cache, containers, images (keeps volumes)

.PARAMETER Help
    Show this help message

.EXAMPLE
    .\DOCKER.ps1 -Install
    # First-time installation

.EXAMPLE
    .\DOCKER.ps1 -Start
    # Start application (builds if needed)

.EXAMPLE
    .\DOCKER.ps1 -Update
    # Fast update with backup

.EXAMPLE
    .\DOCKER.ps1 -Stop
    # Stop cleanly

.NOTES
Version: v1.18.25 (Consolidated from RUN.ps1, SMS.ps1, INSTALL.ps1, SUPER_CLEAN_AND_DEPLOY.ps1)
    For native development mode, use: .\NATIVE.ps1
#>

if ($Silent) {
    Remove-Item -Path $INSTALLER_LOG -ErrorAction SilentlyContinue
    Write-InstallerLog "--- DOCKER.ps1 started in Silent mode ---"
    Write-InstallerLog "Args: $($MyInvocation.Line)"
}

# ============================================================================
# CONFIGURATION
# ============================================================================

$ErrorActionPreference = 'Stop'
$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
# Script lives at infra/scripts/dev/ in the repo (3 levels up = project root),
# but is copied to the install root by the installer. Detect by VERSION file presence.
if (Test-Path (Join-Path $SCRIPT_DIR "VERSION")) {
    $PROJECT_ROOT = $SCRIPT_DIR
} else {
    $PROJECT_ROOT = (Resolve-Path (Join-Path $SCRIPT_DIR "..\..\..")).Path
}
$VERSION_FILE = Join-Path $PROJECT_ROOT "VERSION"
$BACKUPS_DIR = Join-Path $PROJECT_ROOT "backups\database"
$MAX_BACKUPS = 10
$MIN_DOCKER_VERSION = [version]"20.10.0"
$MIN_POWERSHELL_VERSION = [version]"5.1"

# Read version
if (Test-Path $VERSION_FILE) {
    $VERSION = (Get-Content $VERSION_FILE -Raw).Trim()
} else {
    $VERSION = "latest"
}

$IMAGE_NAME = "sms-fullstack"
$IMAGE_TAG = "${IMAGE_NAME}:${VERSION}"
$CONTAINER_NAME = "sms-app"
$PORT = 8080
$INTERNAL_PORT = 8000
$VOLUME_NAME = "sms_data"
$DEFAULT_GRAFANA_PORT = 3000
$DEFAULT_PROMETHEUS_PORT = 9090
$ROOT_ENV = Join-Path $PROJECT_ROOT "config\.env"
$ROOT_ENV_EXAMPLE = Join-Path $PROJECT_ROOT "config\.env.example"

# Installer places docker files at {app}\docker\ and backend at {app}\backend\.
# Dev repo has them at infra\docker\compose\ and src\backend\.
$_isInstalledLayout = Test-Path (Join-Path $PROJECT_ROOT "docker\docker-compose.yml")
if ($_isInstalledLayout) {
    $DOCKER_DIR  = Join-Path $PROJECT_ROOT "docker"
    $BACKEND_DIR = Join-Path $PROJECT_ROOT "backend"
} else {
    $DOCKER_DIR  = Join-Path $PROJECT_ROOT "infra\docker\compose"
    $BACKEND_DIR = Join-Path $PROJECT_ROOT "src\backend"
}
$MONITORING_COMPOSE_FILE = Join-Path $DOCKER_DIR "docker-compose.monitoring.yml"
$BACKEND_ENV             = Join-Path $BACKEND_DIR ".env"
$BACKEND_ENV_EXAMPLE     = Join-Path $BACKEND_DIR ".env.example"
$COMPOSE_BASE            = Join-Path $DOCKER_DIR "docker-compose.yml"
$COMPOSE_PROD            = Join-Path $DOCKER_DIR "docker-compose.prod.yml"
$DOCKERFILE_FULLSTACK    = Join-Path $DOCKER_DIR "Dockerfile.fullstack"

# The Dockerfile was copied from the dev repo and references src/backend and src/frontend
# COPY paths that don't exist in the installed layout (which has backend/ and frontend/ directly).
# Patch it in-place on first run so every subsequent docker build finds the correct paths.
# Every source path on a COPY line is rewritten, not only the first: v1.18.60 added
# "COPY src/frontend/package.json src/frontend/package-lock.json ./" and the old rewrite left the
# second path alone, so the Docker edition's first build failed (2026-10-28). The pattern also
# repairs a Dockerfile that the old rewrite already half-patched.
$_installedCopyPathPattern = '(?m)(?<=^COPY\b[^\r\n]*\s)src/(?=(frontend|backend)\b)'
if ($_isInstalledLayout -and (Test-Path $DOCKERFILE_FULLSTACK)) {
    $df = Get-Content $DOCKERFILE_FULLSTACK -Raw
    if ($df -match $_installedCopyPathPattern) {
        ($df -replace $_installedCopyPathPattern, '') |
            Set-Content $DOCKERFILE_FULLSTACK -Encoding UTF8
    }
}

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

function Write-Header {
    param([string]$Message)
    Write-Host "`n==================================================" -ForegroundColor Cyan
    Write-Host "  $($Message.PadRight(48))  " -ForegroundColor Cyan
    Write-Host "==================================================`n" -ForegroundColor Cyan
    if ($Silent) { Write-InstallerLog $Message }
}

function Write-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
    if ($Silent) { Write-InstallerLog "SUCCESS: $Message" }
}

function Write-Error-Message {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor Red
    if ($Silent) { Write-InstallerLog "ERROR: $Message" }
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ $Message" -ForegroundColor Cyan
    if ($Silent) { Write-InstallerLog "INFO: $Message" }
}

function Write-Warning {
    param([string]$Message)
    Write-Host "⚠ $Message" -ForegroundColor Yellow
    if ($Silent) { Write-InstallerLog "WARNING: $Message" }
}

function Invoke-DockerBuildWithProgress {
    param(
        [string]$Tag,
        [string]$Dockerfile,
        [string]$BuildContext
    )

    $job = Start-Job -ScriptBlock {
        param($tag, $df, $ctx)
        $out = & docker build -t $tag -f $df $ctx 2>&1
        [PSCustomObject]@{ Output = $out; ExitCode = $LASTEXITCODE }
    } -ArgumentList $Tag, $Dockerfile, $BuildContext

    $spinChars = @('|', '/', '-', '\')
    $spinIdx   = 0
    $startTime = Get-Date

    while ($job.State -eq 'Running') {
        $elapsed  = (Get-Date) - $startTime
        $spin     = $spinChars[$spinIdx % 4]
        $line     = "  $spin  Building Docker image... $($elapsed.ToString('mm\:ss')) elapsed    "
        # \r overwrites the same console line in both CMD and PowerShell windows
        Write-Host "`r$line" -NoNewline
        Write-Progress -Activity "Building Docker image" -Status $line -PercentComplete -1
        $spinIdx++
        Start-Sleep -Milliseconds 400
    }

    Write-Host ""  # end spinner line
    Write-Progress -Activity "Building Docker image" -Completed

    $result = Receive-Job -Job $job -Wait
    Remove-Job -Job $job -Force -ErrorAction SilentlyContinue

    if ($Silent -and $result -and $result.Output) {
        $result.Output | ForEach-Object { Write-InstallerLog $_ }
    }

    $exitCode = $(if ($result) { [int]$result.ExitCode } else { 1 })
    # The spinner hides docker's output; without it a failed build only said "Build failed".
    if ($exitCode -ne 0 -and $result -and $result.Output) {
        Write-Host "--- docker build output (last 25 lines) ---" -ForegroundColor Yellow
        $result.Output | Select-Object -Last 25 | ForEach-Object { Write-Host "  $_" }
    }

    return $exitCode
}

function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Start-DockerIfNeeded {
    param(
        [int]$MaxAttempts = 10,
        [int]$DelaySeconds = 3
    )

    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        return $false
    }

    $null = docker ps 2>$null
    if ($LASTEXITCODE -eq 0) {
        return $true
    }

    try {
        Start-Service -Name "com.docker.service" -ErrorAction SilentlyContinue | Out-Null
    } catch {
        # Service may not exist in all environments
    }

    $dockerDesktopCandidates = @(
        "C:\Program Files\Docker\Docker\Docker Desktop.exe",
        "C:\Program Files\Docker\Docker\Docker.exe"
    )

    foreach ($candidate in $dockerDesktopCandidates) {
        if (Test-Path $candidate) {
            Start-Process -FilePath $candidate -ErrorAction SilentlyContinue | Out-Null
            break
        }
    }

    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        Start-Sleep -Seconds $DelaySeconds
        $null = docker ps 2>$null
        if ($LASTEXITCODE -eq 0) {
            return $true
        }
    }

    return $false
}

function Test-DockerAvailable {
    try {
        $null = docker --version 2>$null
        if ($LASTEXITCODE -ne 0) {
            return $false
        }

        if (-not (Start-DockerIfNeeded)) {
            Write-Error-Message "Docker is installed but not running"
            Write-Info "Please start Docker Desktop and try again"
            return $false
        }

        return $true
    }
    catch {
        return $false
    }
}

function Get-DockerVersion {
    try {
        $versionOutput = docker --version 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }

        if ($versionOutput -match 'Docker version (\d+\.\d+\.\d+)') {
            return [version]$matches[1]
        }
        return $null
    } catch {
        return $null
    }
}

function Get-DockerVersionString {
    try {
        $versionOutput = docker --version 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }

        if ($versionOutput -match 'Docker version ([^,]+)') {
            return $matches[1]
        }
        return $versionOutput.Trim()
    } catch {
        return $null
    }
}

function Test-PortInUse {
    param([int]$Port)
    try {
        $connections = netstat -ano | Select-String ":$Port" | Where-Object { $_ -match 'LISTENING' }
        return ($null -ne $connections -and $connections.Count -gt 0)
    }
    catch {
        return $false
    }
}

function Find-AvailablePort {
    param(
        [int]$StartPort = 3000,
        [int]$MaxAttempts = 10
    )

    for ($i = 0; $i -lt $MaxAttempts; $i++) {
        $testPort = $StartPort + $i
        if (-not (Test-PortInUse -Port $testPort)) {
            return $testPort
        }
    }
    return $null
}

function Test-SecretKeySecure {
    param([string]$Key, [string]$EnvType)

    if ([string]::IsNullOrWhiteSpace($Key)) {
        return $false
    }

    $key_lower = $Key.ToLower()
    $insecure_patterns = @(
        'change',
        'placeholder',
        'your-secret',
        'example',
        'local-dev-secret',
        'dev-placeholder'
    )

    # Check for insecure patterns
    foreach ($pattern in $insecure_patterns) {
        if ($key_lower.Contains($pattern)) {
            Write-Warning "Insecure SECRET_KEY detected: contains '$pattern'"
            return $false
        }
    }

    # Check length (minimum 32 characters for production)
    if ($Key.Length -lt 32) {
        Write-Warning "Insecure SECRET_KEY detected: too short ($($Key.Length) < 32 characters)"
        return $false
    }

    return $true
}

function Get-EnvVarValue {
    param([string]$Name)

    if (-not (Test-Path $ROOT_ENV)) {
        return $null
    }

    $lines = Get-Content $ROOT_ENV -ErrorAction SilentlyContinue
    foreach ($line in $lines) {
        if ($line -match "^\s*$Name\s*=\s*(.+?)\s*$") {
            return $matches[1].Trim()
        }
    }

    return $null
}

function Set-RootEnvVarValue {
    param(
        [string]$Name,
        [string]$Value
    )

    if (-not (Test-Path $ROOT_ENV)) {
        return
    }

    $content = Get-Content $ROOT_ENV -Raw
    $pattern = "(?m)^\s*" + [regex]::Escape($Name) + "\s*=.*$"
    if ($content -match $pattern) {
        $content = [regex]::Replace($content, $pattern, "$Name=$Value")
    } else {
        if (-not $content.EndsWith("`n")) {
            $content += "`n"
        }
        $content += "$Name=$Value`n"
    }

    Set-Content -Path $ROOT_ENV -Value $content
}

function Get-ContainerEnvMap {
    param([string]$ContainerName)

    $envLines = docker inspect --format "{{range .Config.Env}}{{println .}}{{end}}" $ContainerName 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $envLines) {
        return $null
    }

    $envMap = @{}
    foreach ($line in @($envLines)) {
        if ([string]::IsNullOrWhiteSpace($line)) {
            continue
        }

        $separatorIndex = $line.IndexOf("=")
        if ($separatorIndex -lt 0) {
            continue
        }

        $key = $line.Substring(0, $separatorIndex)
        $value = $line.Substring($separatorIndex + 1)
        $envMap[$key] = $value
    }

    return $envMap
}

function Get-LocalPostgresHostNames {
    return @("", "localhost", "127.0.0.1", "::1", "postgres", "postgresql", "sms-postgres")
}

function Test-RemoteSingleImagePostgresProfile {
    $deploymentMode = Get-DeploymentMode
    if ($deploymentMode -ne "single") {
        return $false
    }

    $dbProfile = Get-EnvVarValue -Name "SMS_DATABASE_PROFILE"
    if ([string]::IsNullOrWhiteSpace($dbProfile) -or $dbProfile.Trim().ToLower() -ne "remote") {
        return $false
    }

    $dbEngine = Get-EnvVarValue -Name "DATABASE_ENGINE"
    if ([string]::IsNullOrWhiteSpace($dbEngine) -or $dbEngine.Trim().ToLower() -ne "postgresql") {
        return $false
    }

    $pgHost = Get-EnvVarValue -Name "POSTGRES_HOST"
    $normalizedHost = if ($pgHost) { $pgHost.Trim().ToLower() } else { "" }
    return -not ((Get-LocalPostgresHostNames) -contains $normalizedHost)
}

function Get-DesiredRemoteSingleImageEnv {
    if (-not (Test-RemoteSingleImagePostgresProfile)) {
        return $null
    }

    $pgHost = Get-EnvVarValue -Name "POSTGRES_HOST"
    $pgPort = Get-EnvVarValue -Name "POSTGRES_PORT"
    $pgDb = Get-EnvVarValue -Name "POSTGRES_DB"
    $pgUser = Get-EnvVarValue -Name "POSTGRES_USER"
    $pgPassword = Get-EnvVarValue -Name "POSTGRES_PASSWORD"
    $pgSslMode = Get-EnvVarValue -Name "POSTGRES_SSLMODE"
    $dbUrl = Get-EnvVarValue -Name "DATABASE_URL"

    if ([string]::IsNullOrWhiteSpace($pgPort)) {
        $pgPort = "5432"
    }

    if ([string]::IsNullOrWhiteSpace($pgSslMode)) {
        $pgSslMode = "prefer"
    }

    if ([string]::IsNullOrWhiteSpace($dbUrl) -and $pgHost -and $pgDb -and $pgUser -and $pgPassword) {
        $dbUrl = New-PostgresDatabaseUrl -DbHost $pgHost -Port $pgPort -User $pgUser -Password $pgPassword -Database $pgDb -SslMode $pgSslMode
    }

    return @{
        "SMS_DATABASE_PROFILE" = "remote"
        "DATABASE_ENGINE" = "postgresql"
        "POSTGRES_HOST" = "$pgHost"
        "POSTGRES_PORT" = "$pgPort"
        "POSTGRES_DB" = "$pgDb"
        "POSTGRES_USER" = "$pgUser"
        "POSTGRES_SSLMODE" = "$pgSslMode"
        "DATABASE_URL" = "$dbUrl"
    }
}

function Get-RemoteSingleImageDriftSummary {
    param([string]$ContainerName)

    $desiredEnv = Get-DesiredRemoteSingleImageEnv
    if (-not $desiredEnv) {
        return $null
    }

    $actualEnv = Get-ContainerEnvMap -ContainerName $ContainerName
    if (-not $actualEnv) {
        return "Could not read container environment."
    }

    $mismatches = @()
    foreach ($key in $desiredEnv.Keys) {
        $desiredValue = "$($desiredEnv[$key])"
        $actualValue = ""
        if ($actualEnv.ContainsKey($key)) {
            $actualValue = "$($actualEnv[$key])"
        }

        if ($actualValue -ne $desiredValue) {
            if ($key -eq "DATABASE_URL") {
                $mismatches += "$key mismatch"
            } else {
                $displayActual = if ($actualValue) { $actualValue } else { "<missing>" }
                $displayDesired = if ($desiredValue) { $desiredValue } else { "<missing>" }
                $mismatches += "$key=$displayActual -> $displayDesired"
            }
        }
    }

    if ($mismatches.Count -eq 0) {
        return $null
    }

    return ($mismatches -join "; ")
}

function Get-ContainersReferencingVolume {
    param([string]$VolumeName)

    $raw = docker ps -a --filter "volume=$VolumeName" --format "{{.Names}}" 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $raw) {
        return @()
    }

    return @(
        $raw |
            Where-Object { $_ -and -not [string]::IsNullOrWhiteSpace($_) } |
            ForEach-Object { $_.Trim() }
    )
}

function Test-DockerResourceExists {
    param(
        [ValidateSet("container", "volume", "network")]
        [string]$ResourceType,
        [string]$Name
    )

    switch ($ResourceType) {
        "container" {
            $raw = docker ps -a --filter "name=^${Name}$" --format "{{.ID}}" 2>$null
            return ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace(($raw | Out-String).Trim()))
        }
        "volume" {
            docker volume inspect $Name 2>$null | Out-Null
            return ($LASTEXITCODE -eq 0)
        }
        "network" {
            docker network inspect $Name 2>$null | Out-Null
            return ($LASTEXITCODE -eq 0)
        }
    }

    return $false
}

function Remove-DockerContainerIfPresent {
    param([string]$ContainerName)

    if (-not (Test-DockerResourceExists -ResourceType "container" -Name $ContainerName)) {
        return $false
    }

    Write-Info "Removing obsolete container '$ContainerName'..."
    docker rm -f $ContainerName 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Removed obsolete container '$ContainerName'"
        return $true
    }

    Write-Warning "Failed to remove obsolete container '$ContainerName'"
    return $false
}

function Invoke-RemoteSingleImageObsoleteCleanup {
    if (-not (Test-RemoteSingleImagePostgresProfile)) {
        return
    }

    # Remote-QNAP mode should not keep the managed internal PostgreSQL stack around.
    foreach ($containerName in @("sms-postgres", "sms-db-backup")) {
        Remove-DockerContainerIfPresent -ContainerName $containerName | Out-Null
    }

    $volumeBackedContainers = Get-ContainersReferencingVolume -VolumeName "sms_postgres_data"
    foreach ($containerName in $volumeBackedContainers) {
        Remove-DockerContainerIfPresent -ContainerName $containerName | Out-Null
    }

    if (Test-DockerResourceExists -ResourceType "volume" -Name "sms_postgres_data") {
        $volumeConsumers = Get-ContainersReferencingVolume -VolumeName "sms_postgres_data"
        if ($volumeConsumers.Count -eq 0) {
            if (-not (Test-VolumeHasContent -VolumeName "sms_postgres_data")) {
                Write-Info "Removing empty obsolete volume 'sms_postgres_data'..."
                docker volume rm sms_postgres_data 2>$null | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    Write-Success "Removed empty obsolete volume 'sms_postgres_data'"
                } else {
                    Write-Warning "Failed to remove empty obsolete volume 'sms_postgres_data'"
                }
            } else {
                Write-Warning "Retaining obsolete volume 'sms_postgres_data' because it still contains data."
            }
        }
    }

    if (Test-DockerResourceExists -ResourceType "network" -Name "sms-single-net") {
        $networkConsumers = docker network inspect sms-single-net --format "{{range \$id, \$config := .Containers}}{{println \$config.Name}}{{end}}" 2>$null
        $inUse = ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace(($networkConsumers | Out-String).Trim()))
        if (-not $inUse) {
            Write-Info "Removing obsolete network 'sms-single-net'..."
            docker network rm sms-single-net 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-Success "Removed obsolete network 'sms-single-net'"
            } else {
                Write-Warning "Failed to remove obsolete network 'sms-single-net'"
            }
        }
    }
}

function Get-DeploymentMode {
    $rawMode = Get-EnvVarValue -Name "SMS_DEPLOYMENT_MODE"
    if ([string]::IsNullOrWhiteSpace($rawMode)) {
        return "single"
    }

    $mode = $rawMode.Trim().ToLower()
    switch ($mode) {
        "split" { return "split" }
        "single" { return "single" }
        default {
            Write-Warning "Unknown SMS_DEPLOYMENT_MODE='$rawMode'. Falling back to single-image mode."
            return "single"
        }
    }
}

function Use-ComposeMode {
    $deploymentMode = Get-DeploymentMode
    if ($deploymentMode -ne "split") {
        return $false
    }

    $dbUrl = Get-EnvVarValue -Name "DATABASE_URL"
    $dbEngine = Get-EnvVarValue -Name "DATABASE_ENGINE"
    $pgHost = Get-EnvVarValue -Name "POSTGRES_HOST"
    $pgUser = Get-EnvVarValue -Name "POSTGRES_USER"
    $pgPassword = Get-EnvVarValue -Name "POSTGRES_PASSWORD"
    $pgDb = Get-EnvVarValue -Name "POSTGRES_DB"

    if ($dbUrl -and $dbUrl.Trim().ToLower().StartsWith("postgresql")) {
        return $true
    }

    if ($dbEngine -and $dbEngine -match "postgres") {
        return $true
    }

    # IMPORTANT: Do NOT auto-switch to PostgreSQL compose mode only because
    # POSTGRES_* variables exist. Those variables may be present in .env for
    # future/optional use while DATABASE_ENGINE remains sqlite.
    # Switching implicitly causes "missing data" scenarios by pointing the app
    # to a different database engine/volume.
    if ($pgHost -and $pgUser -and $pgPassword -and $pgDb) {
        Write-Warning "POSTGRES_* variables detected, but DATABASE_ENGINE is not postgresql. PostgreSQL is required."
        Write-Info "Set DATABASE_ENGINE=postgresql and DATABASE_URL=postgresql://..."
    }

    return $false
}

function Use-InternalPostgresProfile {
    $dbUrl = Get-EnvVarValue -Name "DATABASE_URL"
    if (-not $dbUrl) {
        return $true
    }
    $normalized = $dbUrl.Trim().ToLower()
    if ($normalized -match '@postgres[:/]' -or $normalized -match '@postgresql[:/]') {
        return $true
    }
    return $false
}

function ConvertTo-UriComponent {
    param([string]$Value)

    if ($null -eq $Value) {
        return ""
    }

    return [System.Uri]::EscapeDataString($Value)
}

function New-PostgresDatabaseUrl {
    param(
        [string]$DbHost,
        [string]$Port,
        [string]$User,
        [string]$Password,
        [string]$Database,
        [string]$SslMode
    )

    $safeHost = $DbHost
    if (
        $safeHost -and
        $safeHost.Contains(":") -and
        -not ($safeHost.StartsWith("[") -and $safeHost.EndsWith("]"))
    ) {
        $safeHost = "[$safeHost]"
    }

    $encodedUser = ConvertTo-UriComponent -Value $User
    $encodedPassword = ConvertTo-UriComponent -Value $Password
    $encodedDatabase = ConvertTo-UriComponent -Value $Database
    $normalizedSslMode = if ($SslMode) { $SslMode.Trim() } else { "" }
    $query = ""
    if ($normalizedSslMode) {
        $query = "?sslmode=$(ConvertTo-UriComponent -Value $normalizedSslMode)"
    }

    return "postgresql://${encodedUser}:${encodedPassword}@${safeHost}:${Port}/${encodedDatabase}${query}"
}

function Set-ComposeProfileEnvironment {
    if (Use-InternalPostgresProfile) {
        $env:COMPOSE_PROFILES = "internal-postgres"
        return "internal-postgres"
    }

    $env:COMPOSE_PROFILES = ""
    return ""
}

function Ensure-SingleModePostgresRuntime {
    $dbEngine = Get-EnvVarValue -Name "DATABASE_ENGINE"
    if (-not $dbEngine -or $dbEngine.Trim().ToLower() -ne "postgresql") {
        Write-Error-Message "Single-image mode requires PostgreSQL. Set DATABASE_ENGINE=postgresql in .env"
        return $false
    }

    $pgUser = Get-EnvVarValue -Name "POSTGRES_USER"
    $pgPassword = Get-EnvVarValue -Name "POSTGRES_PASSWORD"
    $pgDb = Get-EnvVarValue -Name "POSTGRES_DB"
    $pgPort = Get-EnvVarValue -Name "POSTGRES_PORT"
    $pgHost = Get-EnvVarValue -Name "POSTGRES_HOST"

    if ([string]::IsNullOrWhiteSpace($pgUser)) { $pgUser = "sms_user" }
    if ([string]::IsNullOrWhiteSpace($pgDb)) { $pgDb = "student_management" }
    if ([string]::IsNullOrWhiteSpace($pgPort)) { $pgPort = "5432" }

    if ([string]::IsNullOrWhiteSpace($pgPassword)) {
        Write-Error-Message "POSTGRES_PASSWORD is required for PostgreSQL runtime"
        return $false
    }

    $managedHostNames = @("", "localhost", "127.0.0.1", "::1", "postgres", "postgresql", "sms-postgres")
    $normalizedHost = if ($pgHost) { $pgHost.Trim().ToLower() } else { "" }
    $useManagedPostgres = $managedHostNames -contains $normalizedHost

    $effectiveHost = $pgHost
    $script:SingleModeNetworkName = $null

    if ($useManagedPostgres) {
        $networkName = "sms-single-net"
        $containerName = "sms-postgres"
        $volumeName = "sms_postgres_data"

        $networkExists = docker network inspect $networkName 2>$null
        if ($LASTEXITCODE -ne 0) {
            docker network create $networkName 2>$null | Out-Null
        }

        $volumeExists = docker volume inspect $volumeName 2>$null
        if ($LASTEXITCODE -ne 0) {
            docker volume create $volumeName 2>$null | Out-Null
        }

        $containerId = docker ps -a --filter "name=^${containerName}$" --format "{{.ID}}" 2>$null
        if (-not $containerId) {
            $pgRunOutput = docker run -d --name $containerName --network $networkName --restart unless-stopped `
                -e "POSTGRES_USER=$pgUser" `
                -e "POSTGRES_PASSWORD=$pgPassword" `
                -e "POSTGRES_DB=$pgDb" `
                -e "PGDATA=/var/lib/postgresql/data/pgdata" `
                -v "${volumeName}:/var/lib/postgresql/data" `
                postgres:16-alpine 2>&1

            if ($LASTEXITCODE -ne 0) {
                Write-Error-Message "Failed to start managed PostgreSQL container for single-image mode"
                if ($pgRunOutput) {
                    $pgRunOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
                }
                return $false
            }
        } else {
            $runningId = docker ps --filter "name=^${containerName}$" --format "{{.ID}}" 2>$null
            if (-not $runningId) {
                docker start $containerName 2>$null | Out-Null
            }
            docker network connect $networkName $containerName 2>$null | Out-Null
        }

        Write-Info "Waiting for managed PostgreSQL container to become ready..."
        $ready = $false
        for ($i = 0; $i -lt 45; $i++) {
            $check = docker exec $containerName pg_isready -U $pgUser -d $pgDb 2>$null
            if ($LASTEXITCODE -eq 0) {
                $ready = $true
                break
            }
            Start-Sleep -Seconds 2
        }

        if (-not $ready) {
            Write-Error-Message "Managed PostgreSQL container did not become ready in time"
            return $false
        }

        $effectiveHost = "sms-postgres"
        $script:SingleModeNetworkName = $networkName

        Set-RootEnvVarValue -Name "POSTGRES_HOST" -Value $effectiveHost
        Set-RootEnvVarValue -Name "POSTGRES_PORT" -Value $pgPort
        Set-RootEnvVarValue -Name "POSTGRES_USER" -Value $pgUser
        Set-RootEnvVarValue -Name "POSTGRES_DB" -Value $pgDb
    }

    if ([string]::IsNullOrWhiteSpace($effectiveHost)) {
        Write-Error-Message "POSTGRES_HOST is required for PostgreSQL runtime"
        return $false
    }

    $effectiveDatabaseUrl = New-PostgresDatabaseUrl -DbHost $effectiveHost -Port $pgPort -User $pgUser -Password $pgPassword -Database $pgDb
    $script:EffectiveDatabaseUrl = $effectiveDatabaseUrl
    Set-RootEnvVarValue -Name "DATABASE_URL" -Value $effectiveDatabaseUrl

    return $true
}

function Resolve-ComposeVolumeName {
    param(
        [string]$DefaultName,
        [string]$LegacySuffix
    )

    $volumeNamesRaw = docker volume ls --format "{{.Name}}" 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $volumeNamesRaw) {
        return $DefaultName
    }

    $volumeNames = @(
        $volumeNamesRaw |
            Where-Object { $_ -and -not [string]::IsNullOrWhiteSpace($_) } |
            ForEach-Object { $_.Trim() }
    )

    if ($volumeNames -contains $DefaultName) {
        return $DefaultName
    }

    $legacyCandidates = @($volumeNames | Where-Object { $_ -like "*_${LegacySuffix}" })
    if ($legacyCandidates.Count -eq 1) {
        return $legacyCandidates[0]
    }

    if ($legacyCandidates.Count -gt 1) {
        $ranked = @(
            $legacyCandidates | ForEach-Object {
                $name = $_
                $createdAt = docker volume inspect $name --format "{{.CreatedAt}}" 2>$null
                [PSCustomObject]@{
                    Name = $name
                    CreatedAt = if ($LASTEXITCODE -eq 0) { $createdAt } else { "" }
                }
            }
        ) | Sort-Object CreatedAt -Descending

        if ($ranked.Count -gt 0 -and $ranked[0].Name) {
            return $ranked[0].Name
        }
    }

    return $DefaultName
}

function Set-ComposeVolumeEnvironment {
    if ($script:ComposeVolumeEnvInitialized) {
        return
    }

    Invoke-OneTimeVolumeMigration

    $resolvedSmsData = Resolve-ComposeVolumeName -DefaultName "sms_data" -LegacySuffix "sms_data"
    $resolvedPostgresData = Resolve-ComposeVolumeName -DefaultName "sms_postgres_data" -LegacySuffix "postgres_data"

    $script:SelectedSmsDataVolume = $resolvedSmsData
    $script:SelectedPostgresDataVolume = $resolvedPostgresData

    $env:SMS_DATA_VOLUME = $resolvedSmsData
    $env:POSTGRES_DATA_VOLUME = $resolvedPostgresData

    if ($resolvedSmsData -ne "sms_data") {
        Write-Info "Using existing SMS data volume: $resolvedSmsData"
    }
    if ($resolvedPostgresData -ne "sms_postgres_data") {
        Write-Info "Using existing PostgreSQL data volume: $resolvedPostgresData"
    }

    $script:ComposeVolumeEnvInitialized = $true
}

function Get-VolumeDataSizeBytes {
    param(
        [string]$VolumeName,
        [string]$RelativePath
    )

    $safePath = $RelativePath.TrimStart('/')
    $sizeRaw = docker run --rm -v "${VolumeName}:/volume:ro" alpine:latest sh -c "if [ -f '/volume/$safePath' ]; then wc -c < '/volume/$safePath'; else echo 0; fi" 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($sizeRaw)) {
        return 0L
    }

    $parsed = 0L
    if ([long]::TryParse(($sizeRaw | Out-String).Trim(), [ref]$parsed)) {
        return $parsed
    }

    return 0L
}

function Find-VolumeSqliteDatabase {
        param([string]$VolumeName)

        $discoveryScript = @'
set -e
best_path=""
best_size=0

while IFS= read -r candidate; do
    [ -z "$candidate" ] && continue
    size=$(wc -c < "$candidate" 2>/dev/null || echo 0)
    case "$size" in
        ''|*[!0-9]*) size=0 ;;
    esac

    if [ "$size" -gt "$best_size" ]; then
        best_size="$size"
        best_path="$candidate"
    fi
done <<EOF
$(find /volume -type f \( -name '*.db' -o -name '*.sqlite' -o -name '*.sqlite3' \) 2>/dev/null)
EOF

if [ -n "$best_path" ]; then
    echo "$best_path|$best_size"
fi
'@

        $raw = docker run --rm -v "${VolumeName}:/volume:ro" alpine:latest sh -lc $discoveryScript 2>$null
        if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace(($raw | Out-String).Trim())) {
                return $null
        }

        $line = ($raw | Out-String).Trim()
        $parts = $line -split '\|', 2
        if ($parts.Count -ne 2) {
                return $null
        }

        $size = 0L
        [void][long]::TryParse($parts[1], [ref]$size)

        return [PSCustomObject]@{
                Path = $parts[0]
                Size = $size
        }
}

function Test-VolumeHasContent {
    param([string]$VolumeName)

    $probe = docker run --rm -v "${VolumeName}:/volume:ro" alpine:latest sh -c "find /volume -mindepth 1 -print -quit" 2>$null
    return ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace(($probe | Out-String).Trim()))
}

function Copy-VolumeData {
    param(
        [string]$SourceVolume,
        [string]$TargetVolume
    )

    $copyOut = docker run --rm -v "${SourceVolume}:/from:ro" -v "${TargetVolume}:/to" alpine:latest sh -c "cp -a /from/. /to/" 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Volume copy failed (${SourceVolume} -> ${TargetVolume}): $($copyOut | Out-String)"
        return $false
    }

    return $true
}

function Invoke-OneTimeVolumeMigration {
    if ($script:VolumeMigrationChecked) {
        return
    }

    if (-not (Test-DockerAvailable)) {
        return
    }

    $legacySmsDataVolumes = @(
        docker volume ls --format "{{.Name}}" 2>$null |
            Where-Object { $_ -and $_ -like "*_sms_data" -and $_ -ne "sms_data" } |
            ForEach-Object { $_.Trim() }
    )

    if (-not (docker volume inspect sms_data 2>$null)) {
        docker volume create sms_data 2>$null | Out-Null
    }

    $targetDbSize = Get-VolumeDataSizeBytes -VolumeName "sms_data" -RelativePath "student_management.db"
    if ($targetDbSize -gt 0) {
        $script:VolumeMigrationChecked = $true
        return
    }

    if ($legacySmsDataVolumes.Count -gt 0) {
        $rankedSources = @(
            $legacySmsDataVolumes | ForEach-Object {
                $name = $_
                $dbSize = Get-VolumeDataSizeBytes -VolumeName $name -RelativePath "student_management.db"
                $createdAt = docker volume inspect $name --format "{{.CreatedAt}}" 2>$null
                [PSCustomObject]@{
                    Name = $name
                    DbSize = $dbSize
                    CreatedAt = if ($LASTEXITCODE -eq 0) { $createdAt } else { "" }
                }
            }
        ) | Sort-Object DbSize, CreatedAt -Descending

        if ($rankedSources.Count -gt 0 -and $rankedSources[0].DbSize -gt 0) {
            $source = $rankedSources[0].Name
            Write-Info "One-time migration: copying SQLite data from legacy volume '$source' to 'sms_data'"
            if (Copy-VolumeData -SourceVolume $source -TargetVolume "sms_data") {
                $migratedSize = Get-VolumeDataSizeBytes -VolumeName "sms_data" -RelativePath "student_management.db"
                if ($migratedSize -gt 0) {
                    Write-Success "One-time migration completed for SQLite volume (source: $source)"
                    $script:LastMigrationSummary = "SQLite: $source -> sms_data"
                } else {
                    Write-Warning "Volume copy completed but target SQLite database is still empty"
                }
            }
        }
    }

    $legacyPgVolumes = @(
        docker volume ls --format "{{.Name}}" 2>$null |
            Where-Object { $_ -and $_ -like "*_postgres_data" -and $_ -ne "sms_postgres_data" } |
            ForEach-Object { $_.Trim() }
    )

    if (-not (docker volume inspect sms_postgres_data 2>$null)) {
        docker volume create sms_postgres_data 2>$null | Out-Null
    }

    $targetPgHasContent = Test-VolumeHasContent -VolumeName "sms_postgres_data"
    if (-not $targetPgHasContent -and $legacyPgVolumes.Count -gt 0) {
        $pgCandidate = @(
            $legacyPgVolumes | ForEach-Object {
                $name = $_
                $createdAt = docker volume inspect $name --format "{{.CreatedAt}}" 2>$null
                [PSCustomObject]@{
                    Name = $name
                    HasContent = Test-VolumeHasContent -VolumeName $name
                    CreatedAt = if ($LASTEXITCODE -eq 0) { $createdAt } else { "" }
                }
            } | Where-Object { $_.HasContent }
        ) | Sort-Object CreatedAt -Descending | Select-Object -First 1

        if ($pgCandidate -and $pgCandidate.Name) {
            Write-Info "One-time migration: copying PostgreSQL data from legacy volume '$($pgCandidate.Name)' to 'sms_postgres_data'"
            if (Copy-VolumeData -SourceVolume $pgCandidate.Name -TargetVolume "sms_postgres_data") {
                if (Test-VolumeHasContent -VolumeName "sms_postgres_data") {
                    Write-Success "One-time migration completed for PostgreSQL volume (source: $($pgCandidate.Name))"
                    if ($script:LastMigrationSummary) {
                        $script:LastMigrationSummary = "$($script:LastMigrationSummary); PostgreSQL: $($pgCandidate.Name) -> sms_postgres_data"
                    } else {
                        $script:LastMigrationSummary = "PostgreSQL: $($pgCandidate.Name) -> sms_postgres_data"
                    }
                } else {
                    Write-Warning "PostgreSQL migration copy completed but target volume appears empty"
                }
            }
        }
    }

    $script:VolumeMigrationChecked = $true
}

function Get-ComposeContainerId {
    param([string]$ServiceName)

    if (-not (Test-Path $COMPOSE_BASE)) {
        return $null
    }

    Set-ComposeVolumeEnvironment
    Set-ComposeProfileEnvironment | Out-Null

    $composeArgs = @("-f", $COMPOSE_BASE, "-f", $COMPOSE_PROD)
    if (Test-Path $ROOT_ENV) {
        $composeArgs = @("--env-file", $ROOT_ENV) + $composeArgs
    }

    $id = docker compose @composeArgs ps -q $ServiceName 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($id)) {
        return $null
    }

    return $id.Trim()
}

function Get-ComposeServiceStatus {
    param([string]$ServiceName)

    $id = Get-ComposeContainerId -ServiceName $ServiceName
    if (-not $id) {
        return $null
    }

    $statusRaw = docker inspect -f '{{.State.Status}}|{{.State.Health.Status}}' $id 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($statusRaw)) {
        return $null
    }

    $parts = $statusRaw -split '\|'
    $status = if ($parts.Count -gt 0) { $parts[0] } else { $null }
    $health = if ($parts.Count -gt 1) { $parts[1] } else { $null }

    return @{
        Id = $id
        Status = $status
        Health = $health
        IsRunning = $status -eq "running"
        IsHealthy = $health -eq "healthy"
    }
}

function Skip-SqliteMigrationIntoOccupiedDatabase {
    # PostgreSQL already holds data, so the migration tool refused and changed nothing. Leave the
    # SQLite file in place, say so, and remember this source snapshot so later starts don't retry.
    param(
        [string]$TriggerDir,
        [string]$MarkerFile,
        [string]$Fingerprint,
        [string]$SourceDescription
    )

    Write-Warning "PostgreSQL already holds data, so the local SQLite database ($SourceDescription) was NOT copied into it. Nothing was changed on either side."
    Write-Warning "To bring individual records across, use the app's import/export (docs/deployment/QNAP_RECONCILE_RUNBOOK.md)."
    try {
        if (-not (Test-Path $TriggerDir)) {
            New-Item -ItemType Directory -Path $TriggerDir -Force | Out-Null
        }
        Set-Content -Path $MarkerFile -Value $Fingerprint -NoNewline
    } catch {
        Write-Warning "Failed to record the skipped SQLite migration: $_"
    }
    return $true
}

function Invoke-SqliteToPostgresMigration {
    $dbUrl =if ($script:EffectiveDatabaseUrl) { $script:EffectiveDatabaseUrl } else { Get-EnvVarValue -Name "DATABASE_URL" }
    if (-not $dbUrl -or -not $dbUrl.Trim().ToLower().StartsWith("postgresql")) {
        return $true
    }

    Set-ComposeVolumeEnvironment

    $sqliteVolumeName = if ($script:SelectedSmsDataVolume) { $script:SelectedSmsDataVolume } else { "sms_data" }
    $volumeSqliteCandidate = Find-VolumeSqliteDatabase -VolumeName $sqliteVolumeName
    $sqliteVolumePath = if ($volumeSqliteCandidate) {
        ($volumeSqliteCandidate.Path -replace '^/volume', '/sqlite_data')
    } else {
        "/sqlite_data/student_management.db"
    }
    $sqliteVolumeSize = if ($volumeSqliteCandidate) { [long]$volumeSqliteCandidate.Size } else { 0L }

    $sqlitePath = Join-Path $PROJECT_ROOT "data\student_management.db"
    $useHostSqlite = Test-Path $sqlitePath
    $useVolumeSqlite = $false

    if ($useHostSqlite) {
        $size = (Get-Item $sqlitePath).Length
        if ($size -lt 1024) {
            $useHostSqlite = $false
        }
    }

    if (-not $useHostSqlite -and $sqliteVolumeSize -ge 1024) {
        $useVolumeSqlite = $true
        Write-Info "Detected SQLite candidate in volume '$sqliteVolumeName': $sqliteVolumePath ($sqliteVolumeSize bytes)"
    }

    if (-not $useHostSqlite -and -not $useVolumeSqlite) {
        return $true
    }

    $sourceFingerprint = ""
    if ($useHostSqlite) {
        $sqliteInfo = Get-Item $sqlitePath
        $sourceFingerprint = "host:$($sqliteInfo.Length)|$($sqliteInfo.LastWriteTimeUtc.Ticks)"
    } else {
        $sourceFingerprint = "volume:$sqliteVolumeName|$sqliteVolumePath|$sqliteVolumeSize"
    }

    $triggerDir = Join-Path $PROJECT_ROOT "data\.triggers"
    $markerFile = Join-Path $triggerDir "sqlite_to_postgres.auto.migrated"
    $skippedMarkerFile = Join-Path $triggerDir "sqlite_to_postgres.auto.skipped"
    $sourceDescription = if ($useHostSqlite) { $sqlitePath } else { "Docker volume '$sqliteVolumeName': $sqliteVolumePath" }
    # migrate_sqlite_to_postgres exits 4 when the destination already holds data.
    $destinationNotEmptyExitCode = 4

    if (Test-Path $markerFile) {
        try {
            $markerContent = (Get-Content $markerFile -Raw -ErrorAction Stop).Trim()
            if ($markerContent -eq $sourceFingerprint) {
                Write-Info "SQLite→PostgreSQL auto-migration already recorded for current source snapshot. Skipping."
                return $true
            }
            Write-Warning "SQLite migration marker exists but the source changed; checking again (data is only ever copied into an empty PostgreSQL database)."
        } catch {
            Write-Warning "Could not read migration marker. Checking again (data is only ever copied into an empty PostgreSQL database)."
        }
    }

    if (Test-Path $skippedMarkerFile) {
        try {
            if ((Get-Content $skippedMarkerFile -Raw -ErrorAction Stop).Trim() -eq $sourceFingerprint) {
                Write-Info "Local SQLite data ($sourceDescription) is not in PostgreSQL: it was not copied because PostgreSQL already holds data. See docs/deployment/QNAP_RECONCILE_RUNBOOK.md."
                return $true
            }
        } catch {
            Write-Warning "Could not read the skipped-migration marker. Checking again."
        }
    }

    if ($useHostSqlite) {
        Write-Info "Detected legacy SQLite database on host path. Starting migration to PostgreSQL..."
    } else {
        Write-Info "Detected legacy SQLite database in Docker volume '$sqliteVolumeName'. Starting migration to PostgreSQL..."
    }

    $imageExists = docker images -q $IMAGE_TAG 2>$null
    if (-not $imageExists) {
        Write-Info "Migration requires app image. Building..."
        Push-Location $PROJECT_ROOT
        try {
            docker build -t $IMAGE_TAG -f $DOCKERFILE_FULLSTACK . 2>&1 | Out-Null
            if ($LASTEXITCODE -ne 0) {
                Write-Error-Message "Failed to build image for migration"
                return $false
            }
        } finally {
            Pop-Location
        }
    }

    $migrateCmd = @(
        "run", "--rm",
        "--env-file", $ROOT_ENV,
        "-e", "DATABASE_URL=$dbUrl",
        "--entrypoint", "python"
    )

    if ($script:SingleModeNetworkName) {
        $migrateCmd += @("--network", $script:SingleModeNetworkName)
    }

    if ($useHostSqlite) {
        $migrateCmd += @("-v", "${PROJECT_ROOT}\data:/data")
    } else {
        $migrateCmd += @("-v", "${sqliteVolumeName}:/sqlite_data:ro")
    }

    # No --no-truncate: without it the tool copies only into an EMPTY database. Appending used to
    # merge this host's own SQLite (its users, students, grades) into the shared QNAP database on
    # the first start with the remote profile.
    $migrateCmd += @(
        $IMAGE_TAG,
        "-m", "backend.scripts.migrate_sqlite_to_postgres",
        "--sqlite-path", $(if ($useHostSqlite) { "/data/student_management.db" } else { $sqliteVolumePath }),
        "--postgres-url", $dbUrl
    )

    $output = & docker @migrateCmd 2>&1
    $migrationExit = $LASTEXITCODE
    if ($migrationExit -ne 0) {
        $outputText = ($output | Out-String)
        $isAuthIssue = (
            $outputText -match 'password authentication failed for user' -or
            $outputText -match 'FATAL:\s+password authentication failed'
        )

        if ($isAuthIssue) {
            Write-Warning "Detected PostgreSQL authentication mismatch during migration. Attempting credential repair..."
            if (Invoke-SingleModePostgresCredentialRepair) {
                Write-Info "Retrying SQLite migration after credential repair..."
                $output = & docker @migrateCmd 2>&1
                $migrationExit = $LASTEXITCODE
                $outputText = ($output | Out-String)
                if ($migrationExit -eq 0) {
                    Write-Success "SQLite migration succeeded after PostgreSQL credential repair"
                }
            }
        }

        if ($migrationExit -eq $destinationNotEmptyExitCode) {
            return (Skip-SqliteMigrationIntoOccupiedDatabase -TriggerDir $triggerDir -MarkerFile $skippedMarkerFile -Fingerprint $sourceFingerprint -SourceDescription $sourceDescription)
        }

        if ($migrationExit -ne 0) {
        $isSourceAccessIssue = (
            $outputText -match 'sqlite3\.OperationalError:\s+unable to open database file' -or
            $outputText -match 'sqlalchemy\.exc\.OperationalError: \(sqlite3\.OperationalError\) unable to open database file' -or
            $outputText -match 'no such file or directory' -or
            $outputText -match 'unable to open sqlite database file'
        )

        if ($isSourceAccessIssue) {
            if ($useVolumeSqlite) {
                $stagingDir = Join-Path $PROJECT_ROOT "data\migration_staging"
                $stagedFilename = "legacy_sqlite_retry.db"
                $stagedHostPath = Join-Path $stagingDir $stagedFilename

                try {
                    New-Item -ItemType Directory -Path $stagingDir -Force | Out-Null
                    $copyScript = "cp '$($volumeSqliteCandidate.Path)' '/out/$stagedFilename'"
                    $copyOutput = docker run --rm -v "${sqliteVolumeName}:/volume:ro" -v "${stagingDir}:/out" alpine:latest sh -lc $copyScript 2>&1
                    if ($LASTEXITCODE -eq 0 -and (Test-Path $stagedHostPath)) {
                        $stagedSize = (Get-Item $stagedHostPath).Length
                        if ($stagedSize -ge 1024) {
                            Write-Warning "Retrying SQLite migration from staged host copy ($stagedSize bytes)..."

                            $retryCmd = @(
                                "run", "--rm",
                                "--env-file", $ROOT_ENV,
                                "-e", "DATABASE_URL=$dbUrl",
                                "--entrypoint", "python"
                            )

                            if ($script:SingleModeNetworkName) {
                                $retryCmd += @("--network", $script:SingleModeNetworkName)
                            }

                            $retryCmd += @(
                                "-v", "${stagingDir}:/data:ro",
                                $IMAGE_TAG,
                                "-m", "backend.scripts.migrate_sqlite_to_postgres",
                                "--sqlite-path", "/data/$stagedFilename",
                                "--postgres-url", $dbUrl
                            )

                            $retryOutput = & docker @retryCmd 2>&1
                            $retryExit = $LASTEXITCODE
                            if ($retryExit -eq 0) {
                                Write-Success "SQLite migration retry from staged host copy completed successfully"
                                return $true
                            }
                            if ($retryExit -eq $destinationNotEmptyExitCode) {
                                return (Skip-SqliteMigrationIntoOccupiedDatabase -TriggerDir $triggerDir -MarkerFile $skippedMarkerFile -Fingerprint $sourceFingerprint -SourceDescription $sourceDescription)
                            }

                            Write-Warning "SQLite migration retry from staged host copy failed"
                            if ($retryOutput) {
                                Write-Host $retryOutput -ForegroundColor Yellow
                            }
                        }
                    } else {
                        Write-Warning "Could not stage SQLite file for retry migration"
                        if ($copyOutput) {
                            Write-Host $copyOutput -ForegroundColor Yellow
                        }
                    }
                } catch {
                    Write-Warning "SQLite migration staging retry encountered an error: $_"
                }
            }

            Write-Warning "SQLite source exists but is not readable from migration container. Skipping auto-migration and continuing startup in PostgreSQL mode."
            Write-Warning "Legacy SQLite data remains untouched. Review Docker volume '$sqliteVolumeName' permissions/path if migration is required."
            if ($output) {
                Write-Host $output -ForegroundColor Yellow
            }
            return $true
        }

        Write-Error-Message "SQLite to PostgreSQL migration failed"
        if ($output) {
            Write-Host $output -ForegroundColor Yellow
        }
        return $false
        }
    }

    if ($useHostSqlite) {
        $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $backupName = "student_management.db.migrated_$timestamp"
        try {
            Rename-Item -Path $sqlitePath -NewName $backupName -Force
            Write-Success "Migration completed. SQLite file archived: $backupName"
        } catch {
            Write-Warning "Migration completed, but SQLite file could not be renamed: $_"
        }
    } else {
        Write-Success "Migration completed from Docker volume '$sqliteVolumeName'"
    }

    try {
        if (-not (Test-Path $triggerDir)) {
            New-Item -ItemType Directory -Path $triggerDir -Force | Out-Null
        }
        Set-Content -Path $markerFile -Value $sourceFingerprint -NoNewline
        Write-Info "Recorded SQLite migration marker: $markerFile"
    } catch {
        Write-Warning "Failed to record SQLite migration marker: $_"
    }

    return $true
}

function Wait-ForComposeHealthy {
    param(
        [string]$ServiceName = "backend",
        [int]$TimeoutSeconds = 90
    )

    Write-Info "Waiting for compose service '$ServiceName' to become healthy..."

    $elapsed = 0
    $checkInterval = 3

    while ($elapsed -lt $TimeoutSeconds) {
        Start-Sleep -Seconds $checkInterval
        $elapsed += $checkInterval

        $status = Get-ComposeServiceStatus -ServiceName $ServiceName
        if (-not $status) {
            Write-Host "." -NoNewline
            continue
        }

        if ($status.IsHealthy -or ($status.IsRunning -and -not $status.Health)) {
            Write-Host "`n"
            Write-Success "Compose service '$ServiceName' is running"
            return $true
        }

        if (-not $status.IsRunning) {
            Write-Host "`n"
            Write-Error-Message "Compose service '$ServiceName' stopped unexpectedly"
            return $false
        }

        Write-Host "." -NoNewline
    }

    Write-Host "`n"
    Write-Error-Message "Timeout waiting for compose service '$ServiceName'"
    return $false
}

function Wait-ForLocalHttpEndpoint {
    param(
        [string]$Url,
        [int]$TimeoutSeconds = 45,
        [int]$CheckIntervalSeconds = 2
    )

    if ([string]::IsNullOrWhiteSpace($Url)) {
        return $false
    }

    Write-Info "Waiting for web endpoint '$Url'..."

    $elapsed = 0
    while ($elapsed -lt $TimeoutSeconds) {
        try {
            $response = Invoke-WebRequest -Uri $Url -Method Get -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
            if ($response -and $response.StatusCode) {
                Write-Host "`n"
                Write-Success "Web endpoint is reachable (HTTP $($response.StatusCode))"
                return $true
            }
        } catch {
            $httpResponse = $_.Exception.Response
            if ($null -ne $httpResponse -and $httpResponse.StatusCode) {
                Write-Host "`n"
                Write-Success "Web endpoint is reachable (HTTP $([int]$httpResponse.StatusCode))"
                return $true
            }
        }

        Start-Sleep -Seconds $CheckIntervalSeconds
        $elapsed += $CheckIntervalSeconds
        Write-Host "." -NoNewline
    }

    Write-Host "`n"
    Write-Warning "Timeout waiting for web endpoint '$Url'"
    return $false
}

function Complete-ComposeStartup {
    param([int]$WebTimeoutSeconds = 45)

    $webUrl = "http://localhost:$PORT/"
    if (-not (Wait-ForLocalHttpEndpoint -Url $webUrl -TimeoutSeconds $WebTimeoutSeconds)) {
        Write-Error-Message "Compose stack started but web frontend is not reachable on $webUrl"
        return $false
    }

    Show-AccessInfo -MonitoringEnabled:$false
    return $true
}

function Test-SafePostgresIdentifier {
    param([string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $false
    }

    return ($Value -match '^[A-Za-z_][A-Za-z0-9_]*$')
}

function Test-ComposePostgresAuthFailure {
    param(
        [string[]]$ComposeArgs,
        [int]$Tail = 200
    )

    $backendLogs = docker compose @ComposeArgs logs --tail $Tail backend 2>&1
    if (-not $backendLogs) {
        return $false
    }

    $backendText = ($backendLogs | Out-String)
    return ($backendText -match 'password authentication failed for user' -or $backendText -match 'FATAL:\s+password authentication failed')
}

function Get-ComposeConflictContainerNames {
    param([string]$ComposeOutputText)

    if ([string]::IsNullOrWhiteSpace($ComposeOutputText)) {
        return @()
    }

    $matches = [regex]::Matches($ComposeOutputText, 'container name "/([^"]+)" is already in use')
    if (-not $matches -or $matches.Count -eq 0) {
        return @()
    }

    $names = @()
    foreach ($match in $matches) {
        $name = $match.Groups[1].Value.Trim()
        if (-not [string]::IsNullOrWhiteSpace($name)) {
            $names += $name
        }
    }

    return @($names | Sort-Object -Unique)
}

function Invoke-ComposeNameConflictRecovery {
    param(
        [string[]]$ComposeArgs,
        [string]$ComposeOutputText
    )

    $conflictNames = Get-ComposeConflictContainerNames -ComposeOutputText $ComposeOutputText
    if (-not $conflictNames -or $conflictNames.Count -eq 0) {
        return $false
    }

    Write-Warning "Detected stale Docker container name conflict."

    foreach ($containerName in $conflictNames) {
        Write-Warning "Removing stale container '$containerName'..."
        $removeOutput = docker rm -f $containerName 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Failed to remove stale container '$containerName'."
            if ($removeOutput) {
                $removeOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
            }
            return $false
        }
    }

    Write-Info "Retrying Docker Compose startup after stale container cleanup..."
    $retryOutput = docker compose @ComposeArgs up -d --build 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Docker Compose retry after stale container cleanup failed."
        if ($retryOutput) {
            $retryOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
        }
        return $false
    }

    return $true
}

function Invoke-ComposePostgresCredentialRepair {
    param([string[]]$ComposeArgs)

    $pgUser = Get-EnvVarValue -Name "POSTGRES_USER"
    $pgPassword = Get-EnvVarValue -Name "POSTGRES_PASSWORD"
    $pgDb = Get-EnvVarValue -Name "POSTGRES_DB"

    if (-not (Test-SafePostgresIdentifier -Value $pgUser) -or -not (Test-SafePostgresIdentifier -Value $pgDb)) {
        Write-Warning "Skipping automatic PostgreSQL credential repair: unsupported POSTGRES_USER/POSTGRES_DB format."
        return $false
    }

    if ([string]::IsNullOrWhiteSpace($pgPassword)) {
        Write-Warning "Skipping automatic PostgreSQL credential repair: POSTGRES_PASSWORD is empty."
        return $false
    }

    $passwordSql = $pgPassword -replace "'", "''"
    $repairScript = @"
set -e
ADMIN_USER=""
PGDATA_DIR="`${PGDATA:-/var/lib/postgresql/data/pgdata}"
HBA_FILE="`$PGDATA_DIR/pg_hba.conf"
HBA_BACKUP=""

restore_hba() {
  if [ -n "`$HBA_BACKUP" ] && [ -f "`$HBA_BACKUP" ]; then
    cp "`$HBA_BACKUP" "`$HBA_FILE"
    rm -f "`$HBA_BACKUP"
    kill -HUP 1 >/dev/null 2>&1 || true
  fi
}

trap restore_hba EXIT

for candidate in "$pgUser" postgres; do
  if psql -U "`$candidate" -d postgres -tAc "SELECT 1" >/dev/null 2>&1; then
    ADMIN_USER="`$candidate"
    break
  fi
done

if [ -z "`$ADMIN_USER" ] && [ -f "`$HBA_FILE" ]; then
  HBA_BACKUP="`$HBA_FILE.sms-repair.bak"
  cp "`$HBA_FILE" "`$HBA_BACKUP"
  {
    echo "local all all trust"
    echo "host all all 127.0.0.1/32 trust"
    echo "host all all ::1/128 trust"
    cat "`$HBA_BACKUP"
  } > "`$HBA_FILE"
  kill -HUP 1 >/dev/null 2>&1 || true

  if psql -U "$pgUser" -d postgres -tAc "SELECT 1" >/dev/null 2>&1; then
    ADMIN_USER="$pgUser"
  fi
fi

if [ -z "`$ADMIN_USER" ]; then
  echo "Unable to find an accessible administrative PostgreSQL role for repair."
  exit 1
fi

if ! psql -U "`$ADMIN_USER" -d postgres -tAc "SELECT 1 FROM pg_roles WHERE rolname='$pgUser'" | grep -q 1; then
  psql -U "`$ADMIN_USER" -d postgres -v ON_ERROR_STOP=1 -c "CREATE ROLE $pgUser LOGIN PASSWORD '$passwordSql';" >/dev/null
fi

psql -U "`$ADMIN_USER" -d postgres -v ON_ERROR_STOP=1 -c "ALTER ROLE $pgUser WITH LOGIN PASSWORD '$passwordSql';" >/dev/null
if ! psql -U "`$ADMIN_USER" -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='$pgDb'" | grep -q 1; then
  createdb -U "`$ADMIN_USER" -O $pgUser $pgDb
fi
"@

    Write-Warning "Attempting automatic PostgreSQL credential repair for existing volume..."
    $repairOutput = docker compose @ComposeArgs exec -T postgres sh -lc $repairScript 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Automatic PostgreSQL credential repair failed."
        if ($repairOutput) {
            $repairOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
        }
        return $false
    }

    Write-Success "PostgreSQL credentials reconciled with .env values."
    return $true
}

function Invoke-ComposeAuthRecoveryAndRetry {
    param([string[]]$ComposeArgs)

    if (-not (Test-ComposePostgresAuthFailure -ComposeArgs $ComposeArgs)) {
        return $false
    }

    if (-not (Invoke-ComposePostgresCredentialRepair -ComposeArgs $ComposeArgs)) {
        return $false
    }

    Write-Info "Retrying backend startup after PostgreSQL credential repair..."
    $retryOutput = docker compose @ComposeArgs up -d backend 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Backend retry failed."
        if ($retryOutput) {
            $retryOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
        }
        return $false
    }

    return (Wait-ForComposeHealthy -ServiceName "backend" -TimeoutSeconds 90)
}

function Test-SingleModePostgresAuthFailure {
        param([int]$Tail = 200)

        $appLogs = docker logs --tail $Tail $CONTAINER_NAME 2>&1
        if (-not $appLogs) {
                return $false
        }

        $appText = ($appLogs | Out-String)
        return ($appText -match 'password authentication failed for user' -or $appText -match 'FATAL:\s+password authentication failed')
}

function Invoke-SingleModePostgresCredentialRepair {
        $pgUser = Get-EnvVarValue -Name "POSTGRES_USER"
        $pgPassword = Get-EnvVarValue -Name "POSTGRES_PASSWORD"
        $pgDb = Get-EnvVarValue -Name "POSTGRES_DB"

        if (-not (Test-SafePostgresIdentifier -Value $pgUser) -or -not (Test-SafePostgresIdentifier -Value $pgDb)) {
                Write-Warning "Skipping automatic single-mode PostgreSQL credential repair: unsupported POSTGRES_USER/POSTGRES_DB format."
                return $false
        }

        if ([string]::IsNullOrWhiteSpace($pgPassword)) {
                Write-Warning "Skipping automatic single-mode PostgreSQL credential repair: POSTGRES_PASSWORD is empty."
                return $false
        }

        $passwordSql = $pgPassword -replace "'", "''"
        $repairScript = @"
set -e
ADMIN_USER=""
PGDATA_DIR="`${PGDATA:-/var/lib/postgresql/data/pgdata}"
HBA_FILE="`$PGDATA_DIR/pg_hba.conf"
HBA_BACKUP=""

restore_hba() {
    if [ -n "`$HBA_BACKUP" ] && [ -f "`$HBA_BACKUP" ]; then
        cp "`$HBA_BACKUP" "`$HBA_FILE"
        rm -f "`$HBA_BACKUP"
        kill -HUP 1 >/dev/null 2>&1 || true
    fi
}

trap restore_hba EXIT

for candidate in "$pgUser" postgres; do
    if psql -U "`$candidate" -d postgres -tAc "SELECT 1" >/dev/null 2>&1; then
        ADMIN_USER="`$candidate"
        break
    fi
done

if [ -z "`$ADMIN_USER" ] && [ -f "`$HBA_FILE" ]; then
    HBA_BACKUP="`$HBA_FILE.sms-repair.bak"
    cp "`$HBA_FILE" "`$HBA_BACKUP"
    {
        echo "local all all trust"
        echo "host all all 127.0.0.1/32 trust"
        echo "host all all ::1/128 trust"
        cat "`$HBA_BACKUP"
    } > "`$HBA_FILE"
    kill -HUP 1 >/dev/null 2>&1 || true

    if psql -U "$pgUser" -d postgres -tAc "SELECT 1" >/dev/null 2>&1; then
        ADMIN_USER="$pgUser"
    fi
fi

if [ -z "`$ADMIN_USER" ]; then
    echo "Unable to find an accessible administrative PostgreSQL role for repair."
    exit 1
fi

if ! psql -U "`$ADMIN_USER" -d postgres -tAc "SELECT 1 FROM pg_roles WHERE rolname='$pgUser'" | grep -q 1; then
    psql -U "`$ADMIN_USER" -d postgres -v ON_ERROR_STOP=1 -c "CREATE ROLE $pgUser LOGIN PASSWORD '$passwordSql';" >/dev/null
fi

psql -U "`$ADMIN_USER" -d postgres -v ON_ERROR_STOP=1 -c "ALTER ROLE $pgUser WITH LOGIN PASSWORD '$passwordSql';" >/dev/null
if ! psql -U "`$ADMIN_USER" -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='$pgDb'" | grep -q 1; then
    createdb -U "`$ADMIN_USER" -O $pgUser $pgDb
fi
"@

        Write-Warning "Attempting automatic single-mode PostgreSQL credential repair for existing volume..."
        $repairOutput = docker exec sms-postgres sh -lc $repairScript 2>&1
        if ($LASTEXITCODE -ne 0) {
                Write-Warning "Automatic single-mode PostgreSQL credential repair failed."
                if ($repairOutput) {
                        $repairOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
                }
                return $false
        }

        Write-Success "Single-mode PostgreSQL credentials reconciled with .env values."
        return $true
}

function Invoke-SingleModeAuthRecoveryAndRetry {
        if (-not (Test-SingleModePostgresAuthFailure)) {
                return $false
        }

        if (-not (Invoke-SingleModePostgresCredentialRepair)) {
                return $false
        }

        Write-Info "Retrying single-image backend startup after PostgreSQL credential repair..."
        docker restart $CONTAINER_NAME 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
                Write-Warning "Failed to restart single-image container after credential repair."
                return $false
        }

        return (Wait-ForHealthy -TimeoutSeconds 90)
}

function Show-ComposeFailureDiagnostics {
    param(
        [string[]]$ComposeArgs,
        [int]$BackendTail = 120
    )

    Write-Warning "Collecting Docker Compose diagnostics..."

    $composePs = docker compose @ComposeArgs ps 2>&1
    if ($composePs) {
        Write-Host "Compose services:" -ForegroundColor Yellow
        $composePs | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
    }

    $backendLogs = docker compose @ComposeArgs logs --tail $BackendTail backend 2>&1
    if ($backendLogs) {
        Write-Host "Backend logs (tail):" -ForegroundColor Yellow
        $backendLogs | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
    }

    $postgresLogs = docker compose @ComposeArgs logs --tail 80 postgres 2>&1
    if ($postgresLogs) {
        Write-Host "PostgreSQL logs (tail):" -ForegroundColor Yellow
        $postgresLogs | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
    }

    $backendText = ($backendLogs | Out-String)
    if ($backendText -match "sslmode=require|SSL|password authentication failed|database .* does not exist|connection refused|could not translate host name") {
        Write-Warning "Detected PostgreSQL connectivity/authentication issue."
        Write-Info "For internal postgres profile, use POSTGRES_SSLMODE=disable (or prefer)."
        Write-Info "If postgres volume already exists, credentials are fixed from first initialization."
        Write-Info "Ensure POSTGRES_USER/POSTGRES_PASSWORD/POSTGRES_DB in .env match the existing DB volume."
    }
}

function New-SecureRandomString {
    # Get-Random uses System.Random, which is not cryptographically secure and is
    # predictable if an attacker learns its seed/state. SECRET_KEY signs JWTs, so
    # it needs a CSPRNG. RandomNumberGenerator works on both Windows PowerShell 5.1
    # and PowerShell 7+.
    param(
        [int]$Length,
        [string]$Charset = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    )
    $bytes = [byte[]]::new($Length)
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($bytes)
    } finally {
        $rng.Dispose()
    }
    -join ($bytes | ForEach-Object { $Charset[$_ % $Charset.Length] })
}

function Sync-InstallerDatabaseChoice {
    <#
    .SYNOPSIS
        Carries the database choice of the installer's wizard into config\.env.

    .DESCRIPTION
        The wizard writes its choice (this PC's own database, or a PostgreSQL server) to
        "<installation folder>\.env" (SMS_Installer.iss, WritePostgresEnv). This script works
        with "<installation folder>\config\.env" and never read the other file, so until
        v1.18.73 a new installation ran on its own SQLite database whatever the wizard was told.

        - A new installation (config\.env was made in this run): the wizard's choice is written
          into config\.env. Outcome "applied".
        - An installation that already has a config\.env keeps the database it runs on: its
          records are there, and a switch would look as if they were gone. When the wizard's
          file names another database, nothing is changed and the outcome is "differs", for
          the caller to say so.
        - The same database in both, no file of the wizard, or one without an engine it
          knows: "same" or "none".

        Takes the two paths and changes nothing else, so that it can be tried on a folder of
        two files (src/backend/tests/test_installer_database_choice.py).
    #>
    param(
        [Parameter(Mandatory)][string]$InstallerEnvPath,
        [Parameter(Mandatory)][string]$ConfigEnvPath,
        [switch]$FreshInstallation
    )

    $keys = @(
        'SMS_DATABASE_PROFILE', 'DATABASE_ENGINE', 'DATABASE_URL',
        'POSTGRES_HOST', 'POSTGRES_PORT', 'POSTGRES_DB', 'POSTGRES_USER', 'POSTGRES_PASSWORD', 'POSTGRES_SSLMODE'
    )
    $result = [pscustomobject]@{ Outcome = 'none'; Chosen = ''; Running = '' }
    if (-not (Test-Path -LiteralPath $InstallerEnvPath) -or -not (Test-Path -LiteralPath $ConfigEnvPath)) {
        return $result
    }

    $readChoice = {
        param([string]$Path)
        $found = [ordered]@{}
        foreach ($line in @(Get-Content -LiteralPath $Path)) {
            if ($line -match '^\s*([A-Z_]+)\s*=\s*(.*?)\s*$' -and $keys -contains $Matches[1]) {
                $found[$Matches[1]] = $Matches[2]
            }
        }
        return $found
    }
    $chosen = & $readChoice $InstallerEnvPath
    $running = & $readChoice $ConfigEnvPath

    $engine = "$($chosen['DATABASE_ENGINE'])".Trim().ToLower()
    if ($engine -notin @('sqlite', 'postgresql')) {
        return $result
    }
    $describe = {
        param($settings)
        $name = "$($settings['DATABASE_ENGINE'])".Trim().ToLower()
        if ($name -eq 'postgresql') { return "PostgreSQL at $($settings['POSTGRES_HOST']):$($settings['POSTGRES_PORT'])/$($settings['POSTGRES_DB'])" }
        if ($name -eq 'sqlite') { return 'this installation''s own SQLite database' }
        return 'no database setting'
    }
    $result.Chosen = & $describe $chosen
    $result.Running = & $describe $running

    # The same choice: the same engine and, for PostgreSQL, the same server, database and user.
    # The password is not compared: one that was changed in config\.env since is the newer.
    $compared = if ($engine -eq 'postgresql') {
        @('DATABASE_ENGINE', 'POSTGRES_HOST', 'POSTGRES_PORT', 'POSTGRES_DB', 'POSTGRES_USER')
    } else {
        @('DATABASE_ENGINE')
    }
    $same = $true
    foreach ($key in $compared) {
        if ("$($chosen[$key])".Trim().ToLower() -ne "$($running[$key])".Trim().ToLower()) { $same = $false }
    }
    if ($same) {
        $result.Outcome = 'same'
        return $result
    }
    if (-not $FreshInstallation) {
        $result.Outcome = 'differs'
        return $result
    }

    $lines = [System.Collections.Generic.List[string]]::new()
    foreach ($line in @(Get-Content -LiteralPath $ConfigEnvPath)) { $lines.Add($line) }
    foreach ($key in $chosen.Keys) {
        $index = -1
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match "^\s*$key\s*=") { $index = $i; break }
        }
        if ($index -ge 0) { $lines[$index] = "$key=$($chosen[$key])" } else { $lines.Add("$key=$($chosen[$key])") }
    }
    Set-Content -LiteralPath $ConfigEnvPath -Value $lines
    $result.Outcome = 'applied'
    return $result
}

function Initialize-EnvironmentFiles {
    Write-Info "Checking environment configuration..."

    $configured = $false
    $secretKey = New-SecureRandomString -Length 64 -Charset "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
    $postgresPassword = New-SecureRandomString -Length 32

    # Root .env
    $rootEnvExistedBefore = Test-Path $ROOT_ENV
    if (-not $rootEnvExistedBefore) {
        if (Test-Path $ROOT_ENV_EXAMPLE) {
            Write-Info "Creating root .env from template..."
            $envContent = Get-Content $ROOT_ENV_EXAMPLE -Raw
            $envContent = $envContent -replace 'SECRET_KEY=.*', "SECRET_KEY=$secretKey"
            # The template's admin password is a public placeholder (the repo is public)
            $adminPassword = (New-SecureRandomString -Length 20) + 'aA1!'  # satisfy upper/lower/digit/symbol rules
            $envContent = $envContent -replace '(?m)^DEFAULT_ADMIN_PASSWORD=.*$', "DEFAULT_ADMIN_PASSWORD=$adminPassword"
            $envContent = $envContent -replace 'VERSION=.*', "VERSION=$VERSION"
            $envContent = $envContent -replace 'SMS_DEPLOYMENT_MODE=.*', "SMS_DEPLOYMENT_MODE=single"
            $envContent = $envContent -replace 'SMS_DATABASE_PROFILE=.*', "SMS_DATABASE_PROFILE=local"
            $envContent = $envContent -replace 'DATABASE_ENGINE=.*', "DATABASE_ENGINE=sqlite"
            $envContent = $envContent -replace 'DATABASE_URL=.*', "DATABASE_URL=sqlite:////data/student_management.db"
            Set-Content -Path $ROOT_ENV -Value $envContent
            Write-Success "Root .env created with secure SECRET_KEY (single-image + local SQLite)"
            # On the console only. Write-Info also writes to DOCKER_INSTALL.log when the installer
            # runs this script (-Silent), and a password does not belong in a log: the log gets
            # the address and where the password is kept.
            $adminEmail = if ($envContent -match '(?m)^DEFAULT_ADMIN_EMAIL=(.*)$') { $Matches[1].Trim() } else { 'admin' }
            Write-Host "ℹ Initial admin login: $adminEmail / $adminPassword  (stored in config\.env; change it after first login)" -ForegroundColor Cyan
            if ($Silent) { Write-InstallerLog "INFO: Initial admin login: $adminEmail; the password is DEFAULT_ADMIN_PASSWORD in config\.env (change it after first login)" }
            $configured = $true
        } else {
            Write-Warning ".env.example not found, creating minimal .env..."
            # Minimal .env for fresh install: single image + local SQLite.
            $minimalEnv = @"
VERSION=$VERSION
SECRET_KEY=$secretKey
AUTH_ENABLED=True
AUTH_MODE=strict
DEFAULT_ADMIN_EMAIL=admin@example.com
DEFAULT_ADMIN_PASSWORD=$((New-SecureRandomString -Length 20) + 'aA1!')
DEFAULT_ADMIN_FULL_NAME=System Administrator
DEFAULT_ADMIN_FORCE_RESET=False
SMS_DEPLOYMENT_MODE=single
SMS_DATABASE_PROFILE=local
DATABASE_ENGINE=sqlite
DATABASE_URL=sqlite:////data/student_management.db
"@
            Set-Content -Path $ROOT_ENV -Value $minimalEnv
            Write-Success "Minimal .env created (single-image + local SQLite)"
            $configured = $true
        }
    } else {
        # Verify SECRET_KEY is secure
        $rootContent = Get-Content $ROOT_ENV -Raw
        if ($rootContent -match 'SECRET_KEY=(.+)') {
            $existingKey = $matches[1].Trim()
            if ($existingKey.Length -lt 32 -or $existingKey.ToLower().Contains("change")) {
                Write-Warning "Insecure SECRET_KEY detected, updating..."
                $rootContent = $rootContent -replace 'SECRET_KEY=.*', "SECRET_KEY=$secretKey"
                Set-Content -Path $ROOT_ENV -Value $rootContent
                Write-Success "SECRET_KEY updated"
                $configured = $true
            } else {
                $secretKey = $existingKey
            }
        }

        # ====== Deployment mode defaults ======
        Write-Debug "Validating deployment mode in .env..."
        $mode = Get-EnvVarValue -Name "SMS_DEPLOYMENT_MODE"
        if (-not $mode) {
            Write-Info "Adding SMS_DEPLOYMENT_MODE=single"
            $rootContent = $rootContent + "`nSMS_DEPLOYMENT_MODE=single`n"
            Set-Content -Path $ROOT_ENV -Value $rootContent
            $configured = $true
            $mode = "single"
        }

        # ====== Database engine policy by deployment mode ======
        Write-Debug "Validating .env DATABASE_ENGINE setting..."
        $dbEngine = Get-EnvVarValue -Name "DATABASE_ENGINE"
        $normalizedMode = if ($mode) { $mode.Trim().ToLower() } else { "single" }

        if ($normalizedMode -eq "split") {
            if (-not $dbEngine) {
                Write-Warning ".env is missing DATABASE_ENGINE setting"
                Write-Info "Adding DATABASE_ENGINE=postgresql for split mode"
                $rootContent = $rootContent + "`nDATABASE_ENGINE=postgresql`n"
                Set-Content -Path $ROOT_ENV -Value $rootContent
                $configured = $true
            } elseif ($dbEngine -ne "postgresql") {
                Write-Warning ".env has invalid DATABASE_ENGINE for split mode: $dbEngine"
                Write-Info "Correcting to: DATABASE_ENGINE=postgresql"
                $rootContent = $rootContent -replace 'DATABASE_ENGINE=.*', "DATABASE_ENGINE=postgresql"
                Set-Content -Path $ROOT_ENV -Value $rootContent
                $configured = $true
            }
        } else {
            if (-not $dbEngine) {
                Write-Info "Adding DATABASE_ENGINE=sqlite for single-image mode (secure local default)"
                $rootContent = $rootContent + "`nDATABASE_ENGINE=sqlite`n"
                Set-Content -Path $ROOT_ENV -Value $rootContent
                $configured = $true
            } elseif ($dbEngine -ne "postgresql" -and $dbEngine -ne "sqlite") {
                Write-Warning ".env has invalid DATABASE_ENGINE for single-image mode: $dbEngine"
                Write-Info "Correcting to: DATABASE_ENGINE=sqlite"
                $rootContent = $rootContent -replace 'DATABASE_ENGINE=.*', "DATABASE_ENGINE=sqlite"
                Set-Content -Path $ROOT_ENV -Value $rootContent
                $configured = $true
            }
        }
        # ====== END database policy ======
    }

    # The database the installer's wizard was told (an installed copy only; see the function).
    if ($_isInstalledLayout) {
        $wizard = Sync-InstallerDatabaseChoice -InstallerEnvPath (Join-Path $PROJECT_ROOT ".env") `
            -ConfigEnvPath $ROOT_ENV -FreshInstallation:(-not $rootEnvExistedBefore)
        if ($wizard.Outcome -eq 'applied') {
            Write-Success "Database chosen in the installer: $($wizard.Chosen) (written to config\.env)"
            $configured = $true
        } elseif ($wizard.Outcome -eq 'differs') {
            Write-Warning "The installer was told: $($wizard.Chosen). This installation runs on: $($wizard.Running)."
            Write-Warning "Nothing was changed: its records are where it runs. To move to the other database, back up first, then set the database lines in config\.env and start again."
        }
    }

    # Ensure DATABASE_URL is available/normalized for PostgreSQL deployments
    $dbUrl = Get-EnvVarValue -Name "DATABASE_URL"
    $deploymentMode = Get-DeploymentMode
    $currentDbEngine = Get-EnvVarValue -Name "DATABASE_ENGINE"
    $pgHost = Get-EnvVarValue -Name "POSTGRES_HOST"
    $pgPort = Get-EnvVarValue -Name "POSTGRES_PORT"
    $pgUser = Get-EnvVarValue -Name "POSTGRES_USER"
    $pgPassword = Get-EnvVarValue -Name "POSTGRES_PASSWORD"
    $pgDb = Get-EnvVarValue -Name "POSTGRES_DB"
    $pgSslMode = Get-EnvVarValue -Name "POSTGRES_SSLMODE"

    # Database profile selection for installer deployments:
    # - local  => SQLite in local Docker volume (default, safest)
    # - remote => PostgreSQL (remote/internal), using explicit credentials
    #
    # IMPORTANT (upgrade safety):
    # If .env already exists and clearly points to PostgreSQL,
    # infer/keep remote profile instead of defaulting to local.
    $existingEngine = if ($currentDbEngine) { $currentDbEngine.Trim().ToLower() } else { "" }
    $existingDbUrl = if ($dbUrl) { $dbUrl.Trim().ToLower() } else { "" }
    $existingLooksPostgres = ($existingEngine -eq "postgresql" -or $existingDbUrl.StartsWith("postgresql"))

    $dbProfile = Get-EnvVarValue -Name "SMS_DATABASE_PROFILE"
    if ([string]::IsNullOrWhiteSpace($dbProfile)) {
        $safeLocalHosts = @("", "localhost", "127.0.0.1", "::1", "postgres", "postgresql", "sms-postgres")
        $normalizedPgHostForInference = if ($pgHost) { $pgHost.Trim().ToLower() } else { "" }
        $hasPlaceholderPgPassword = if ($pgPassword) { $pgPassword.Trim().ToUpper().Contains("CHANGE_ME") } else { $true }
        $looksLocalPostgresBootstrap = ($safeLocalHosts -contains $normalizedPgHostForInference) -or $hasPlaceholderPgPassword

        # An update never changes the database: only a first, unattended installation falls back to
        # local SQLite from placeholder-looking PostgreSQL settings. The update from the page runs
        # -Update -Silent (plan todo 88).
        $unattendedInstall = $Silent -and -not ($Update -or $UpdateClean)
        if ($existingLooksPostgres -and -not ($unattendedInstall -and $looksLocalPostgresBootstrap)) {
            $dbProfile = "remote"
            Set-RootEnvVarValue -Name "SMS_DATABASE_PROFILE" -Value $dbProfile
            Write-Info "SMS_DATABASE_PROFILE inferred as remote from existing PostgreSQL configuration."
            $configured = $true
        } elseif ($Silent) {
            $dbProfile = "local"
            Set-RootEnvVarValue -Name "SMS_DATABASE_PROFILE" -Value $dbProfile
            if ($existingLooksPostgres -and $looksLocalPostgresBootstrap) {
                Write-Warning "Detected local/placeholder PostgreSQL settings with missing SMS_DATABASE_PROFILE; defaulting to secure local mode for unattended install."
            } else {
                Write-Info "SMS_DATABASE_PROFILE not set. Defaulting to secure local mode for unattended install."
            }
            $configured = $true
        } else {
            Write-Host ""
            Write-Host "Database setup" -ForegroundColor Cyan
            Write-Host "  [L] Local SQLite (recommended default)" -ForegroundColor White
            Write-Host "  [R] Remote PostgreSQL (you will enter credentials)" -ForegroundColor White
            $choice = Read-Host "Select database mode [L/R] (default L)"
            if ($choice -and $choice.Trim().ToLower().StartsWith("r")) {
                $dbProfile = "remote"
            } else {
                $dbProfile = "local"
            }
            Set-RootEnvVarValue -Name "SMS_DATABASE_PROFILE" -Value $dbProfile
            $configured = $true
        }
    }

    $dbProfile = $dbProfile.Trim().ToLower()
    if ($dbProfile -ne "local" -and $dbProfile -ne "remote") {
        Write-Warning "Unknown SMS_DATABASE_PROFILE '$dbProfile'. Falling back to local SQLite mode."
        $dbProfile = "local"
        Set-RootEnvVarValue -Name "SMS_DATABASE_PROFILE" -Value $dbProfile
        $configured = $true
    }

    # Auto-correct legacy drift from older installer behavior where profile was
    # set to local even though preserved POSTGRES_* values indicate remote usage.
    if ($dbProfile -eq "local") {
        $safeLocalHosts = @("", "localhost", "127.0.0.1", "postgres", "postgresql", "sms-postgres")
        $normalizedPgHost = if ($pgHost) { $pgHost.Trim().ToLower() } else { "" }
        $hasRemoteCredentialShape = (
            -not [string]::IsNullOrWhiteSpace($pgHost) -and
            -not ($safeLocalHosts -contains $normalizedPgHost) -and
            -not [string]::IsNullOrWhiteSpace($pgUser) -and
            -not [string]::IsNullOrWhiteSpace($pgPassword) -and
            -not [string]::IsNullOrWhiteSpace($pgDb)
        )

        if ($hasRemoteCredentialShape) {
            Write-Warning "Detected PostgreSQL upgrade profile drift. Switching SMS_DATABASE_PROFILE to remote."
            $dbProfile = "remote"
            Set-RootEnvVarValue -Name "SMS_DATABASE_PROFILE" -Value $dbProfile
            $configured = $true
        }
    }

    if ($dbProfile -eq "local") {
        $localDbUrl = "sqlite:////data/student_management.db"
        if ($currentDbEngine -ne "sqlite") {
            Set-RootEnvVarValue -Name "DATABASE_ENGINE" -Value "sqlite"
            $currentDbEngine = "sqlite"
            $configured = $true
        }
        if ($dbUrl -ne $localDbUrl) {
            Set-RootEnvVarValue -Name "DATABASE_URL" -Value $localDbUrl
            $dbUrl = $localDbUrl
            $configured = $true
        }
        Write-Success "Database profile active: local SQLite"
    } else {
        if ($currentDbEngine -ne "postgresql") {
            Set-RootEnvVarValue -Name "DATABASE_ENGINE" -Value "postgresql"
            $currentDbEngine = "postgresql"
            $configured = $true
        }

        if ([string]::IsNullOrWhiteSpace($pgHost) -and -not $Silent) {
            $pgHost = Read-Host "Remote PostgreSQL host"
        }
        if ([string]::IsNullOrWhiteSpace($pgPort) -and -not $Silent) {
            $pgPort = Read-Host "Remote PostgreSQL port (default 5432)"
        }
        if ([string]::IsNullOrWhiteSpace($pgDb) -and -not $Silent) {
            $pgDb = Read-Host "Remote PostgreSQL database name"
        }
        if ([string]::IsNullOrWhiteSpace($pgUser) -and -not $Silent) {
            $pgUser = Read-Host "Remote PostgreSQL username"
        }
        if ([string]::IsNullOrWhiteSpace($pgPassword) -and -not $Silent) {
            $securePgPassword = Read-Host "Remote PostgreSQL password" -AsSecureString
            $pgPassword = [System.Net.NetworkCredential]::new("", $securePgPassword).Password
        }

        if ([string]::IsNullOrWhiteSpace($pgPort)) {
            $pgPort = "5432"
        }
        if ([string]::IsNullOrWhiteSpace($pgSslMode)) {
            $pgSslMode = "prefer"
        }

        if ([string]::IsNullOrWhiteSpace($pgHost) -or [string]::IsNullOrWhiteSpace($pgDb) -or [string]::IsNullOrWhiteSpace($pgUser) -or [string]::IsNullOrWhiteSpace($pgPassword)) {
            Write-Error-Message "Remote database profile selected but POSTGRES credentials are incomplete."
            Write-Info "Provide POSTGRES_HOST, POSTGRES_PORT, POSTGRES_DB, POSTGRES_USER, POSTGRES_PASSWORD in .env or rerun interactively."
            return $false
        }

        Set-RootEnvVarValue -Name "POSTGRES_HOST" -Value $pgHost
        Set-RootEnvVarValue -Name "POSTGRES_PORT" -Value $pgPort
        Set-RootEnvVarValue -Name "POSTGRES_DB" -Value $pgDb
        Set-RootEnvVarValue -Name "POSTGRES_USER" -Value $pgUser
        Set-RootEnvVarValue -Name "POSTGRES_PASSWORD" -Value $pgPassword
        Set-RootEnvVarValue -Name "POSTGRES_SSLMODE" -Value $pgSslMode

        $remoteDbUrl = New-PostgresDatabaseUrl -DbHost $pgHost -Port $pgPort -User $pgUser -Password $pgPassword -Database $pgDb -SslMode $pgSslMode
        if ($dbUrl -ne $remoteDbUrl) {
            Set-RootEnvVarValue -Name "DATABASE_URL" -Value $remoteDbUrl
            $dbUrl = $remoteDbUrl
            $configured = $true
        }

        Write-Success "Database profile active: remote PostgreSQL ($pgHost`:$pgPort/$pgDb)"
    }

    if ($currentDbEngine -eq "postgresql" -and $pgHost -and $pgPort -and $pgUser -and $pgPassword -and $pgDb) {
        # Keep compatibility with legacy auto-generated URLs while fixing URI encoding
        # for credentials that contain reserved characters.
        $rawDbUrl = "postgresql://$pgUser`:$pgPassword@$pgHost`:$pgPort/$pgDb"
        $encodedDbUrl = New-PostgresDatabaseUrl -DbHost $pgHost -Port $pgPort -User $pgUser -Password $pgPassword -Database $pgDb -SslMode $pgSslMode

        $needsUrlWrite = $false
        $writeReason = $null

        if (-not $dbUrl) {
            $dbUrl = $encodedDbUrl
            $needsUrlWrite = $true
            $writeReason = "DATABASE_URL generated from POSTGRES_* settings"
        } elseif ($dbUrl -eq $rawDbUrl -and $rawDbUrl -ne $encodedDbUrl) {
            $dbUrl = $encodedDbUrl
            $needsUrlWrite = $true
            $writeReason = "DATABASE_URL normalized from legacy raw format"
        }

        if ($needsUrlWrite) {
            $rootContent = Get-Content $ROOT_ENV -Raw
            if ($rootContent -match 'DATABASE_URL=.*') {
                $rootContent = $rootContent -replace 'DATABASE_URL=.*', "DATABASE_URL=$dbUrl"
            } else {
                $rootContent = $rootContent + "`nDATABASE_URL=$dbUrl`n"
            }
            Set-Content -Path $ROOT_ENV -Value $rootContent
            Write-Success $writeReason
            $configured = $true
        }
    } elseif ($deploymentMode -eq "split" -or $currentDbEngine -eq "postgresql") {
        if (-not $dbUrl) {
            Write-Error-Message "DATABASE_URL is required when DATABASE_ENGINE=postgresql or split mode is enabled"
            Write-Info "Set DATABASE_URL or POSTGRES_* variables in .env and re-run"
            return $false
        }
    }

    # Backend .env
    if (-not (Test-Path $BACKEND_ENV)) {
        if (Test-Path $BACKEND_ENV_EXAMPLE) {
            Write-Info "Creating backend .env from template..."
            $envContent = Get-Content $BACKEND_ENV_EXAMPLE -Raw
            $envContent = $envContent -replace 'SECRET_KEY=your-secret-key-change-this-in-production.*', "SECRET_KEY=$secretKey"
            $envContent = $envContent -replace 'POSTGRES_PASSWORD=.*', "POSTGRES_PASSWORD=$postgresPassword"
            Set-Content -Path $BACKEND_ENV -Value $envContent
            Write-Success "Backend .env created with matching SECRET_KEY"
            $configured = $true
        }
    } else {
        # Verify SECRET_KEY matches
        $backendContent = Get-Content $BACKEND_ENV -Raw
        if ($backendContent -match 'SECRET_KEY=(.+)') {
            $existingKey = $matches[1].Trim()
            if ($existingKey.Length -lt 32 -or $existingKey.ToLower().Contains("change")) {
                Write-Warning "Updating backend SECRET_KEY to match..."
                $backendContent = $backendContent -replace 'SECRET_KEY=.*', "SECRET_KEY=$secretKey"
                Set-Content -Path $BACKEND_ENV -Value $backendContent
                Write-Success "Backend SECRET_KEY updated"
                $configured = $true
            }
        }
    }

    if ($configured) {
        Write-Host ""
        # Show what is actually configured (first-run setup generates a random password)
        $envAdmin = @{}
        if (Test-Path $ROOT_ENV) {
            foreach ($line in Get-Content $ROOT_ENV) {
                if ($line -match '^\s*(DEFAULT_ADMIN_EMAIL|DEFAULT_ADMIN_PASSWORD)\s*=\s*(.*)$') { $envAdmin[$Matches[1]] = $Matches[2].Trim() }
            }
        }
        Write-Info "Default admin credentials (from config\.env):"
        Write-Host "  Email:    $($envAdmin['DEFAULT_ADMIN_EMAIL'])" -ForegroundColor White
        Write-Host "  Password: $($envAdmin['DEFAULT_ADMIN_PASSWORD'])" -ForegroundColor White
        Write-Warning "Change password after first login in Control Panel -> Maintenance"
        Write-Host ""
    }

    return $true
}

function Get-ContainerStatus {
    $container = docker ps -a --filter "name=^${CONTAINER_NAME}$" --format "{{.ID}}\t{{.Status}}\t{{.Ports}}" 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($container)) {
        return $null
    }

    $parts = $container -split '\t'
    $status = $parts[1]

    return @{
        ID = $parts[0]
        Status = $status
        IsRunning = $status -match '^Up '
        IsHealthy = $status -match '\(healthy\)'
        Ports = if ($parts.Count -gt 2) { $parts[2] } else { "" }
    }
}

function Backup-Database {
    param(
        [string]$Reason = "manual"
    )

    Write-Info "Creating database backup ($Reason)..."

    if (-not (Test-Path $BACKUPS_DIR)) {
        New-Item -ItemType Directory -Path $BACKUPS_DIR -Force | Out-Null
    }

    # Check if volume exists and has data
    $null = docker volume inspect $VOLUME_NAME 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Volume '$VOLUME_NAME' does not exist yet - skipping backup (fresh installation)"
        return $true  # Not an error for fresh installs
    }

    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupName = "sms_backup_${timestamp}.db"
    $backupPath = Join-Path $BACKUPS_DIR $backupName

    try {
        $containerStatus = Get-ContainerStatus

        if ($containerStatus -and $containerStatus.IsRunning) {
            Write-Info "Backing up from running container..."
            # Check if database file exists first
            $null = docker exec $CONTAINER_NAME test -f /data/student_management.db 2>$null
            if ($LASTEXITCODE -ne 0) {
                Write-Warning "No database file found - skipping backup (fresh installation)"
                return $true  # Not an error for fresh installs
            }
            docker exec $CONTAINER_NAME sh -c "cp /data/student_management.db /data/backup_temp.db" 2>$null
            docker cp "${CONTAINER_NAME}:/data/backup_temp.db" $backupPath 2>$null
            docker exec $CONTAINER_NAME sh -c "rm -f /data/backup_temp.db" 2>$null
        } else {
            Write-Info "Backing up from Docker volume..."
            # Check if database exists in volume first
            $null = docker run --rm `
                -v ${VOLUME_NAME}:/data:ro `
                alpine:latest `
                test -f /data/student_management.db 2>$null

            if ($LASTEXITCODE -ne 0) {
                Write-Warning "No database file in volume - skipping backup (fresh installation)"
                return $true  # Not an error for fresh installs
            }

            docker run --rm `
                -v ${VOLUME_NAME}:/data:ro `
                -v "${BACKUPS_DIR}:/backups" `
                alpine:latest `
                sh -c "cp /data/student_management.db /backups/${backupName}" 2>$null
        }

        if ($LASTEXITCODE -ne 0 -or -not (Test-Path $backupPath)) {
            Write-Warning "Backup failed (may be first installation with no data yet)"
            return $true  # Don't fail the update for backup issues on fresh installs
        }

        $backupSize = (Get-Item $backupPath).Length
        if ($backupSize -lt 1KB) {
            Write-Warning "Backup file too small or empty (may be fresh installation)"
            Remove-Item $backupPath -Force -ErrorAction SilentlyContinue
            return $true  # Don't fail the update
        }

        $hash = (Get-FileHash -Path $backupPath -Algorithm SHA256).Hash.Substring(0, 8)
        $newBackupName = "sms_backup_${timestamp}_${hash}.db"
        Rename-Item -Path $backupPath -NewName $newBackupName -Force

        Write-Success "Backup created: $newBackupName ($('{0:N2}' -f ($backupSize / 1MB)) MB)"

        # Cleanup old backups
        $allBackups = Get-ChildItem -Path $BACKUPS_DIR -Filter "sms_backup_*.db" | Sort-Object LastWriteTime -Descending
        if ($allBackups.Count -gt $MAX_BACKUPS) {
            $toDelete = $allBackups | Select-Object -Skip $MAX_BACKUPS
            foreach ($old in $toDelete) {
                Write-Info "Removing old backup: $($old.Name)"
                Remove-Item $old.FullName -Force
            }
        }

        return $true
    }
    catch {
        Write-Error-Message "Backup failed: $_"
        return $false
    }
}

function Wait-ForHealthy {
    param([int]$TimeoutSeconds = 60)

    Write-Info "Waiting for application to start..."

    $elapsed = 0
    $checkInterval = 2

    while ($elapsed -lt $TimeoutSeconds) {
        Start-Sleep -Seconds $checkInterval
        $elapsed += $checkInterval

        $status = Get-ContainerStatus
        if (-not $status) {
            Write-Host "." -NoNewline
            continue
        }

        if ($status.IsHealthy) {
            Write-Host "`n"
            Write-Success "Application is healthy and ready!"

            $dbEngine = Get-EnvVarValue -Name "DATABASE_ENGINE"
            if ($dbEngine -and $dbEngine.Trim().ToLower() -eq "postgresql") {
                Write-Success "✓ PostgreSQL mode confirmed"
                return $true
            }

            # ====== PERSISTENCE FIX: Verify Database File in Volume ======
            # Ensure the SQLite database file is actually being persisted
            Write-Info "Verifying database persistence in volume..."
            $dbCheckOutput = docker exec $CONTAINER_NAME sh -c 'if [ -f /data/student_management.db ]; then ls -lh /data/student_management.db; else echo "DATABASE_NOT_FOUND"; fi' 2>&1

            if ($dbCheckOutput -contains "DATABASE_NOT_FOUND" -or $dbCheckOutput -match "DATABASE_NOT_FOUND") {
                Write-Warning "⚠️  Database file not found in persistent volume!"
                Write-Error-Message "This indicates a volume persistence issue on your Docker installation"
                Write-Info "Troubleshooting steps:"
                Write-Host "  1. Check if volume exists:  docker volume inspect sms_data"
                Write-Host "  2. Check volume contents:   docker run --rm -v sms_data:/vol alpine ls -lh /vol/"
                Write-Host "  3. Restart container:       .\DOCKER.ps1 -Restart"
                Write-Host "  4. See DATABASE_PERSISTENCE_FIX.md for detailed help"
                return $false
            } else {
                Write-Success "✓ Database file confirmed in persistent volume"
                if ($dbCheckOutput) {
                    Write-Debug "  $dbCheckOutput"
                }
            }
            # ====== END PERSISTENCE FIX ======

            return $true
        }

        if (-not $status.IsRunning) {
            Write-Host "`n"
            Write-Error-Message "Container stopped unexpectedly"
            Write-Info "Check logs with: .\DOCKER.ps1 -Logs"
            return $false
        }

        Write-Host "." -NoNewline
    }

    Write-Host "`n"
    Write-Error-Message "Timeout waiting for application"
    Write-Info "Check status: .\DOCKER.ps1 -Status"
    Write-Info "View logs: .\DOCKER.ps1 -Logs"
    return $false
}

function Get-MonitoringStatus {
    $prometheus = docker ps -q -f name=sms-prometheus 2>$null
    $grafana = docker ps -q -f name=sms-grafana 2>$null

    return @{
        PrometheusRunning = ($null -ne $prometheus -and $prometheus.Length -gt 0)
        GrafanaRunning = ($null -ne $grafana -and $grafana.Length -gt 0)
        IsRunning = (($null -ne $prometheus -and $prometheus.Length -gt 0) -and ($null -ne $grafana -and $grafana.Length -gt 0))
    }
}

function Start-MonitoringStack {
    param([int]$GrafanaPortOverride = $DEFAULT_GRAFANA_PORT)

    Write-Info "Starting monitoring stack..."

    $actualGrafanaPort = $GrafanaPortOverride
    if (Test-PortInUse -Port $actualGrafanaPort) {
        Write-Warning "Port $actualGrafanaPort is already in use"
        $availablePort = Find-AvailablePort -StartPort $actualGrafanaPort

        if ($null -eq $availablePort) {
            Write-Error-Message "Could not find available port for Grafana"
            return $false
        }

        $actualGrafanaPort = $availablePort
        Write-Info "Using alternative port for Grafana: $actualGrafanaPort"
    }

    Push-Location $PROJECT_ROOT
    try {
        $env:GRAFANA_PORT = $actualGrafanaPort
        docker compose -f $MONITORING_COMPOSE_FILE up -d 2>&1 | Out-Null

        if ($LASTEXITCODE -ne 0) {
            Write-Error-Message "Failed to start monitoring stack"
            return $false
        }

        Write-Success "Monitoring stack started"
        Write-Host ""
        Write-Host "  π“ Grafana:    http://localhost:$actualGrafanaPort (admin/admin)" -ForegroundColor Cyan
        Write-Host "  π” Prometheus: http://localhost:$DEFAULT_PROMETHEUS_PORT" -ForegroundColor Cyan
        Write-Host ""

        return $true
    }
    finally {
        Pop-Location
    }
}

function Stop-MonitoringStack {
    Write-Info "Stopping monitoring stack..."

    Push-Location $PROJECT_ROOT
    try {
        docker compose -f $MONITORING_COMPOSE_FILE down 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Monitoring stack stopped"
            return $true
        }
        return $false
    }
    finally {
        Pop-Location
    }
}

function Invoke-DockerCleanup {
    param([switch]$All, [switch]$Deep)

    Write-Header "Docker Cleanup"

    if (-not (Test-DockerAvailable)) {
        Write-Error-Message "Docker is not available"
        return 1
    }

    try {
        if ($Deep) {
            Write-Warning "Deep cleanup will remove ALL Docker build cache, stopped containers, and unused images"
            Write-Warning "This is safe but will require rebuilding images from scratch"
            Write-Host ""
            $confirm = Read-Host "Continue? (yes/no)"
            if ($confirm -ne "yes") {
                Write-Info "Cleanup cancelled"
                return 0
            }

            # SMS was running before the cleanup: it is brought back afterwards (see the end).
            $smsBefore = Get-ContainerStatus
            $script:SmsWasRunningBeforeCleanup = [bool]($smsBefore -and $smsBefore.IsRunning)

            Write-Info "Stopping all SMS containers..."
            docker stop $CONTAINER_NAME 2>$null | Out-Null
            docker rm $CONTAINER_NAME 2>$null | Out-Null

            Write-Info "Removing ALL build cache..."
            docker builder prune -af 2>$null | Out-Null

            Write-Info "Removing ALL stopped containers..."
            docker container prune -f 2>$null | Out-Null

            Write-Info "Removing ALL unused images..."
            docker image prune -af 2>$null | Out-Null

            Write-Info "Removing unused networks..."
            docker network prune -f 2>$null | Out-Null

            Write-Success "Deep cleanup completed"
            Write-Warning "Volume '$VOLUME_NAME' preserved (contains your data)"
        } else {
            Write-Info "Pruning stopped containers..."
            docker container prune -f 2>$null | Out-Null

            Write-Info "Pruning dangling images..."
            docker image prune -f 2>$null | Out-Null

            Write-Info "Pruning build cache..."
            docker builder prune -af --filter "until=1h" 2>$null | Out-Null

            if ($All) {
                Write-Info "Pruning unused networks..."
                docker network prune -f 2>$null | Out-Null
            }

            Write-Success "Docker cleanup completed"
        }

        # The way back. These cleanups are Docker's own and reach every project on this PC; the
        # SMS data in the volumes is kept. -Start builds the image again if it was removed and
        # recreates the container; -Update first makes a backup and rebuilds from the files
        # that are installed (the latest installed version).
        Write-Host ""
        Write-Info "Your data is kept (volume '$VOLUME_NAME'). To bring SMS back:"
        Write-Host "  .\DOCKER.ps1 -Start     # recreate the container (builds the image if it was removed)" -ForegroundColor White
        Write-Host "  .\DOCKER.ps1 -Update    # backup, rebuild from the installed version, start" -ForegroundColor White

        if ($Deep -and $script:SmsWasRunningBeforeCleanup) {
            Write-Host ""
            Write-Info "SMS was running before the cleanup: rebuilding and starting it again..."
            return Start-Application
        }

        return 0
    }
    catch {
        Write-Error-Message "Cleanup failed: $_"
        return 1
    }
}

# ============================================================================
# COMMAND HANDLERS
# ============================================================================

function Show-Help {
    Write-Header "SMS Docker Management - Help"
    Write-Host @"
USAGE:
  .\DOCKER.ps1 [COMMAND]

COMMANDS:
  -Install          First-time installation (checks Docker, creates env, builds image)
  -Start            Start application (default, builds if needed)
  -Stop             Stop application cleanly
  -Restart          Restart application
  -Update           Fast update (cached build + backup)
  -UpdateClean      Clean update (no-cache build + backup)
  -Status           Show application status
  -Logs             View application logs (follow mode)
  -Backup           Create manual database backup

MONITORING:
  -WithMonitoring   Start with monitoring stack (Grafana, Prometheus)
  -StopMonitoring   Stop monitoring stack only

MAINTENANCE:
  -Prune            Safe cleanup (stopped containers, cache, dangling images)
  -PruneAll         Safe cleanup + unused networks
  -DeepClean        Deep cleanup (removes ALL cache, requires rebuild)

EXAMPLES:
  .\DOCKER.ps1 -Install              # First-time setup
  .\DOCKER.ps1 -Start                # Start (default)
  .\DOCKER.ps1 -WithMonitoring       # Start with monitoring
  .\DOCKER.ps1 -Update               # Fast update
  .\DOCKER.ps1 -UpdateClean          # Clean update
  .\DOCKER.ps1 -Stop                 # Stop
  .\DOCKER.ps1 -Prune                # Cleanup
  .\DOCKER.ps1 -DeepClean            # Deep cleanup

ACCESS:
  Web Interface:  http://localhost:$PORT
  API Docs:       http://localhost:${PORT}/docs
  Control Panel:  http://localhost:${PORT}/control

For native development mode, use: .\NATIVE.ps1

"@
}

function New-DesktopShortcut {
    <#
    .SYNOPSIS
        Create Windows desktop shortcut for SMS Toggle
    #>
    Write-Host ""
    Write-Info "Setting up desktop shortcut..."

    $desktopPath = [Environment]::GetFolderPath("Desktop")
    # Use SMS_Manager.exe as the primary user-facing launcher (start/stop/status)
    $managerExe = Join-Path $PROJECT_ROOT "SMS_Manager.exe"
    $iconPath = Join-Path $PROJECT_ROOT "SMS_Toggle.ico"
    $shortcutPath = Join-Path $desktopPath "SMS Toggle.lnk"

    # Check if manager executable exists
    if (-not (Test-Path $managerExe)) {
        Write-Warning "SMS_Manager.exe not found - skipping shortcut creation"
        return $false
    }

    try {
        $WshShell = New-Object -ComObject WScript.Shell

        # Remove old shortcut if exists
        if (Test-Path $shortcutPath) {
            Remove-Item $shortcutPath -Force | Out-Null
        }

        # Create new shortcut
        $shortcut = $WshShell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $managerExe
        $shortcut.Arguments = ""
        $shortcut.WorkingDirectory = $PROJECT_ROOT
        $shortcut.Description = "Manage SMS Docker Application (Start/Stop)"

        # Use custom icon if available
        if (Test-Path $iconPath) {
            $shortcut.IconLocation = $iconPath
        } else {
            $shortcut.IconLocation = "shell32.dll,21"
        }

        $shortcut.Save()
        [System.Runtime.InteropServices.Marshal]::ReleaseComObject($WshShell) | Out-Null

        Write-Success "Desktop shortcut created: SMS Toggle"
        return $true
    }
    catch {
        Write-Warning "Failed to create desktop shortcut: $_"
        return $false
    }
}

function Start-Installation {
    if ($Silent) { Write-InstallerLog "Start-Installation called" }
    Write-Header "SMS Docker Installation"

    # Check prerequisites
    Write-Info "Checking prerequisites..."

    if (-not (Test-Administrator)) {
        Write-Warning "Not running as Administrator"
        Write-Info "Some operations may require elevated privileges"
    }

    # Check PowerShell version
    $psVersion = $PSVersionTable.PSVersion
    if ($psVersion -lt $MIN_POWERSHELL_VERSION) {
        Write-Error-Message "PowerShell $MIN_POWERSHELL_VERSION or higher required (found $psVersion)"
        return 1
    }
    Write-Success "PowerShell $psVersion"

    # Check Docker
    if (-not (Test-DockerAvailable)) {
        Write-Error-Message "Docker is not available"
        Write-Info "Please install Docker Desktop from: https://www.docker.com/products/docker-desktop"
        Write-Info "After installation, restart and run: .\DOCKER.ps1 -Install"
        return 1
    }

    $dockerVersion = Get-DockerVersion
    if ($dockerVersion -lt $MIN_DOCKER_VERSION) {
        Write-Warning "Docker version $dockerVersion is older than recommended $MIN_DOCKER_VERSION"
    } else {
        Write-Success "Docker $dockerVersion"
    }

    # Initialize environment files
    Write-Host ""
    if (-not (Initialize-EnvironmentFiles)) {
        Write-Error-Message "Environment setup failed"
        return 1
    }

    # Create directories
    Write-Host ""
    Write-Info "Creating application directories..."
    $directories = @(
        (Join-Path $PROJECT_ROOT "data"),
        (Join-Path $PROJECT_ROOT "data\.triggers"),
        (Join-Path $PROJECT_ROOT "backups"),
        (Join-Path $PROJECT_ROOT "logs")
    )

    foreach ($dir in $directories) {
        if (-not (Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            Write-Success "Created: $($dir.Replace($PROJECT_ROOT, '.'))"
        }
    }

    # Create Docker volume
    Write-Host ""
    Write-Info "Creating Docker volume..."
    $existingVolume = docker volume ls --format "{{.Name}}" | Where-Object { $_ -eq $VOLUME_NAME }
    if ($existingVolume) {
        Write-Info "Volume '$VOLUME_NAME' already exists"
    } else {
        docker volume create $VOLUME_NAME 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Volume '$VOLUME_NAME' created"
        } else {
            Write-Error-Message "Failed to create Docker volume"
            return 1
        }
    }

    # Build runtime artifacts
    Write-Host ""
    if (Use-ComposeMode) {
        Write-Info "Building Docker Compose runtime images (backend/frontend)..."

        if (-not (Test-Path $COMPOSE_BASE) -or -not (Test-Path $COMPOSE_PROD)) {
            Write-Error-Message "Compose files not found for installer runtime validation"
            return 1
        }

        Set-ComposeVolumeEnvironment
        Set-ComposeProfileEnvironment | Out-Null

        $composeArgs = @("-f", $COMPOSE_BASE, "-f", $COMPOSE_PROD)
        if (Test-Path $ROOT_ENV) {
            $composeArgs = @("--env-file", $ROOT_ENV) + $composeArgs
        }

        Push-Location $PROJECT_ROOT
        try {
            docker compose @composeArgs build backend frontend 2>&1 | Out-Null

            if ($LASTEXITCODE -ne 0) {
                Write-Error-Message "Compose image build failed"
                return 1
            }

            Write-Success "Compose runtime images built successfully"
        } finally {
            Pop-Location
        }
    }
    else {
        Write-Info "Building Docker image (this may take 5-10 minutes)..."
        Write-Info "Image tag: $IMAGE_TAG"

        $buildExitCode = Invoke-DockerBuildWithProgress -Tag $IMAGE_TAG -Dockerfile $DOCKERFILE_FULLSTACK -BuildContext $PROJECT_ROOT

        if ($buildExitCode -ne 0) {
            Write-Error-Message "Build failed (exit $buildExitCode)"
            return 1
        }

        Write-Success "Build completed: $IMAGE_TAG"
    }

    # Installation complete
    Write-Host ""
    Write-Header "Installation Complete!"
    Write-Host ""

    # Create desktop shortcut only if not suppressed (installer handles it)
    if (-not $NoShortcut) {
        New-DesktopShortcut | Out-Null
        Write-Info "Desktop shortcut created for quick Start/Stop access" -ForegroundColor Green
    }

    Write-Info "Next steps:"
    Write-Host "  1. Start application:  .\DOCKER.ps1 -Start" -ForegroundColor White
    Write-Host "  2. Access web app:     http://localhost:$PORT" -ForegroundColor White
    Write-Host "  3. Login:              DEFAULT_ADMIN_EMAIL / DEFAULT_ADMIN_PASSWORD from config\.env" -ForegroundColor White
    Write-Host "  4. Change password:    Control Panel -> Maintenance" -ForegroundColor White
    Write-Host ""

    # In silent mode, don't prompt and don't auto-start
    if ($Silent) {
        Write-Info "Silent mode: Installation complete. Run .\DOCKER.ps1 -Start to launch."
        return 0
    }

    $startNow = Read-Host "Start application now? (Y/n)"
    if ([string]::IsNullOrWhiteSpace($startNow) -or $startNow -match '^[Yy]') {
        return Start-Application
    }

    return 0
}

function Start-Application {
    if ($Silent) { Write-InstallerLog "Start-Application called" }
    Write-Header "Starting SMS Application"

    Write-DebugInfo "Current user: $(whoami)"
    Write-DebugInfo "Process ID: $PID"
    Write-DebugInfo "Script directory: $SCRIPT_DIR"
    Write-DebugInfo "Docker command availability: $(where.exe docker 2>&1)"

    if (-not (Test-DockerAvailable)) {
        Write-InstallerLog "START-APPLICATION FAILED: Docker not available" -IsError
        Write-Error-Message "Docker is not available"
        return 1
    }

    Write-DebugInfo "Docker available - proceeding with startup"

    # Initialize env files before evaluating runtime drift so installer-driven
    # credential changes can force a safe container recreation.
    Initialize-EnvironmentFiles | Out-Null

    # Check if already running
    $status = Get-ContainerStatus
    $withMonitoringBool = $false
    if ($null -ne $WithMonitoring -and $WithMonitoring) { $withMonitoringBool = $true }
    if ($status -and $status.IsRunning) {
        $remoteDriftSummary = Get-RemoteSingleImageDriftSummary -ContainerName $CONTAINER_NAME
        if ($remoteDriftSummary) {
            Write-Warning "Detected stale single-image runtime configuration. Recreating '$CONTAINER_NAME' to apply the remote PostgreSQL profile."
            Write-Info $remoteDriftSummary
            docker stop $CONTAINER_NAME 2>$null | Out-Null
            docker rm $CONTAINER_NAME 2>$null | Out-Null
            $status = $null
        } else {
            if ($status.IsHealthy) {
                Invoke-RemoteSingleImageObsoleteCleanup
                Write-Success "SMS is already running!"
                Show-AccessInfo -MonitoringEnabled:$withMonitoringBool
                return 0
            } else {
                Write-Info "SMS is starting up..."
                if (Wait-ForHealthy) {
                    Invoke-RemoteSingleImageObsoleteCleanup
                    Show-AccessInfo -MonitoringEnabled:$withMonitoringBool
                    return 0
                } else {
                    return 1
                }
            }
        }
    }

    # Check if image exists
    $imageExists = docker images -q $IMAGE_TAG 2>$null
    if (-not $imageExists) {
        Write-Info "Image not found, building..."
        Write-Info "This may take 5-10 minutes on first run..."

        $buildExitCode = Invoke-DockerBuildWithProgress -Tag $IMAGE_TAG -Dockerfile $DOCKERFILE_FULLSTACK -BuildContext $PROJECT_ROOT

        if ($buildExitCode -ne 0) {
            Write-Error-Message "Build failed"
            return 1
        }

        Write-Success "Build completed"
    }

    # Remove stopped container if exists
    if ($status -and -not $status.IsRunning) {
        docker rm $CONTAINER_NAME 2>$null | Out-Null
    }

    # One-time migration of legacy Docker volumes to canonical names
    # (handles project-name-prefixed legacy volumes from installer/compose contexts)
    Invoke-OneTimeVolumeMigration

    # Validate SECRET_KEY security for production deployments
    if (Test-Path $ROOT_ENV) {
        $envContent = Get-Content $ROOT_ENV -Raw
        if ($envContent -match 'SECRET_KEY=(.+)') {
            $currentKey = $matches[1].Trim()
            $envType = if ($envContent -match 'SMS_ENV=(.+)') { $matches[1].Trim() } else { "production" }

            if (-not (Test-SecretKeySecure -Key $currentKey -EnvType $envType)) {
                Write-Host ""
                Write-Error-Message "CRITICAL SECURITY ISSUE: Weak or default SECRET_KEY detected!"
                Write-Warning "This allows JWT token forgery and complete authentication bypass."
                Write-Host ""
                Write-Info "Generate a secure key:"
                Write-Host "  python -c `"import secrets; print(secrets.token_urlsafe(48))`"" -ForegroundColor Yellow
                Write-Host ""
                Write-Info "Update in .env file:"
                Write-Host "  SECRET_KEY=<generated_key>" -ForegroundColor Yellow
                Write-Host ""
                return 1
            }
            Write-Success "SECRET_KEY security validated"
        }
    }

    $useCompose = Use-ComposeMode
    if ($useCompose) {
        $dbEngine = Get-EnvVarValue -Name "DATABASE_ENGINE"
        if (-not $dbEngine -or $dbEngine -ne "postgresql") {
            Write-Error-Message "PostgreSQL-only mode enforced. Set DATABASE_ENGINE=postgresql in .env"
            return 1
        }

        $activeProfile = Set-ComposeProfileEnvironment
        if ($activeProfile) {
            Write-Info "Compose profile enabled: $activeProfile"
        }

        Write-Info "Detected PostgreSQL configuration - using Docker Compose (production overlay)"
        Set-ComposeVolumeEnvironment

        $env:FRONTEND_VERSION = $VERSION
        $dockerVersionString = Get-DockerVersionString
        if ($dockerVersionString) {
            $env:HOST_DOCKER_VERSION = $dockerVersionString
        }

        # docker-compose.yml's build args (VERSION/BUILD_DATE/VCS_REF) fall
        # back to "latest"/"unknown"/"unknown" unless these are set — .env's
        # own VERSION= is only written once on first-run setup and otherwise
        # drifts from the real VERSION file. Process env vars take priority
        # over --env-file for compose interpolation, so setting them here
        # keeps every build's baked-in VERSION label current.
        $env:VERSION = $VERSION
        $env:BUILD_DATE = (Get-Date -AsUTC -Format 'yyyy-MM-ddTHH:mm:ssZ')
        try {
            $vcsRef = (git rev-parse --short HEAD 2>$null)
            if ($LASTEXITCODE -eq 0 -and $vcsRef) {
                $env:VCS_REF = $vcsRef.Trim()
            }
        } catch {
            # Not fatal — compose falls back to "unknown" for VCS_REF.
        }

        if (-not (Test-Path $COMPOSE_BASE) -or -not (Test-Path $COMPOSE_PROD)) {
            Write-Error-Message "Compose files not found for production deployment"
            return 1
        }

        $composeArgs = @("-f", $COMPOSE_BASE, "-f", $COMPOSE_PROD)
        if (Test-Path $ROOT_ENV) {
            $composeArgs = @("--env-file", $ROOT_ENV) + $composeArgs
        }

        Push-Location $PROJECT_ROOT
        try {
            if (-not (Invoke-SqliteToPostgresMigration)) {
                return 1
            }
            $composeOutput = docker compose @composeArgs up -d --build 2>&1
            if ($LASTEXITCODE -ne 0) {
                # Capture actual error for logging
                if ($Silent) {
                    Write-InstallerLog "Docker Compose error output:"
                    $composeOutput | ForEach-Object { Write-InstallerLog "$_" }
                }
                Write-Error-Message "Failed to start Docker Compose stack"
                Write-Warning "Docker Compose output:"
                $composeOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
                $composeText = ($composeOutput | Out-String)
                if ($composeText -match 'depends on undefined service "postgres"') {
                    Write-Warning "Compose profile mismatch detected (postgres service excluded)."
                    Write-Info "Use internal profile values (POSTGRES_HOST=postgres) or clear DATABASE_URL for bundled PostgreSQL."
                }
                if (Invoke-ComposeNameConflictRecovery -ComposeArgs $composeArgs -ComposeOutputText $composeText) {
                    if ((Wait-ForComposeHealthy -ServiceName "backend") -and (Complete-ComposeStartup)) {
                        return 0
                    }
                    if ((Invoke-ComposeAuthRecoveryAndRetry -ComposeArgs $composeArgs) -and (Complete-ComposeStartup)) {
                        return 0
                    }
                    Write-Warning "Compose retry succeeded but backend is still not healthy."
                }
                if ((Invoke-ComposeAuthRecoveryAndRetry -ComposeArgs $composeArgs) -and (Complete-ComposeStartup)) {
                    return 0
                }
                Show-ComposeFailureDiagnostics -ComposeArgs $composeArgs
                return 1
            }
        } finally {
            Pop-Location
        }

        if ((Wait-ForComposeHealthy -ServiceName "backend") -and (Complete-ComposeStartup)) {
            return 0
        }

        if ((Invoke-ComposeAuthRecoveryAndRetry -ComposeArgs $composeArgs) -and (Complete-ComposeStartup)) {
            return 0
        }

        Write-Error-Message "Compose stack started but backend is not healthy"
        Show-ComposeFailureDiagnostics -ComposeArgs $composeArgs
        return 1
    }

    Write-Info "Using single-image runtime mode (sms-fullstack)"

    $singleDbEngine = Get-EnvVarValue -Name "DATABASE_ENGINE"
    if ([string]::IsNullOrWhiteSpace($singleDbEngine)) {
        $singleDbEngine = "sqlite"
    }
    $singleDbEngine = $singleDbEngine.Trim().ToLower()

    if ($singleDbEngine -eq "postgresql") {
        if (-not (Ensure-SingleModePostgresRuntime)) {
            return 1
        }

        if (-not (Invoke-SqliteToPostgresMigration)) {
            return 1
        }
    } else {
        $localDbUrl = Get-EnvVarValue -Name "DATABASE_URL"
        if ([string]::IsNullOrWhiteSpace($localDbUrl)) {
            $localDbUrl = "sqlite:////data/student_management.db"
            Set-RootEnvVarValue -Name "DATABASE_URL" -Value $localDbUrl
        }
        $script:EffectiveDatabaseUrl = $localDbUrl
        Write-Info "Single-image local SQLite mode enabled."
    }

    # Best-effort cleanup of compose stack to avoid port conflicts when switching modes
    if ((Test-Path $COMPOSE_BASE) -and (Test-Path $COMPOSE_PROD)) {
        Set-ComposeVolumeEnvironment
        Set-ComposeProfileEnvironment | Out-Null
        $composeArgs = @("-f", $COMPOSE_BASE, "-f", $COMPOSE_PROD)
        if (Test-Path $ROOT_ENV) {
            $composeArgs = @("--env-file", $ROOT_ENV) + $composeArgs
        }

        Push-Location $PROJECT_ROOT
        try {
            docker compose @composeArgs down --remove-orphans 2>$null | Out-Null
        } finally {
            Pop-Location
        }
    }

    $dockerVersionString = Get-DockerVersionString
    $runArgs = @(
        "run", "-d",
        "--name", $CONTAINER_NAME,
        "--restart", "unless-stopped",
        "-p", "${PORT}:${INTERNAL_PORT}",
        "-v", "${VOLUME_NAME}:/data"
    )

    if ($script:SingleModeNetworkName) {
        $runArgs += @("--network", $script:SingleModeNetworkName)
    }

    $backupsPath = Join-Path $PROJECT_ROOT "backups"
    if (Test-Path $backupsPath) {
        $runArgs += @("-v", "${backupsPath}:/app/backups")
    }

    $templatesPath = Join-Path $PROJECT_ROOT "templates"
    if (Test-Path $templatesPath) {
        $runArgs += @("-v", "${templatesPath}:/app/templates:ro")
    }

    # The Control Panel's Update writes its request here and the host updater task
    # (scripts\update-watcher.ps1) reads it and answers with status files. Without this mount the
    # request stayed inside the container and the host never saw it.
    $triggersPath = Join-Path $PROJECT_ROOT "data\.triggers"
    if (-not (Test-Path $triggersPath)) {
        New-Item -ItemType Directory -Path $triggersPath -Force | Out-Null
    }
    $runArgs += @("-v", "${triggersPath}:/app/data/.triggers", "-e", "SMS_HOST_UPDATER_TRIGGER_DIR=/app/data/.triggers")

    if (Test-Path $ROOT_ENV) {
        $runArgs += @("--env-file", $ROOT_ENV)
    }

    $runArgs += @(
        "-e", "SMS_ENV=production",
        "-e", "SMS_EXECUTION_MODE=docker",
        "-e", "FRONTEND_VERSION=$VERSION",
        "-e", "DATABASE_ENGINE=$singleDbEngine"
    )

    if ($script:EffectiveDatabaseUrl) {
        $runArgs += @("-e", "DATABASE_URL=$($script:EffectiveDatabaseUrl)")
    }

    if ($dockerVersionString) {
        $runArgs += @("-e", "HOST_DOCKER_VERSION=$dockerVersionString")
    }

    $runArgs += $IMAGE_TAG

    $runOutput = & docker @runArgs 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Error-Message "Failed to start single-image container"
        if ($runOutput) {
            $runOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
        }
        return 1
    }

    if (Wait-ForHealthy) {
        Invoke-RemoteSingleImageObsoleteCleanup
        if ($withMonitoringBool) {
            Start-MonitoringStack -GrafanaPortOverride $GrafanaPort | Out-Null
        }
        Show-AccessInfo -MonitoringEnabled:$withMonitoringBool
        return 0
    }

    if (($singleDbEngine -eq "postgresql") -and (Invoke-SingleModeAuthRecoveryAndRetry)) {
        Invoke-RemoteSingleImageObsoleteCleanup
        if ($withMonitoringBool) {
            Start-MonitoringStack -GrafanaPortOverride $GrafanaPort | Out-Null
        }
        Show-AccessInfo -MonitoringEnabled:$withMonitoringBool
        return 0
    }

    Write-Error-Message "Container started but failed health checks"
    Write-Info "Inspect logs with: .\DOCKER.ps1 -Logs"
    return 1
}

function Stop-Application {
    if ($Silent) { Write-InstallerLog "Stop-Application called" }
    Write-Header "Stopping SMS Application"

    if (Use-ComposeMode) {
        Write-Info "Stopping Docker Compose stack..."
        if (Test-Path $COMPOSE_BASE) {
            Set-ComposeVolumeEnvironment
            Set-ComposeProfileEnvironment | Out-Null
            $composeArgs = @("-f", $COMPOSE_BASE, "-f", $COMPOSE_PROD)
            if (Test-Path $ROOT_ENV) {
                $composeArgs = @("--env-file", $ROOT_ENV) + $composeArgs
            }

            Push-Location $PROJECT_ROOT
            try {
                $downOutput = docker compose @composeArgs down --remove-orphans 2>&1
                if ($LASTEXITCODE -eq 0) {
                    Write-Success "Compose stack stopped"
                    return 0
                }
                if ($downOutput) {
                    Write-Warning "Docker Compose stop output:"
                    $downOutput | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
                    $downText = ($downOutput | Out-String)
                    if ($downText -match 'depends on undefined service "postgres"') {
                        Write-Warning "Compose profile mismatch detected during stop."
                        Write-Info "This install uses the bundled PostgreSQL profile; re-run with DATABASE_URL targeting @postgres."
                    }
                }
            } finally {
                Pop-Location
            }
        }

        Write-Error-Message "Failed to stop compose stack"
        return 1
    }

    $status = Get-ContainerStatus
    if (-not $status -or -not $status.IsRunning) {
        Write-Info "SMS is not running"

        # Stop monitoring if running
        $monStatus = Get-MonitoringStatus
        if ($monStatus.IsRunning) {
            Stop-MonitoringStack | Out-Null
        }

        return 0
    }

    Write-Info "Stopping container..."
    docker stop $CONTAINER_NAME 2>$null | Out-Null

    if ($LASTEXITCODE -eq 0) {
        Write-Success "SMS stopped successfully"
    } else {
        Write-Error-Message "Failed to stop SMS"
        return 1
    }

    # Stop monitoring if running
    $monStatus = Get-MonitoringStatus
    if ($monStatus.IsRunning) {
        Write-Host ""
        $response = Read-Host "Stop monitoring stack too? (Y/n)"
        if ([string]::IsNullOrWhiteSpace($response) -or $response -match '^[Yy]') {
            Stop-MonitoringStack | Out-Null
        }
    }

    return 0
}

function Restart-Application {
    if ($Silent) { Write-InstallerLog "Restart-Application called" }
    Write-Header "Restarting SMS Application"

    $stopResult = Stop-Application
    if ($stopResult -ne 0) {
        return $stopResult
    }

    Start-Sleep -Seconds 2
    return Start-Application
}

function Show-Status {
    if ($Silent) { Write-InstallerLog "Show-Status called" }
    Write-Header "SMS Application Status"

    if (-not (Test-DockerAvailable)) {
        Write-Error-Message "Docker is not available"
        return 1
    }
    Write-Success "Docker is available"

    if (Use-ComposeMode) {
        if (-not (Test-Path $COMPOSE_BASE)) {
            Write-Error-Message "Compose file not found"
            return 1
        }

        Set-ComposeVolumeEnvironment
        Set-ComposeProfileEnvironment | Out-Null
        $composeArgs = @("-f", $COMPOSE_BASE, "-f", $COMPOSE_PROD)
        if (Test-Path $ROOT_ENV) {
            $composeArgs = @("--env-file", $ROOT_ENV) + $composeArgs
        }

        Write-Host "`nVolumes:   " -NoNewline -ForegroundColor Cyan
        Write-Host "sms_data=$($script:SelectedSmsDataVolume); postgres_data=$($script:SelectedPostgresDataVolume)" -ForegroundColor White
        if ($script:LastMigrationSummary) {
            Write-Host "Migration: " -NoNewline -ForegroundColor Cyan
            Write-Host $script:LastMigrationSummary -ForegroundColor Yellow
        }

        Push-Location $PROJECT_ROOT
        try {
            docker compose @composeArgs ps
            return $LASTEXITCODE
        } finally {
            Pop-Location
        }
    }

    $status = Get-ContainerStatus
    if (-not $status) {
        Write-Info "SMS is not running"
        Write-Host "`nTo start: .\DOCKER.ps1 -Start`n" -ForegroundColor Yellow
        return 0
    }

    Write-Host "`nContainer: " -NoNewline -ForegroundColor Cyan
    Write-Host $CONTAINER_NAME -ForegroundColor White
    Write-Host "Status:    " -NoNewline -ForegroundColor Cyan
    if ($status.IsRunning) {
        Write-Host $status.Status -ForegroundColor Green
    } else {
        Write-Host $status.Status -ForegroundColor Red
    }

    if ($status.IsRunning) {
        Write-Host "Health:    " -NoNewline -ForegroundColor Cyan
        if ($status.IsHealthy) {
            Write-Host "Healthy OK" -ForegroundColor Green
        } else {
            Write-Host "Starting..." -ForegroundColor Yellow
        }

        if ($status.Ports) {
            Write-Host "Ports:     " -NoNewline -ForegroundColor Cyan
            Write-Host $status.Ports -ForegroundColor White
        }

        Write-Host "`nWeb Interface: http://localhost:$PORT" -ForegroundColor Green
    }

    Write-Host "Volumes:   " -NoNewline -ForegroundColor Cyan
    Write-Host "sms_data=$VOLUME_NAME" -ForegroundColor White
    if ($script:LastMigrationSummary) {
        Write-Host "Migration: " -NoNewline -ForegroundColor Cyan
        Write-Host $script:LastMigrationSummary -ForegroundColor Yellow
    }

    # Check monitoring
    $monStatus = Get-MonitoringStatus
    if ($monStatus.IsRunning) {
        Write-Host "`nMonitoring: " -NoNewline -ForegroundColor Cyan
        Write-Host "Running OK" -ForegroundColor Green
        Write-Host "  Grafana:    http://localhost:$GrafanaPort" -ForegroundColor White
        Write-Host "  Prometheus: http://localhost:$DEFAULT_PROMETHEUS_PORT" -ForegroundColor White
    }

    Write-Host ""
    return 0
}

function Show-Logs {
    if ($Silent) { Write-InstallerLog "Show-Logs called" }

    if (Use-ComposeMode) {
        if (-not (Test-Path $COMPOSE_BASE)) {
            Write-Error-Message "Compose file not found"
            return 1
        }

        Write-Header "SMS Application Logs"
        Write-Info "Press Ctrl+C to stop viewing logs`n"
        Set-ComposeVolumeEnvironment
        Set-ComposeProfileEnvironment | Out-Null
        $composeArgs = @("-f", $COMPOSE_BASE, "-f", $COMPOSE_PROD)
        if (Test-Path $ROOT_ENV) {
            $composeArgs = @("--env-file", $ROOT_ENV) + $composeArgs
        }

        Push-Location $PROJECT_ROOT
        try {
            docker compose @composeArgs logs -f --tail 100 backend
            return $LASTEXITCODE
        } finally {
            Pop-Location
        }
    }

    $status = Get-ContainerStatus
    if (-not $status -or -not $status.IsRunning) {
        Write-Error-Message "SMS is not running"
        return 1
    }

    Write-Header "SMS Application Logs"
    Write-Info "Press Ctrl+C to stop viewing logs`n"
    docker logs -f --tail 100 $CONTAINER_NAME
    return $LASTEXITCODE
}


function Update-Application {
    param([switch]$Clean)
    if ($Silent) { Write-InstallerLog "Update-Application called" }

    Write-Header "Updating SMS Application"

    $status = Get-ContainerStatus
    $wasRunning = $status -and $status.IsRunning

    # Create backup (non-fatal for fresh installations)
    Write-Host ""
    $backupSuccess = Backup-Database -Reason "before-update"
    if (-not $backupSuccess) {
        Write-Warning "Backup skipped or failed - continuing with update"
        Write-Info "This is normal for fresh installations with no existing data"
    }

    # Stop if running
    if ($wasRunning) {
        Write-Host ""
        Write-Info "Stopping current version..."
        docker stop $CONTAINER_NAME 2>$null | Out-Null
        docker rm $CONTAINER_NAME 2>$null | Out-Null
    }

    # Build
    Write-Host ""
    if ($Clean) {
        Write-Info "Clean rebuild (no cache)..."
        Invoke-DockerCleanup -All | Out-Null
        $buildArgs = @("build", "--pull", "--no-cache", "-t", $IMAGE_TAG, "-f", $DOCKERFILE_FULLSTACK, ".")
    } else {
        Write-Info "Fast rebuild (cached)..."
        # Remove --pull to allow proper content-based cache detection
        $buildArgs = @("build", "-t", $IMAGE_TAG, "-f", $DOCKERFILE_FULLSTACK, ".")
    }

    Push-Location $PROJECT_ROOT
    try {
        $buildOutput = & docker @buildArgs 2>&1

        if ($LASTEXITCODE -ne 0) {
            Write-Error-Message "Build failed"
            $buildOutput | ForEach-Object { Write-Host $_ }
            # Unattended (the update from the page), nobody sees the console: keep it in the log.
            if ($Silent) { $buildOutput | ForEach-Object { Write-InstallerLog "$_" } }
            return 1
        }

        Write-Success "Build completed"
    } finally {
        Pop-Location
    }

    # Start
    Write-Host ""
    $startResult = Start-Application
    if ($startResult -eq 0) {
        Write-Host ""
        Write-Success "Update completed successfully!"
    }

    return $startResult
}

function Show-AccessInfo {
    param([bool]$MonitoringEnabled = $false)

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Green
    Write-Host "              SMS is now running!              " -ForegroundColor Green
    Write-Host "==================================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "  Web Interface:  http://localhost:$PORT" -ForegroundColor Cyan
    Write-Host "  API Docs:       http://localhost:${PORT}/docs" -ForegroundColor Cyan
    Write-Host "  Health Check:   http://localhost:${PORT}/health" -ForegroundColor Cyan

    if ($MonitoringEnabled) {
        $monStatus = Get-MonitoringStatus
        if ($monStatus.IsRunning) {
            Write-Host ""
            Write-Host "  Monitoring:" -ForegroundColor Yellow
            Write-Host "    Grafana:    http://localhost:$GrafanaPort" -ForegroundColor Cyan
            Write-Host "    Prometheus: http://localhost:$DEFAULT_PROMETHEUS_PORT" -ForegroundColor Cyan
        }
    }

    Write-Host ""
    Write-Host "  Quick Commands:" -ForegroundColor Yellow
    Write-Host "    .\DOCKER.ps1 -Stop    -> Stop application" -ForegroundColor White
    Write-Host "    .\DOCKER.ps1 -Update  -> Update application" -ForegroundColor White
    Write-Host "    .\DOCKER.ps1 -Logs    -> View logs" -ForegroundColor White
    Write-Host "    .\DOCKER.ps1 -Status  -> Check status" -ForegroundColor White
    Write-Host ""

    # Auto-open web interface in browser; not in an unattended run (the update from the page keeps
    # the page open, and nobody may be at the desktop).
    if (-not $Silent) {
        try {
            Write-Info "Opening web interface in browser..."
            Start-Process "http://localhost:$PORT"
        } catch {
            Write-Warning "Could not open browser automatically. Please visit: http://localhost:$PORT"
        }
    }
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

# Show help
if ($Help) {
    Show-Help
    exit 0
}

# Handle commands
if ($Install) {
    $code = Start-Installation
    exit $code
}

if ($Status) {
    $code = Show-Status
    exit $code
}

if ($Stop) {
    $code = Stop-Application
    exit $code
}

if ($Restart) {
    $code = Restart-Application
    exit $code
}

if ($Logs) {
    $code = Show-Logs
    exit $code
}

if ($Backup) {
    Write-Header "Manual Database Backup"
    if (Backup-Database -Reason "manual") {
        Write-Success "Backup completed"
        Write-Info "Location: $BACKUPS_DIR"

        $backups = Get-ChildItem -Path $BACKUPS_DIR -Filter "sms_backup_*.db" |
                   Sort-Object LastWriteTime -Descending |
                   Select-Object -First 5

        if ($backups) {
            Write-Host "`nRecent backups:" -ForegroundColor Cyan
            foreach ($backupFile in $backups) {
                $size = "{0:N2}" -f ($backupFile.Length / 1MB)
                Write-Host "  • $($backupFile.Name) (${size} MB)" -ForegroundColor White
            }
        }
        exit 0
    } else {
        Write-Error-Message "Backup failed"
        exit 1
    }
}

if ($StopMonitoring) {
    $code = if (Stop-MonitoringStack) { 0 } else { 1 }
    exit $code
}

if ($Prune -or $PruneAll -or $DeepClean) {
    $code = Invoke-DockerCleanup -All:$PruneAll -Deep:$DeepClean
    exit $code
}

if ($Update) {
    try { $code = Update-Application }
    catch {
        Write-InstallerLog "Update failed: $($_.Exception.Message)" -IsError
        throw
    }
    exit $code
}

if ($UpdateClean) {
    try { $code = Update-Application -Clean }
    catch {
        Write-InstallerLog "Update failed: $($_.Exception.Message)" -IsError
        throw
    }
    exit $code
}

# Default: Start with monitoring if requested
if ($WithMonitoring) {
    $Start = $true
}

# Default: Start
$code = Start-Application
exit $code


