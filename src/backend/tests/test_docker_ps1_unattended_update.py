"""An update from the page runs DOCKER.ps1 -Update -Silent, hidden, with nobody to answer.

Plan todo 88 (2026-12-01): the host task (scripts/update-watcher.ps1) opened a console window for
the rebuild. It now runs unattended: nothing may wait for an answer or open a browser, an error
has to reach DOCKER_INSTALL.log, and an existing PostgreSQL configuration stays PostgreSQL (the
unattended default of a first installation is local SQLite).

The functions are taken from DOCKER.ps1 itself and run under pwsh with a stub `docker`.
"""

import json
import shutil
import subprocess
from pathlib import Path

import pytest

PWSH = shutil.which("pwsh")
pytestmark = pytest.mark.skipif(PWSH is None, reason="pwsh is not installed")

DOCKER_PS1 = Path(__file__).resolve().parents[3] / "infra" / "scripts" / "dev" / "DOCKER.ps1"

HARNESS = r"""
param([string]$DockerScript, [string]$Root, [string]$Case, [string]$Flags, [string]$ResultFile)
$ErrorActionPreference = 'Stop'

$tokens = $null; $parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($DockerScript, [ref]$tokens, [ref]$parseErrors)
$wanted = 'Initialize-EnvironmentFiles', 'Get-EnvVarValue', 'Set-RootEnvVarValue', 'New-SecureRandomString',
    'Get-DeploymentMode', 'New-PostgresDatabaseUrl', 'ConvertTo-UriComponent', 'Show-AccessInfo', 'Update-Application'
$defs = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $wanted -contains $n.Name }, $true))
if ($defs.Count -ne $wanted.Count) { throw "Expected $($wanted.Count) functions in DOCKER.ps1, found $($defs.Count)" }
foreach ($def in $defs) { . ([scriptblock]::Create($def.Extent.Text)) }

$Silent = $Flags -match 'silent'; $Update = $Flags -match 'update'; $UpdateClean = $false
$PROJECT_ROOT = $Root; $_isInstalledLayout = $false; $VERSION = 'v9.9.9'
$ROOT_ENV = Join-Path $Root 'config.env'; $ROOT_ENV_EXAMPLE = Join-Path $Root 'none.example'
$BACKEND_ENV = Join-Path $Root 'backend.env'; $BACKEND_ENV_EXAMPLE = Join-Path $Root 'none-backend.example'
$IMAGE_TAG = 'sms-fullstack:test'; $DOCKERFILE_FULLSTACK = 'Dockerfile'; $CONTAINER_NAME = 'sms-app'
$PORT = 8080; $DEFAULT_PROMETHEUS_PORT = 9090
$script:installerLog = @(); $script:opened = @()

function Write-Header { param($Message) }
function Write-Info { param($Message) }
function Write-Success { param($Message) }
function Write-Warning { param($Message) }
function Write-Error-Message { param($Message) }
function Write-Host { }
function Write-InstallerLog { param([string]$Message, [switch]$IsError) $script:installerLog += $Message }
function Start-Process { param($FilePath) $script:opened += [string]$FilePath }
function Get-ContainerStatus { $null }
function Backup-Database { param($Reason) $true }
function Start-Application { 0 }
function docker { $global:LASTEXITCODE = 1; 'step 7/9: no space left on device' }

$returned = switch ($Case) {
    'database' { Initialize-EnvironmentFiles | Out-Null; $null }
    'browser' { Show-AccessInfo; $null }
    'build' { Update-Application }
}
[pscustomobject]@{
    returned = $returned
    profile = Get-EnvVarValue -Name 'SMS_DATABASE_PROFILE'
    engine = Get-EnvVarValue -Name 'DATABASE_ENGINE'
    opened = @($script:opened)
    log = @($script:installerLog)
} | ConvertTo-Json -Depth 5 | Set-Content -Path $ResultFile -Encoding utf8
"""

# A hand-set bundled PostgreSQL without a profile line: the interactive update keeps it.
POSTGRES_ENV = """SECRET_KEY=0123456789012345678901234567890123456789
SMS_DEPLOYMENT_MODE=single
DATABASE_ENGINE=postgresql
DATABASE_URL=postgresql://sms:secret@localhost:5432/sms
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=sms
POSTGRES_USER=sms
POSTGRES_PASSWORD=secret
"""


def _run(tmp_path, case: str, flags: str) -> dict:
    (tmp_path / "config.env").write_text(POSTGRES_ENV, encoding="utf-8")
    harness = tmp_path / "harness.ps1"
    harness.write_text(HARNESS, encoding="utf-8")
    result = tmp_path / "result.json"
    proc = subprocess.run(
        [
            PWSH,
            "-NoProfile",
            "-NonInteractive",
            "-File",
            str(harness),
            "-DockerScript",
            str(DOCKER_PS1),
            "-Root",
            str(tmp_path),
            "-Case",
            case,
            "-Flags",
            flags,
            "-ResultFile",
            str(result),
        ],
        capture_output=True,
        text=True,
        timeout=120,
    )
    assert proc.returncode == 0, proc.stdout + proc.stderr
    return json.loads(result.read_text(encoding="utf-8-sig"))


@pytest.mark.parametrize("flags", ["silent update", "update"])
def test_an_update_keeps_an_existing_postgresql_database(tmp_path, flags):
    out = _run(tmp_path, "database", flags)
    assert (out["profile"], out["engine"]) == ("remote", "postgresql")


def test_a_silent_first_installation_still_defaults_to_local_sqlite(tmp_path):
    out = _run(tmp_path, "database", "silent")
    assert (out["profile"], out["engine"]) == ("local", "sqlite")


def test_an_unattended_run_opens_no_browser(tmp_path):
    assert _run(tmp_path, "browser", "silent update")["opened"] == []


def test_a_start_by_hand_still_opens_the_browser(tmp_path):
    assert _run(tmp_path, "browser", "update")["opened"] == ["http://localhost:8080"]


def test_a_failed_unattended_build_is_written_to_the_installer_log(tmp_path):
    out = _run(tmp_path, "build", "silent update")
    assert out["returned"] == 1
    assert any("no space left on device" in line for line in out["log"]), out["log"]


def test_an_unexpected_error_of_an_update_reaches_the_installer_log():
    # The script's own -Update and -UpdateClean: an exception is logged, then thrown on.
    text = DOCKER_PS1.read_text(encoding="utf-8")
    assert text.count('Write-InstallerLog "Update failed: $($_.Exception.Message)" -IsError') == 2
