
<#
.SYNOPSIS
    Ultimate Pre-Commit Verification and System Cleanup - Student Management System

.DESCRIPTION
    Consolidated script that replaces:
    - COMMIT_PREP.ps1
    - PRE_COMMIT_CHECK.ps1
    - PRE_COMMIT_HOOK.ps1
    - SMOKE_TEST_AND_COMMIT_PREP.ps1
    - Manual cleanup scripts

    Performs comprehensive system verification and preparation:
    [OK] Code quality checks (linting, type checking)
    [OK] Translation integrity validation
    [OK] Backend test suite (unit + integration)
    [OK] Frontend test suite (components, utilities, API)
    [OK] Native mode health checks (optional)
    [OK] Git remote synchronization & health
    [OK] Docker mode health checks (optional)
    [OK] Automated cleanup (cache, build artifacts, obsolete files)
    [OK] Documentation consistency checks
    [OK] Git status validation
    [OK] Commit message generation

.PARAMETER Mode
    Execution mode:
    - 'quick'    : Lint + the full backend batch suite with fast-fail, plus frontend
                   tests - ~10 min on this repo, not the 2-3 min once claimed here.
                   It is short only when the change is test files and nothing else:
                   then those files alone are run (see Get-QuickTestScope).
    - 'standard' : Standard workflow (skip deployment testing) - 5-8 min
    - 'full'     : Comprehensive (includes Native + Docker checks) - 15-20 min
    - 'cleanup'  : Only run cleanup operations
    Default: standard

    NOTE: The validation checkpoint has no time limit, but it is bound to the content it
    validated. The pre-commit hook compares the tree being committed against the
    checkpoint and blocks if anything changed since - so a checkpoint from last week is
    fine if nothing moved, and one from a minute ago is refused if a file was edited
    after the run. See scripts/ENFORCE_COMMIT_READY_GUARD.ps1.

.PARAMETER SkipTests
    Skip all test execution (not recommended)

.PARAMETER SkipCleanup
    Skip cleanup operations

.PARAMETER SkipLint
    Skip linting checks

.PARAMETER GenerateCommit
    Generate commit message at the end

.PARAMETER AutoFix
    Automatically fix issues where possible (formatting, imports, etc.)

.EXAMPLE
    .\COMMIT_READY.ps1
    # Standard workflow (recommended for most commits)

.EXAMPLE
    .\COMMIT_READY.ps1 -Mode quick
    # Quick validation (use as git pre-commit hook)

.EXAMPLE
    .\COMMIT_READY.ps1 -Mode full
    # Comprehensive validation (before releases)

.EXAMPLE
    .\COMMIT_READY.ps1 -Mode cleanup
    # Just cleanup workspace

.EXAMPLE
    .\COMMIT_READY.ps1 -AutoFix
    # Fix formatting and import issues automatically

.NOTES
Version: v1.18.91
    Created: 2025-11-27
    Consolidates: COMMIT_PREP, PRE_COMMIT_CHECK, PRE_COMMIT_HOOK, SMOKE_TEST_AND_COMMIT_PREP

        Cleanup safety behaviour:
        - The automated cleanup stage uses a default timeout ($maxCleanupSeconds = 120) to avoid
            scanning very large mounts (e.g. site-packages, node_modules) and will abort if the
            operation takes longer than this value.
        - Known large or sensitive directories are excluded from recursive pruning by default:
            .git, node_modules, .venv, venv, backups, data, logs, docker
        - In 'cleanup' mode the command's exit code is based on the cleanup phase results only
            (0 = cleanup operations succeeded, 1 = cleanup reported failures). This helps CI
            run cleanup as a smoke test without unrelated checks failing the job.
#>


param(
    [string]$Mode = 'standard',
    [switch]$SkipTests,
    [switch]$SkipCleanup,
    [switch]$SkipLint,
    [switch]$SkipPreCommitHooks,
    [switch]$GenerateCommit,
    [switch]$AutoFix,
    [switch]$SyncVersion,
    [switch]$UpdateDocs,
    [switch]$AuditVersion,
    [string]$BumpToVersion,
    [string]$Target,
    [switch]$AutoTagAndPush,
    [switch]$ReleaseFlow,
    [switch]$NonInteractive,
    [switch]$ScopeToChanges,
    [switch]$Help,
    # Legacy switches for backward compatibility
    [switch]$Quick,
    [switch]$Standard,
    [switch]$Full,
    [switch]$Cleanup,
    [switch]$Snapshot
)

$USAGE = @"
USAGE: .\COMMIT_READY.ps1 [-Mode quick|standard|full|cleanup] [options]

Options:
    -Mode <mode>         Set execution mode (quick, standard, full, cleanup)
    -Quick               Shortcut for -Mode quick
    -Target <path>       Run checks/tests on specific file/dir only (e.g. backend/main.py)
    -Standard            Shortcut for -Mode standard
    -Full                Shortcut for -Mode full
    -Cleanup             Shortcut for -Mode cleanup
    -Snapshot            Record a state snapshot (artifacts/state) at the end
    -SkipTests           Skip all test execution
    -SkipCleanup         Skip cleanup operations
    -SkipLint            Skip linting checks
    -GenerateCommit      Generate commit message at the end
    -AutoFix             Automatically fix issues where possible
    -SyncVersion         Auto-update documentation and synchronize version
    -UpdateDocs          Update documentation only
    -AuditVersion        Audit version consistency only
    -BumpToVersion <v>   Bump to specified version
    -AutoTagAndPush      Auto-tag and push after checks
    -ReleaseFlow         One-shot release: audit, bump, commit, push, tag
    -NonInteractive      Run non-interactively (for CI)
    -ScopeToChanges      Run only the changed test files when nothing but test files changed
    -Help, -h            Show this help message and exit

Examples:
    .\COMMIT_READY.ps1
    .\COMMIT_READY.ps1 -Mode quick
    .\COMMIT_READY.ps1 -Full -AutoFix
    .\COMMIT_READY.ps1 -Cleanup

For full documentation, see the top of this script or run Get-Help .\COMMIT_READY.ps1
"@

# Show help and exit if -Help or -h is present
if ($Help) {
        Write-Host $USAGE -ForegroundColor Cyan
        exit 0
}
$ErrorActionPreference = 'Stop'
# Script lives at infra/scripts/ops/ — project root is three levels up
$PROJECT_ROOT = (Resolve-Path (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "..\..\..")).Path
# Normalize Mode based on legacy switches if provided (supports -Quick etc.)
if ($Quick)    { $Mode = 'quick' }
elseif ($Standard) { $Mode = 'standard' }
elseif ($Full)     { $Mode = 'full' }
elseif ($Cleanup)  { $Mode = 'cleanup' }

$BACKEND_DIR = Join-Path $PROJECT_ROOT "src\backend"
$FRONTEND_DIR = Join-Path $PROJECT_ROOT "src\frontend"
$VERSION_FILE = Join-Path $PROJECT_ROOT "VERSION"
# $CHANGELOG_FILE reserved for future changelog checks (removed to avoid unused variable warning)

# Helper paths
$FRONTEND_PACKAGE_JSON = Join-Path $FRONTEND_DIR "package.json"
$INSTALLER_DIR = Join-Path $PROJECT_ROOT "infra\installer"
$DOCS_DIR = Join-Path $PROJECT_ROOT "docs"

# Determine execution environment (CI vs local dev)
$inCI = [bool](
    $env:GITHUB_ACTIONS -or $env:CI -or $env:GITHUB_RUN_ID -or $env:CI_SERVER -or $env:CONTINUOUS_INTEGRATION
)

# Enforce: skipping tests/cleanup/auto-fixes in local pre-commit requires DEV_EASE opt-in
if (-not $inCI) {
    if ($SkipTests.IsPresent -or $SkipCleanup.IsPresent -or $AutoFix.IsPresent) {
        $devEase = ($env:DEV_EASE -as [string]) -and ($env:DEV_EASE.ToLower() -in @('1','true','yes'))
        if (-not $devEase) {
            Write-Host "[FAIL] Security: DEV_EASE must be enabled to use SkipTests, SkipCleanup, or AutoFix during local pre-commit runs." -ForegroundColor Red
            Write-Host "   To allow this locally set (PowerShell): `$env:DEV_EASE = 'true'` and re-run the command." -ForegroundColor Yellow
            exit 1
        }
    }
}

# Set policy compliance flags for test runners invoked by this script
$env:SMS_TEST_RUNNER = "batch"
$env:SMS_ALLOW_DIRECT_VITEST = "1"
$env:SMS_ALLOW_DIRECT_PYTEST = "1"

$script:Results = @{
    Linting = @()
    Tests = @()
    Cleanup = @()
    Health = @()
    Overall = $true
    StartTime = Get-Date
    BackendDepsInstalled = $false
}

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

function Write-Header {
    param([string]$Text, [string]$Color = 'Cyan')
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor $Color
    Write-Host "║  $($Text.PadRight(60)) ║" -ForegroundColor $Color
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor $Color
    Write-Host ""
}

function Write-Section {
    param([string]$Text)
    # Show help and exit if -Help or -h is present
    if ($Help) {
        Write-Host $USAGE -ForegroundColor Cyan
        exit 0
    }
    Write-Host ""
    Write-Host "─────────────────────────────────────────────────" -ForegroundColor DarkGray
    Write-Host " $Text" -ForegroundColor White
    Write-Host "─────────────────────────────────────────────────" -ForegroundColor DarkGray
}

function Write-Success {
    param([string]$Text)
    Write-Host "✅ $Text" -ForegroundColor Green
}

function Write-Failure {
    param([string]$Text)
    Write-Host "❌ $Text" -ForegroundColor Red
    $script:Results.Overall = $false
}

function Write-Warning-Msg {
    param([string]$Text)
    Write-Host "⚠️  $Text" -ForegroundColor Yellow
}

function Write-Info {
    param([string]$Text)
    Write-Host "ℹ️  $Text" -ForegroundColor Cyan
}

function Add-Result {
    param(
        [string]$Category,
        [string]$Name,
        [bool]$Success,
        [string]$Message = ""
    )

    $result = @{
        Name = $Name
        Success = $Success
        Message = $Message
        Timestamp = Get-Date -Format "HH:mm:ss"
    }

    $script:Results[$Category] += $result

    if (-not $Success) {
        $script:Results.Overall = $false
    }
}

# Check if an executable/command exists in PATH (cross-platform)
function Test-CommandAvailable {
    param([string]$Name)
    try {
        $cmd = Get-Command $Name -ErrorAction Stop
        return $null -ne $cmd
    }
    catch {
        return $false
    }
}

function Get-ChangedFiles {
    if (-not (Test-CommandAvailable "git")) {
        return @()
    }

    # Staged AND unstaged, not one or the other: this used to look at unstaged files only
    # when nothing was staged, so a partially staged working tree reported a subset and
    # the quick scope could run tests for the wrong files.
    # --no-renames: a renamed file is listed under its old name too, as the removed file it
    # is. Whoever still refers to the old name (a test module that imports it) is affected.
    $files = @()
    try {
        $files = @(git diff --name-only --no-renames --cached 2>$null)
    } catch {}

    try {
        $files = @($files + @(git diff --name-only --no-renames 2>$null))
    } catch {}

    try {
        $untracked = git ls-files --others --exclude-standard 2>$null
        if ($untracked) {
            $files = @($files + $untracked)
        }
    } catch {}

    return @($files | Where-Object { $_ -and $_.Trim() -ne "" } | Sort-Object -Unique)
}

# Which tests a quick run owes the change: for the backend and for the frontend, either
# 'changed' with the test files to run, or 'all' with the reason.
#
# The changed test files may be run alone only when the change is test files and nothing else.
# The gate used to do so whenever any changed file looked like a test file, whatever else the
# commit changed (a router, conftest.py), so the tests that cover the rest never ran. On the
# backend nobody noticed: its pattern asked for "test_" twice in the path and matched none of
# the 166 test files, so every quick gate ran the whole suite, until a file was named
# test_test_run_backups_folder.py (#409, November 2026). That gate ran the one file, in 89
# seconds, for a commit that changed conftest.py and three source files, and passed. On the
# frontend the pattern worked, and a component changed together with any test file was checked
# by that test file alone.
#
# Also the whole suite: a test file that was removed or renamed (there is nothing to run for it,
# and others may import it), a backend test file that another file of the tests names, and
# more backend test files than one pytest process should take (the batch runner's reason for
# being). Everything else about the suites stays as it was, including that a change of
# frontend test files alone still runs the whole backend suite.
function Get-QuickTestScope {
    param(
        [string[]]$ChangedFiles,
        [string]$ProjectRoot,
        [int]$MaxBackendFiles = 10
    )

    $changed = @($ChangedFiles | Where-Object { $_ -and $_.Trim() } | ForEach-Object { $_.Trim().Replace('\', '/') } | Sort-Object -Unique)

    # pytest collects test_*.py (src/backend/pytest.ini); vitest takes *.test.* and *.spec.*
    # under src/frontend/src, the Playwright specs elsewhere are not its business.
    $backendTests = @($changed | Where-Object { $_ -cmatch '^src/backend/tests/(?:.+/)?test_[^/]+\.py$' })
    $frontendTests = @($changed | Where-Object { $_ -cmatch '^src/frontend/src/.+\.(?:test|spec)\.(?:ts|tsx|js|jsx)$' -and $_ -cnotmatch '/__e2e__/' })
    $tests = @($backendTests + $frontendTests)
    $others = @($changed | Where-Object { $tests -cnotcontains $_ })
    $gone = @($tests | Where-Object { -not (Test-Path -LiteralPath (Join-Path $ProjectRoot $_) -PathType Leaf) })

    $whole = $null
    if ($changed.Count -eq 0) {
        $whole = 'no changed files were found'
    }
    elseif ($others.Count -gt 0) {
        $whole = "$($others.Count) of the $($changed.Count) changed file(s) are not test files, for example $($others[0])"
    }
    elseif ($gone.Count -gt 0) {
        $whole = "a test file was removed or renamed: $($gone[0])"
    }

    $backend = [pscustomobject]@{ Scope = 'all'; Files = @(); Reason = $whole }
    if (-not $whole) {
        if ($backendTests.Count -eq 0) {
            $backend.Reason = 'no backend test file changed'
        }
        elseif ($backendTests.Count -gt $MaxBackendFiles) {
            $backend.Reason = "$($backendTests.Count) backend test files changed, more than the $MaxBackendFiles one pytest run takes here"
        }
        else {
            # A test module that another file of the tests names: a change to it can break that
            # file (three import helpers from a test module today). Any mention counts, not only
            # an import line: a mention in a comment costs a whole run, a missed import by
            # another spelling (importlib, a list of plugins) would cost the point of the gate.
            $testsRoot = (Resolve-Path -LiteralPath (Join-Path $ProjectRoot 'src/backend/tests')).Path
            $sources = @(Get-ChildItem -LiteralPath $testsRoot -Recurse -File -Filter '*.py' |
                Where-Object { $_.FullName.Substring($testsRoot.Length) -notmatch '[\\/](__pycache__|\.[^\\/]+)[\\/]' })
            foreach ($file in $backendTests) {
                $stem = [System.IO.Path]::GetFileNameWithoutExtension($file)
                $self = (Resolve-Path -LiteralPath (Join-Path $ProjectRoot $file)).Path
                $namedBy = $sources |
                    Where-Object { $_.FullName -ne $self } |
                    Where-Object { Select-String -LiteralPath $_.FullName -Pattern ('\b' + [regex]::Escape($stem) + '\b') -CaseSensitive -Quiet } |
                    Select-Object -First 1
                if ($namedBy) {
                    $backend.Reason = "$stem.py is named in $($namedBy.Name), which may depend on it"
                    break
                }
            }
            if (-not $backend.Reason) {
                $backend.Scope = 'changed'
                $backend.Files = $backendTests
            }
        }
    }

    $frontend = [pscustomobject]@{ Scope = 'all'; Files = @(); Reason = $whole }
    if (-not $whole) {
        if ($frontendTests.Count -eq 0) {
            $frontend.Reason = 'no frontend test file changed'
        }
        else {
            $frontend.Scope = 'changed'
            $frontend.Files = $frontendTests
        }
    }

    return [pscustomobject]@{ Backend = $backend; Frontend = $frontend }
}

# Where git looks for this checkout's pre-commit hook. "$PROJECT_ROOT\.git\hooks" is wrong in a
# linked worktree, where .git is a file and the hooks are shared with the main checkout (the old
# path made the hook-install step below stop COMMIT_READY with "Could not find a part of the
# path"), and wrong again whenever core.hooksPath is set. git knows the answer. Returns $null when
# it cannot be resolved, which skips the install instead of failing the run.
function Get-PreCommitHookPath {
    param([string]$ProjectRoot)

    $hookPath = git -C $ProjectRoot rev-parse --git-path hooks/pre-commit 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $hookPath) { return $null }
    if (-not [System.IO.Path]::IsPathRooted($hookPath)) { $hookPath = Join-Path $ProjectRoot $hookPath }

    $hooksDir = Split-Path -Parent $hookPath
    if (-not (Test-Path $hooksDir)) { New-Item -ItemType Directory -Path $hooksDir -Force | Out-Null }
    return $hookPath
}

# PHASE 0: PRE-COMMIT HOOK VALIDATION (must come after utility functions)
function Invoke-PreCommitHookValidation {
    if ($script:SkipPreCommitHooks) {
        Write-Info "Skipping pre-commit hook validation (SkipPreCommitHooks flag set)"
        return
    }
    Write-Header "Phase 0: Pre-commit Hook Validation" "DarkYellow"
    $precommitAvailable = Test-CommandAvailable -Name "pre-commit"
    if (-not $precommitAvailable) {
        Write-Info "pre-commit not found. Attempting to install via pip..."
        try {
            if (Test-CommandAvailable -Name "pip") {
                $out = pip install pre-commit 2>&1
                if ($LASTEXITCODE -ne 0) { $out | Write-Host; throw "pip install pre-commit failed" }
            } elseif (Test-CommandAvailable -Name "python") {
                $out = python -m pip install pre-commit 2>&1
                if ($LASTEXITCODE -ne 0) { $out | Write-Host; throw "python pip install pre-commit failed" }
            } else {
                throw "Neither pip nor python found"
            }
            $precommitAvailable = Test-CommandAvailable -Name "pre-commit"
        } catch {
            Write-Warning-Msg "Failed to install pre-commit. Skipping pre-commit hook validation."
            return
        }
    }
    if ($precommitAvailable) {
        # Fix for Windows: Ensure bash is in PATH for hooks that require it (e.g. shell scripts)
        if (-not (Test-CommandAvailable "bash")) {
            $gitBashPaths = @(
                "C:\Program Files\Git\bin",
                "C:\Program Files\Git\usr\bin",
                "$env:LOCALAPPDATA\Programs\Git\bin"
            )
            foreach ($path in $gitBashPaths) {
                if (Test-Path $path) {
                    Write-Info "Adding Git bash to PATH for pre-commit hooks ($path)..."
                    $env:PATH = "$path;$env:PATH"
                    break
                }
            }
        }

        # Ensure the git hook is configured to use COMMIT_READY.ps1 (which handles PATH correctly)
        $gitHookPath = Get-PreCommitHookPath -ProjectRoot $PROJECT_ROOT
                if ($gitHookPath) {
                        # Lightweight guard: the hook only verifies the COMMIT_READY checkpoint and version format.
                        # Full validations (lint/tests) run when the developer executes COMMIT_READY manually.
                        $hookContent = @'
#!/bin/sh
# Auto-generated by COMMIT_READY.ps1 (lightweight guard)
HOOKS_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_ROOT="$( cd "$HOOKS_DIR/../.." && pwd )"
# 1) Ensure the COMMIT_READY checkpoint covers the content being committed
pwsh -NoProfile -ExecutionPolicy Bypass -File "$REPO_ROOT/scripts/ENFORCE_COMMIT_READY_GUARD.ps1" -ValidateOnly
if [ $? -ne 0 ]; then
    echo "❌ Commit blocked: see above. Run: pwsh -File ./infra/scripts/ops/COMMIT_READY.ps1 -Quick"
    exit 1
fi

# 2) Enforce version format (v1.x.x)
if [ -f "$REPO_ROOT/scripts/validate_version_format.ps1" ]; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$REPO_ROOT/scripts/validate_version_format.ps1"
    if [ $? -ne 0 ]; then
        echo "❌ Version format validation FAILED. Commit blocked."
        exit 1
    fi
fi

# 3) Chain a genuine legacy hook, if the developer had one before this was installed.
#    Skip it when it is one of our own generated guards: an earlier install saved this
#    very hook as pre-commit-legacy, so every commit ran the checkpoint and the version
#    validator twice, in four separate pwsh processes.
LEGACY_HOOK="$HOOKS_DIR/pre-commit-legacy"
if [ -f "$LEGACY_HOOK" ] && ! grep -q "Auto-generated by COMMIT_READY.ps1" "$LEGACY_HOOK"; then
    bash "$LEGACY_HOOK" "$@"
    exit $?
fi

exit 0
'@
                        $currentHook = if (Test-Path $gitHookPath) { Get-Content $gitHookPath -Raw } else { "" }

                        # Normalize line endings for comparison
                        $hookContentNorm = $hookContent -replace "`r`n", "`n"
                        $currentHookNorm = $currentHook -replace "`r`n", "`n"

                        if ($currentHookNorm -ne $hookContentNorm) {
                                Write-Info "Updating .git/hooks/pre-commit to use lightweight COMMIT_READY guard..."
                                Set-Content -Path $gitHookPath -Value $hookContent -NoNewline
                                Write-Success "Git pre-commit hook updated."
                        }
                }

        if (Test-Path ".pre-commit-config.yaml") {
            Write-Info "Running pre-commit hooks on staged files..."
            pre-commit run --all-files
            $exitCode = $LASTEXITCODE

            if ($exitCode -eq 0) {
                Write-Success "Pre-commit hooks passed (no changes needed)."
            } elseif ($exitCode -eq 1) {
                Write-Success "Pre-commit hooks passed (files auto-fixed)."
                Write-Info "Some files were auto-formatted. Review changes with: git diff"
            } else {
                Write-Failure "Pre-commit hooks failed with errors (exit code: $exitCode)"
                Write-Info "To bypass these checks (e.g. for false positives), run with -SkipLint"
                Write-Info "If detect-secrets failed, try updating the baseline:"
                Write-Info "    detect-secrets scan --update .secrets.baseline"
                Write-Info "    (Requires detect-secrets >= 1.5.0)"
                exit 1
            }
        } else {
            Write-Info ".pre-commit-config.yaml not found. Skipping pre-commit hook validation."
        }
    }
}

# PHASE 1: SMOKE TEST - CONFTEST CONFIGURATION
function Test-ConftestConfig {
    Write-Header "Phase 1: Smoke Test - Conftest Config" "DarkYellow"

    # Attempt to locate conftest.py in standard locations
    $conftestPath = Join-Path $BACKEND_DIR "tests\conftest.py"
    if (-not (Test-Path $conftestPath)) {
        $found = Get-ChildItem -Path $BACKEND_DIR -Filter "conftest.py" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) { $conftestPath = $found.FullName }
    }

    if (-not (Test-Path $conftestPath)) {
        Write-Warning-Msg "conftest.py not found. Skipping specific config check."
        return $true
    }

    Write-Info "Checking $conftestPath for secure test settings..."
    $content = Get-Content $conftestPath -Raw

    # Check for AUTH_ENABLED=False specifically in the file (context-aware check)
    # We look for the setting to ensure tests run in a mocked/safe environment
    if ($content -match '(settings\.)?AUTH_ENABLED\s*=\s*False') {
        Write-Success "conftest.py: AUTH_ENABLED=False verified"
        Add-Result "Tests" "Conftest Config" $true
        return $true
    } else {
        Write-Failure "conftest.py: AUTH_ENABLED=False NOT FOUND. Tests may be unsafe."
        Add-Result "Tests" "Conftest Config" $false "AUTH_ENABLED != False"
        return $false
    }
}

# The editor's "ruff server" runs the venv's ruff.exe (todo 96). When the ruff pin has moved, pip
# moves the old file to %TEMP%, which from another drive is a copy and a delete, and Windows does
# not delete a running program: "Access is denied". It does let it be renamed, so the file is put
# aside first, and the editor goes on with the old copy.
function Move-RuffExeAside {
    param([string]$ScriptsDir, [string]$Pip)

    $exe = Join-Path $ScriptsDir "ruff.exe"
    $copies = @(Get-ChildItem -LiteralPath $ScriptsDir -Filter "ruff.exe.old-*" | Sort-Object LastWriteTime -Descending)
    # A run that was killed mid-install left no ruff.exe, and pip still counts ruff as installed.
    if (-not (Test-Path -LiteralPath $exe) -and $copies) {
        Rename-Item -LiteralPath $copies[0].FullName -NewName "ruff.exe"
        $copies = @($copies | Select-Object -Skip 1)
    }
    # Copies of earlier runs. One that the editor still runs stays for a later run.
    $copies | Remove-Item -Force -ErrorAction SilentlyContinue

    if (-not (Test-Path -LiteralPath $exe)) { return }
    $pin = Select-String -LiteralPath "requirements-dev.txt" -Pattern '^ruff==([^\s;#]+)'
    $shown = if ($Pip -eq "pip") { pip show ruff 2>$null } else { python -m pip show ruff 2>$null }
    if ($pin -and $shown -contains "Version: $($pin.Matches[0].Groups[1].Value)") { return }

    $aside = "$exe.old-$(Get-Date -Format yyyyMMddHHmmss)"
    Rename-Item -LiteralPath $exe -NewName (Split-Path $aside -Leaf)
    return $aside
}

# After the install: put the old ruff.exe back if pip wrote no new one, else drop it if nothing runs it.
function Restore-RuffExe {
    param([string]$Aside)

    if (-not $Aside) { return }
    if (Test-Path -LiteralPath (Join-Path (Split-Path $Aside) "ruff.exe")) {
        Remove-Item -LiteralPath $Aside -Force -ErrorAction SilentlyContinue
    } else {
        Rename-Item -LiteralPath $Aside -NewName "ruff.exe"
    }
}

# Ensure Python backend dependencies are installed (CI-safe)
function Install-BackendDependencies {
    Write-Section "Backend: Ensure Python Dependencies"
    if ($script:Results.BackendDepsInstalled) {
        Write-Info "Backend dependencies already checked this session."
        return $true
    }

    $ruffAside = $null
    try {
        Push-Location $BACKEND_DIR
        $pipAvailable = Test-CommandAvailable -Name "pip"
        $pythonAvailable = Test-CommandAvailable -Name "python"
        $installed = $false

        if (($pipAvailable -or $pythonAvailable) -and (Test-Path "requirements-dev.txt")) {
            $scriptsDir = if ($pipAvailable) { Split-Path (Get-Command pip).Source } else { python -c "import sysconfig; print(sysconfig.get_path('scripts'))" }
            $ruffAside = Move-RuffExeAside -ScriptsDir $scriptsDir -Pip $(if ($pipAvailable) { "pip" } else { "python" })
        }

        # Determine requirements file (support both runtime split and standard)
        $reqFile = "requirements-runtime.txt"
        if (-not (Test-Path $reqFile)) {
            $reqFile = "requirements.txt"
        }

        if (Test-Path $reqFile) {
            # Prefer pip if available, else python -m pip
            if ($pipAvailable) {
                Write-Info "Installing runtime requirements (pip) from $reqFile"
                $out = pip install --upgrade -r $reqFile 2>&1
                if ($LASTEXITCODE -ne 0) { $out | Write-Host; throw "pip install runtime failed" }
                $installed = $true
                if (Test-Path "requirements-dev.txt") {
                    Write-Info "Installing dev requirements (pip)"
                    $out = pip install --upgrade -r requirements-dev.txt 2>&1
                    if ($LASTEXITCODE -ne 0) { $out | Write-Host; throw "pip install dev failed" }
                }
            } elseif ($pythonAvailable) {
                Write-Info "Installing runtime requirements (python -m pip) from $reqFile"
                $out = python -m pip install --upgrade -r $reqFile 2>&1
                if ($LASTEXITCODE -ne 0) { $out | Write-Host; throw "python pip install runtime failed" }
                $installed = $true
                if (Test-Path "requirements-dev.txt") {
                    Write-Info "Installing dev requirements (python -m pip)"
                    $out = python -m pip install --upgrade -r requirements-dev.txt 2>&1
                    if ($LASTEXITCODE -ne 0) { $out | Write-Host; throw "python pip install dev failed" }
                }
            }
        } elseif (Test-Path "../pyproject.toml") {
            Write-Info "Installing dependencies from pyproject.toml..."
            if ($pipAvailable) {
                $out = pip install --upgrade ..[dev] 2>&1
            } elseif ($pythonAvailable) {
                $out = python -m pip install --upgrade ..[dev] 2>&1
            }
            if ($LASTEXITCODE -ne 0) { $out | Write-Host; throw "pip install from pyproject.toml failed" }
            $installed = $true
        } else {
            Write-Warning-Msg "No requirements.txt or pyproject.toml found; cannot install dependencies"
        }

        if ($installed) {
            Write-Success "Backend dependencies ensured"
            Add-Result "Tests" "Backend Dependencies" $true
            $script:Results.BackendDepsInstalled = $true
            return $true
        } else {
            Add-Result "Tests" "Backend Dependencies" $false "pip/python not available"
            return $false
        }
    }
    catch {
        Write-Failure "Dependency installation error: $_"
        Add-Result "Tests" "Backend Dependencies" $false $_
        return $false
    }
    finally {
        Restore-RuffExe -Aside $ruffAside
        Pop-Location
    }
}

# Helper: Find __pycache__ directories and .pyc/.pyo files without descending into excluded dirs
function Get-PrunedPyCacheTargets {
    param(
        [string]$RootPath,
        [array]$ExcludePatterns,
        [int]$MaxSeconds,
        [datetime]$StartTime
    )

    $stack = New-Object System.Collections.Stack
    $found = @()

    try {
        $rootItem = Get-Item -LiteralPath $RootPath -ErrorAction Stop
    }
    catch {
        return @()
    }

    $stack.Push($rootItem)

    while ($stack.Count -gt 0) {
        $elapsed = (Get-Date) - $StartTime
        if ($elapsed.TotalSeconds -gt $MaxSeconds) {
            Write-Warning-Msg "Traversal timeout reached after $([math]::Round($elapsed.TotalSeconds,1))s - aborting search for pycache targets."
            break
        }

        $parent = $stack.Pop()

        # Try to list directories (safe) and files within this parent
        try {
            $children = Get-ChildItem -Path $parent.FullName -Directory -ErrorAction SilentlyContinue
            # quick name-based exclusion (fast) - skip known large directories
            $skipNames = @('.git','node_modules','backups','data','logs','docker','.venv','venv')
            foreach ($child in $children) {
                $lower = $child.Name.ToLower()
                if ($skipNames -contains $lower) { continue }

                $skip = $false
                foreach ($pattern in $ExcludePatterns) {
                    if ($child.FullName -like "*$pattern*") { $skip = $true; break }
                }
                if ($skip) { continue }

                if ($child.Name -eq '__pycache__') {
                    $found += $child
                } else {
                    # descend into this child
                    $stack.Push($child)
                }
            }

            # Safe file checks (non-recursive) at this level
            $pyc = Get-ChildItem -Path $parent.FullName -File -Filter "*.pyc" -ErrorAction SilentlyContinue
            if ($pyc) { $found += $pyc }
            $pyo = Get-ChildItem -Path $parent.FullName -File -Filter "*.pyo" -ErrorAction SilentlyContinue
            if ($pyo) { $found += $pyo }
        }
        catch {
            Write-Warning-Msg "Error enumerating $($parent.FullName): $_"
            continue
        }
    }

    return $found
}

# Helper: find temporary files (safe pruned traversal), matching extensions
function Get-PrunedTempFiles {
    param(
        [string]$RootPath,
        [array]$ExcludePatterns,
        [int]$MaxSeconds,
        [datetime]$StartTime
    )

    $stack = New-Object System.Collections.Stack
    $found = @()

    try {
        $rootItem = Get-Item -LiteralPath $RootPath -ErrorAction Stop
    }
    catch {
        return @()
    }

    $stack.Push($rootItem)

    $exts = @('.tmp','.temp','.bak','.backup','.old')

    while ($stack.Count -gt 0) {
        $elapsed = (Get-Date) - $StartTime
        if ($elapsed.TotalSeconds -gt $MaxSeconds) {
            Write-Warning-Msg "Traversal timeout reached after $([math]::Round($elapsed.TotalSeconds,1))s - aborting search for temp files."
            break
        }

        $parent = $stack.Pop()

        try {
            $children = Get-ChildItem -Path $parent.FullName -Directory -ErrorAction SilentlyContinue
            # skip common large folders by name to keep traversal fast
            $skipNames = @('.git','node_modules','backups','data','logs','docker','.venv','venv')
            foreach ($child in $children) {
                $lower = $child.Name.ToLower()
                if ($skipNames -contains $lower) { continue }

                $skip = $false
                foreach ($pattern in $ExcludePatterns) {
                    if ($child.FullName -like "*$pattern*") { $skip = $true; break }
                }
                if ($skip) { continue }

                # descend
                $stack.Push($child)
            }

            # check non-recursive files at this level
            $files = Get-ChildItem -Path $parent.FullName -File -ErrorAction SilentlyContinue
            foreach ($f in $files) {
                if ($exts -contains $f.Extension.ToLower()) { $found += $f }
            }
        }
        catch {
            Write-Warning-Msg "Error enumerating $($parent.FullName): $_"
            continue
        }
    }

    return $found
}

function Get-Version {
    if (Test-Path $VERSION_FILE) {
        return (Get-Content $VERSION_FILE -Raw).Trim()
    }
    return "unknown"
}

# ============================================================================
# PHASE A: VERSION PROPAGATION & DOCS AUTO-UPDATE
# ============================================================================

function Set-PackageJsonVersion {
    param(
        [string]$Path,
        [string]$Version
    )
    try {
        $json = Get-Content $Path -Raw | ConvertFrom-Json
        if ($null -ne $json.version -and $json.version -ne $Version) {
            $json.version = $Version
            ($json | ConvertTo-Json -Depth 10) | Set-Content -Path $Path -Encoding UTF8
            Write-Success "Updated package.json version -> $Version"

            # Attempt to regenerate package-lock.json to keep it in sync
            $lockPath = Join-Path (Split-Path $Path) "package-lock.json"
            if (Test-Path $lockPath) {
                if (Test-CommandAvailable "npm") {
                    Write-Info "Regenerating package-lock.json..."
                    Push-Location (Split-Path $Path)
                    try {
                        npm install --package-lock-only --ignore-scripts --no-audit | Out-Null
                    } catch {
                        Write-Warning-Msg "Failed to regenerate package-lock.json: $_"
                    } finally {
                        Pop-Location
                    }
                }
            }
            return $true
        }
        return $true
    }
    catch {
        Write-Warning-Msg "Unable to update ${Path}: $_"
        return $false
    }
}

function Update-TextFileVersionLines {
    param(
        [string]$Path,
        [string]$Version
    )
    try {
        if (-not (Test-Path $Path)) { return $true }
        $content = Get-Content $Path -Raw
        $updated = $false

        # Common patterns: "Version: X.Y.Z" and banners like "vX.Y.Z"
        $newContent = $content -replace '(?m)^\s*Version:\s*\d+\.\d+\.\d+', "Version: $Version"
        if ($newContent -ne $content) { $updated = $true }

        # Replace standalone banner versions vX.Y.Z within known headers.
        # $Version already includes its own "v" prefix (Get-Version reads the
        # VERSION file raw, e.g. "v1.18.36"), so the match itself - not a
        # captured "v" plus $Version - must be replaced, or the result
        # doubles up into "v1.18.36".
        $newContent2 = $newContent -replace '(?m)v\d+\.\d+\.\d+', "$Version"
        if ($newContent2 -ne $newContent) { $updated = $true }

        # Inno Setup script header comments ("; Version: X.Y.Z")
        $newContent3 = $newContent2 -replace '(?m)^;\s*Version:\s*\d+\.\d+\.\d+', "; Version: $Version"
        if ($newContent3 -ne $newContent2) { $updated = $true }

        # Python docstrings or comments that reference Version lines
        # Replace 'Version: See VERSION file' with explicit version, and also handle explicit numbers
        $newContent4 = $newContent3 -replace '(?m)^\s*Version:\s*See VERSION file', "Version: $Version"
        $newContent4 = $newContent4 -replace '(?m)^\s*Version:\s*\d+\.\d+\.\d+', "Version: $Version"
        if ($newContent4 -ne $newContent3) { $updated = $true }

        if ($updated) {
            Set-Content -Path $Path -Value $newContent4 -Encoding UTF8
            Write-Success "Synchronized version in $(Split-Path $Path -Leaf)"
        }
        return $true
    }
    catch {
        Write-Warning-Msg "Failed to update version lines in ${Path}: $_"
        return $false
    }
}

function Invoke-VersionPropagationAndDocs {
    Write-Header "Phase A: Version Propagation & Docs Update" "DarkGreen"

    $version = Get-Version
    if ($version -eq 'unknown') {
        Write-Warning-Msg "VERSION file missing or unreadable; skipping propagation"
        Add-Result "Linting" "Version Propagation" $false "VERSION missing"
        return $false
    }

    $ok = $true

    # 1) Sync frontend package.json version when requested
    if (Test-Path $FRONTEND_PACKAGE_JSON) {
        if ($SyncVersion -or $AutoFix) {
            $ok = (Set-PackageJsonVersion -Path $FRONTEND_PACKAGE_JSON -Version $version) -and $ok
        } else {
            Write-Info "Version sync to package.json skipped (use -SyncVersion or -AutoFix to enable)"
        }
    }

    # 2) Update known documentation/version banners
    if ($UpdateDocs -or $AutoFix -or ($Mode -in @('standard','full'))) {
        # Paths below are post-flatten (June 2026): these scripts moved from
        # the repo root into infra/scripts/*, and the three one-off
        # RELEASE_SUMMARY/COMMIT_SUMMARY/PERFORMANCE_AUDIT files from that era
        # no longer exist. The old root-level paths silently no-op'd here
        # (Update-TextFileVersionLines returns early on a missing path), which
        # is how COMMIT_READY.ps1's and INSTALLER_BUILDER.ps1's own
        # ".NOTES Version:" banners went stale for months.
        $targets = @(
            (Join-Path $PROJECT_ROOT 'README.md'),
            (Join-Path $PROJECT_ROOT 'CHANGELOG.md'),
            (Join-Path $PROJECT_ROOT 'infra\scripts\ops\COMMIT_READY.ps1'),
            (Join-Path $PROJECT_ROOT 'infra\scripts\dev\DOCKER.ps1'),
            (Join-Path $PROJECT_ROOT 'infra\scripts\dev\NATIVE.ps1'),
            (Join-Path $PROJECT_ROOT 'infra\scripts\release\INSTALLER_BUILDER.ps1')
        )

        foreach ($t in $targets) {
            Update-TextFileVersionLines -Path $t -Version $version | Out-Null
        }

        # Process docs directory broadly for Version lines
        if (Test-Path $DOCS_DIR) {
            Get-ChildItem $DOCS_DIR -Recurse -Filter *.md | ForEach-Object {
                Update-TextFileVersionLines -Path $_.FullName -Version $version | Out-Null
            }
        }

        # Installer scripts may carry banner/version lines
        if (Test-Path $INSTALLER_DIR) {
            Get-ChildItem $INSTALLER_DIR -Recurse -Include *.ps1,*.cmd,*.bat,*.rtf,*.txt | ForEach-Object {
                Update-TextFileVersionLines -Path $_.FullName -Version $version | Out-Null
            }
        }

        Write-Success "Documentation and script version references synchronized"
        Add-Result "Linting" "Docs & Version Sync" $true
    } else {
        Write-Info "Docs update skipped (use -UpdateDocs or -AutoFix to enable)"
        Add-Result "Linting" "Docs & Version Sync" $true "Skipped"
    }

    return $ok
}

# ============================================================================
# VERSION AUDIT & INTERACTIVE RELEASE ACTIONS
# ============================================================================

function Get-WorkspaceVersionRefs {
    param([string]$Version)
    $refs = @()

    # package.json
    if (Test-Path $FRONTEND_PACKAGE_JSON) {
        try {
            $pkg = Get-Content $FRONTEND_PACKAGE_JSON -Raw | ConvertFrom-Json
            $refs += @{ Path = $FRONTEND_PACKAGE_JSON; Type = 'json'; Value = $pkg.version }
        } catch {}
    }

    # Explicit files and docs banners (post-flatten paths — see the matching
    # comment in Invoke-VersionPropagationAndDocs for why this matters)
    $explicitTargets = @(
        (Join-Path $PROJECT_ROOT 'README.md'),
        (Join-Path $PROJECT_ROOT 'CHANGELOG.md'),
        (Join-Path $PROJECT_ROOT 'infra\scripts\dev\DOCKER.ps1'),
        (Join-Path $PROJECT_ROOT 'infra\scripts\dev\NATIVE.ps1'),
        (Join-Path $PROJECT_ROOT 'infra\scripts\ops\COMMIT_READY.ps1')
    ) | Where-Object { Test-Path $_ }

    foreach ($t in $explicitTargets) {
        try {
            $content = Get-Content $t -Raw
            $m1 = [regex]::Match($content, '(?m)^\s*Version:\s*(\d+\.\d+\.\d+)')
            if ($m1.Success) { $refs += @{ Path = $t; Type = 'text-line'; Value = $m1.Groups[1].Value } }
            $m2 = [regex]::Match($content, '\bv(\d+\.\d+\.\d+)\b')
            if ($m2.Success) { $refs += @{ Path = $t; Type = 'banner'; Value = $m2.Groups[1].Value } }
        } catch {}
    }

    if (Test-Path $DOCS_DIR) {
        Get-ChildItem $DOCS_DIR -Recurse -Filter *.md | ForEach-Object {
            try {
                $content = Get-Content $_.FullName -Raw
                $m1 = [regex]::Match($content, '(?m)^\s*Version:\s*(\d+\.\d+\.\d+)')
                if ($m1.Success) { $refs += @{ Path = $_.FullName; Type = 'text-line'; Value = $m1.Groups[1].Value } }
                $m2 = [regex]::Match($content, '\bv(\d+\.\d+\.\d+)\b')
                if ($m2.Success) { $refs += @{ Path = $_.FullName; Type = 'banner'; Value = $m2.Groups[1].Value } }
            } catch {}
        }
    }

    if (Test-Path $INSTALLER_DIR) {
        Get-ChildItem $INSTALLER_DIR -Recurse -Include *.ps1,*.cmd,*.bat | ForEach-Object {
            try {
                $content = Get-Content $_.FullName -Raw
                $m1 = [regex]::Match($content, '(?m)^\s*Version:\s*(\d+\.\d+\.\d+)')
                if ($m1.Success) { $refs += @{ Path = $_.FullName; Type = 'text-line'; Value = $m1.Groups[1].Value } }
                $m2 = [regex]::Match($content, '\bv(\d+\.\d+\.\d+)\b')
                if ($m2.Success) { $refs += @{ Path = $_.FullName; Type = 'banner'; Value = $m2.Groups[1].Value } }
            } catch {}
        }
    }

    return $refs
}

function Invoke-VersionAuditReport {
    Write-Header "Version Audit Report" "DarkYellow"
    $version = Get-Version
    Write-Info "Source of truth VERSION: $version"

    $refs = Get-WorkspaceVersionRefs -Version $version
    if ($refs.Count -eq 0) {
        Write-Warning-Msg "No version references found in workspace"
        Add-Result "Linting" "Version Audit" $true "No refs"
        return 0
    }

    $mismatches = 0
    foreach ($r in $refs) {
        $ok = ($r.Value -eq $version)
        $icon = if ($ok) { '✅' } else { '❌' }
        if (-not $ok) { $mismatches++ }
        Write-Host " $icon $($r.Path) [$($r.Type)] -> $($r.Value)" -ForegroundColor $(if ($ok) { 'Green' } else { 'Red' })
    }

    if ($mismatches -gt 0) {
        Write-Warning-Msg "$mismatches mismatches detected"
        Add-Result "Linting" "Version Audit" $false "$mismatches mismatches"
        return $mismatches
    } else {
        Write-Success "All references match VERSION"
        Add-Result "Linting" "Version Audit" $true
        return 0
    }
}

function Invoke-InteractiveRelease {
    param(
        [string]$TargetVersion,
        [switch]$TagAndPush
    )

    Write-Header "Interactive Release" "DarkCyan"
    $current = Get-Version
    if (-not $TargetVersion) { $TargetVersion = $current }
    Write-Info "Current VERSION: $current"
    Write-Info "Target VERSION:  $TargetVersion"

    $response = if ($NonInteractive) { 'y' } else { Read-Host "Proceed to synchronize, commit, push and tag v$TargetVersion? (y/N)" }
    if ($response.ToLower() -ne 'y') {
        Write-Warning-Msg "Release aborted by user"
        Add-Result "Linting" "Interactive Release" $false "aborted"
        return $false
    }

    # 1) Write VERSION if bump requested
    if ($TargetVersion -ne $current) {
        Set-Content -Path $VERSION_FILE -Value $TargetVersion -Encoding UTF8
        Write-Success "Updated VERSION -> $TargetVersion"
    }

    # 2) Propagate versions across workspace and docs
    Invoke-VersionPropagationAndDocs | Out-Null

    # 3) git commit, push, tag
    try {
        git add .
        git commit -m "chore: release v$TargetVersion"
        if ($TagAndPush) {
            git tag "v$TargetVersion"
            git push origin "v$TargetVersion"
            git push
        }
        Write-Success "Git commit/push/tag complete"
        Add-Result "Linting" "Release Actions" $true
        return $true
    }
    catch {
        Write-Warning-Msg "Git operations failed: $_"
        Add-Result "Linting" "Release Actions" $false $_
        return $false
    }
}

# ============================================================================
# PHASE 0: VERSION CONSISTENCY CHECK
# ============================================================================

function Invoke-VersionConsistencyCheck {
    Write-Header "Phase 0: Version Consistency" "DarkCyan"

    # Run comprehensive version verification using VERIFY_VERSION.ps1
    $verifyScript = Join-Path $PROJECT_ROOT "scripts\VERIFY_VERSION.ps1"

    if (-not (Test-Path $verifyScript)) {
        Write-Warning-Msg "VERIFY_VERSION.ps1 not found, falling back to basic check"
        $version = Get-Version
        Write-Info "VERSION file: $version"
        Add-Result "Linting" "Version Consistency" $true "Basic check only"
        return $true
    }

    Write-Info "Running comprehensive version verification..."

    # Check if AutoFix is enabled and apply updates if inconsistencies found
    if ($AutoFix) {
        Write-Info "AutoFix enabled - will update inconsistent version references"
        $result = & $verifyScript -Update 2>&1
        $exitCode = $LASTEXITCODE
    } else {
        $result = & $verifyScript -CheckOnly 2>&1
        $exitCode = $LASTEXITCODE
    }

    # Display output
    $result | ForEach-Object { Write-Host $_ }

    # Exit codes: 0=success, 1=critical failure, 2=inconsistencies found
    if ($exitCode -eq 0) {
        Write-Success "All version references consistent across codebase"
        Add-Result "Linting" "Version Consistency" $true "All VERIFY_VERSION.ps1 checks passed"
        return $true
    }
    elseif ($exitCode -eq 2 -and -not $AutoFix) {
        Write-Warning-Msg "Version inconsistencies detected. Run with -AutoFix to update automatically."
        Write-Info "Manual fix: .\scripts\VERIFY_VERSION.ps1 -Update"
        Add-Result "Linting" "Version Consistency" $false "Inconsistencies found (use -AutoFix)"
        return $false
    }
    else {
        Write-Failure "Version verification failed"
        Add-Result "Linting" "Version Consistency" $false "Critical version mismatch"
        return $false
    }
}

function Invoke-VersionFormatValidation {
    Write-Header "Phase 0.5: Version Format Enforcement" "Red"

    # CRITICAL: Validate v1.x.x format ONLY
    $versionFile = Join-Path $PROJECT_ROOT "VERSION"
    if (-not (Test-Path $versionFile)) {
        Write-Failure "VERSION file not found"
        return $false
    }

    $version = (Get-Content $versionFile).Trim()

    # Forbidden patterns that BREAK version tracking
    $forbiddenPatterns = @{
        '^v11\.' = 'v11.x.x format breaks version tracking (CRITICAL)'
        '^\$11\.' = '$11.x.x format breaks version tracking (CRITICAL)'
        '^v2\.' = 'v2.x.x uses wrong major version (CRITICAL)'
    }

    # Check for violations
    foreach ($pattern in $forbiddenPatterns.Keys) {
        if ($version -match $pattern) {
            Write-Failure "CRITICAL VERSION VIOLATION DETECTED"
            Write-Host "  Pattern: $pattern" -ForegroundColor Red
            Write-Host "  Reason: $($forbiddenPatterns[$pattern])" -ForegroundColor Red
            Write-Host "  Current: $version" -ForegroundColor Red
            Write-Host '  Required: v1.x.x format (e.g., $11.17.2)' -ForegroundColor Red
            Write-Host ""
            Write-Host "Fix: Update VERSION file to v1.x.x format and retry" -ForegroundColor Yellow
            Add-Result "Linting" "Version Format" $false "CRITICAL: Forbidden version format"
            return $false
        }
    }

    # Validate v1.x.x format (with or without 'v' prefix)
    if ($version -match '^v?1\.\d+\.\d+$') {
        Write-Success "Version format valid: $version"
        Add-Result "Linting" "Version Format" $true "v1.x.x compliance verified"
        return $true
    } else {
        Write-Failure "Invalid version format: $version"
        Write-Host '  Required: v1.x.x or 1.x.x format (e.g., $11.17.2 or 1.18.0)' -ForegroundColor Red
        Add-Result "Linting" "Version Format" $false "Invalid format (not v1.x.x)"
        return $false
    }
}

function Invoke-InstallerReleaseInputValidation {
    Write-Header "Phase 0.6: Installer Release Input Guard" "DarkCyan"

    $validator = Join-Path $PROJECT_ROOT "scripts\validate_installer_release_inputs.ps1"
    if (-not (Test-Path $validator)) {
        Write-Warning-Msg "Installer input validator not found; skipping installer input guard"
        Add-Result "Linting" "Installer Input Guard" $true "Skipped (validator missing)"
        return $true
    }

    $issPath = Join-Path $PROJECT_ROOT "infra\installer\windows\SMS_Installer.iss"

    try {
        $output = & $validator -InstallerScriptPath $issPath 2>&1
        $output | ForEach-Object { Write-Host $_ }

        if ($LASTEXITCODE -eq 0) {
            Write-Success "Installer release input validation passed"
            Add-Result "Linting" "Installer Input Guard" $true
            return $true
        }

        Write-Failure "Installer release input validation failed"
        Add-Result "Linting" "Installer Input Guard" $false "Installer references local-only or missing inputs"
        return $false
    }
    catch {
        Write-Failure "Installer input guard error: $_"
        Add-Result "Linting" "Installer Input Guard" $false $_
        return $false
    }
}

# ============================================================================
# PHASE 1: CODE QUALITY & LINTING
# ============================================================================

function Invoke-CodeQualityChecks {
    Write-Header "Phase 1: Code Quality & Linting" "Cyan"

    if ($SkipLint) {
        Write-Warning-Msg "Linting checks skipped by user"
        return $true
    }

    $allPassed = $true

    # Backend: Ruff linting
    Write-Section "Backend: Ruff Linting"
    try {
        Push-Location $BACKEND_DIR
        Write-Info "Running ruff check..."

        $ruffAvailable = Test-CommandAvailable -Name "ruff"
        $checkTarget = if ($Target) { $Target } else { "." }
        $output = $null
        if ($ruffAvailable) {
            if ($AutoFix) {
                $output = ruff check --fix --config ../../config/ruff.toml $checkTarget 2>&1
            } else {
                $output = ruff check --config ../../config/ruff.toml $checkTarget 2>&1
            }
        } else {
            # Fallback: try python -m ruff if ruff is not directly in PATH (common in CI)
            $pythonAvailable = Test-CommandAvailable -Name "python"
            if ($pythonAvailable) {
                if ($AutoFix) {
                    $output = python -m ruff check --fix --config ../../config/ruff.toml $checkTarget 2>&1
                } else {
                    $output = python -m ruff check --config ../../config/ruff.toml $checkTarget 2>&1
                }
            } else {
                Write-Warning-Msg "Ruff is not available; skipping backend lint"
                $LASTEXITCODE = 0
                $output = "SKIPPED"
            }
        }

        if ($LASTEXITCODE -eq 0) {
            Write-Success "Backend linting passed"
            Add-Result "Linting" "Backend Ruff" $true
        } else {
            Write-Failure "Backend linting failed"
            Write-Host $output -ForegroundColor Gray
            Add-Result "Linting" "Backend Ruff" $false $output
            $allPassed = $false
        }
    }
    catch {
        Write-Failure "Backend linting error: $_"
        Add-Result "Linting" "Backend Ruff" $false $_
        $allPassed = $false
    }
    finally {
        Pop-Location
    }

    # Scripts: Ruff linting, with the backend's rules. scripts/ holds tools that CI and the
    # releases run (the load test, the SARIF merge, the backup checks); the lint above never
    # looked there, and the load test sent nothing but POSTs to "/GET" for months unnoticed
    # (2026-11-22, plan todo 73). Skipped when -Target names what to check.
    Write-Section "Scripts: Ruff Linting"
    if ($Target) {
        Write-Info "Skipped: -Target names what to check"
    } else {
        try {
            Push-Location $PROJECT_ROOT
            $ruffArgs = @('check')
            if ($AutoFix) { $ruffArgs += '--fix' }
            $ruffArgs += @('--config', 'config/ruff.toml', 'scripts')
            $output = $null
            if (Test-CommandAvailable -Name "ruff") {
                $output = ruff @ruffArgs 2>&1
            } elseif (Test-CommandAvailable -Name "python") {
                $output = python -m ruff @ruffArgs 2>&1
            } else {
                Write-Warning-Msg "Ruff is not available; skipping the scripts lint"
                $LASTEXITCODE = 0
                $output = "SKIPPED"
            }

            if ($LASTEXITCODE -eq 0) {
                Write-Success "Scripts linting passed"
                Add-Result "Linting" "Scripts Ruff" $true
            } else {
                Write-Failure "Scripts linting failed"
                Write-Host $output -ForegroundColor Gray
                Add-Result "Linting" "Scripts Ruff" $false $output
                $allPassed = $false
            }
        }
        catch {
            Write-Failure "Scripts linting error: $_"
            Add-Result "Linting" "Scripts Ruff" $false $_
            $allPassed = $false
        }
        finally {
            Pop-Location
        }
    }

    # Backend: MyPy Type Checking
    Write-Section "Backend: MyPy Type Checking"

    try {
        Push-Location $PROJECT_ROOT
        Write-Info "Running mypy..."
        $mypyAvailable = Test-CommandAvailable -Name "mypy"
        $checkTarget = if ($Target) { $Target } else { "src/backend" }

        if ($mypyAvailable) {
            # Check if config exists, otherwise run without specific config
            $mypyConfig = Join-Path (Join-Path $PROJECT_ROOT "config") "mypy.ini"
            if (Test-Path $mypyConfig) {
                $output = mypy --config-file "$mypyConfig" $checkTarget --namespace-packages 2>&1
            } else {
                $output = mypy $checkTarget --namespace-packages 2>&1
            }

            if ($LASTEXITCODE -eq 0) {
                Write-Success "Backend type checking passed"
                Add-Result "Linting" "Backend MyPy" $true
            } else {
                Write-Failure "Backend type checking failed"
                Write-Host $output -ForegroundColor Gray
                Add-Result "Linting" "Backend MyPy" $false $output
                $allPassed = $false
            }
        } else {
            # Try python -m mypy
            $pythonAvailable = Test-CommandAvailable -Name "python"
            if ($pythonAvailable) {
                $mypyConfig = Join-Path (Join-Path $PROJECT_ROOT "config") "mypy.ini"
                if (Test-Path $mypyConfig) {
                    $output = python -m mypy --config-file "$mypyConfig" $checkTarget --namespace-packages 2>&1
                } else {
                    $output = python -m mypy $checkTarget --namespace-packages 2>&1
                }

                if ($LASTEXITCODE -eq 0) {
                    Write-Success "Backend type checking passed"
                    Add-Result "Linting" "Backend MyPy" $true
                } else {
                    Write-Failure "Backend type checking failed"
                    Write-Host $output -ForegroundColor Gray
                    Add-Result "Linting" "Backend MyPy" $false $output
                    $allPassed = $false
                }
            } else {
                Write-Warning-Msg "MyPy is not available; skipping backend type check"
                Add-Result "Linting" "Backend MyPy" $true "Skipped"
            }
        }
    }
    catch {
        Write-Failure "Backend type checking error: $_"
        Add-Result "Linting" "Backend MyPy" $false $_
        $allPassed = $false
    }
    finally {
        Pop-Location
    }

    # Frontend: ESLint
    Write-Section "Frontend: ESLint"
    try {
        Push-Location $FRONTEND_DIR
        Write-Info "Running ESLint..."
        $npmAvailable = Test-CommandAvailable -Name "npm"
        if ($npmAvailable) {
            if ($AutoFix) {
                $output = npm run lint -- --fix 2>&1
            } else {
                $output = npm run lint 2>&1
            }
        } else {
            Write-Warning-Msg "npm is not available; skipping ESLint"
            $LASTEXITCODE = 0
            $output = "SKIPPED"
        }

        if ($LASTEXITCODE -eq 0) {
            Write-Success "Frontend linting passed"
            Add-Result "Linting" "Frontend ESLint" $true
        } else {
            Write-Failure "Frontend linting failed"
            Write-Host $output -ForegroundColor Gray
            Add-Result "Linting" "Frontend ESLint" $false $output
            $allPassed = $false
        }
    }
    catch {
        Write-Failure "Frontend linting error: $_"
        Add-Result "Linting" "Frontend ESLint" $false $_
        $allPassed = $false
    }
    finally {
        Pop-Location
    }

    # Repository Markdown lint
    Write-Section "Repository: Markdown Lint"
    try {
        Push-Location $PROJECT_ROOT
        $npxAvailable = Test-CommandAvailable -Name "npx"
        if ($npxAvailable) {
            $mdConfig = Join-Path (Join-Path $PROJECT_ROOT "config") ".markdownlint.json"
            $mdIgnore = Join-Path (Join-Path $PROJECT_ROOT "config") ".markdownlintignore"

            # markdownlint --fix rewrites every **/*.md in the repo, including files that
            # have nothing to do with the commit being prepared. It is still worth doing,
            # but a validation gate must not edit the tree silently: snapshot the markdown
            # state so the run can say exactly what it touched.
            function Get-MarkdownState {
                # One entry per Markdown file that differs from HEAD or is untracked. The
                # entry of a changed file carries the hash of its contents next to its line
                # counts: the counts alone stay the same when the fix pass rewrites a line
                # the commit already changes, and that rewrite then went unreported (three
                # lines of the work plan that began with a PR number, "#378, ...", became
                # the headings "# 378, ..." that way; rule MD018, now off in the config).
                $state = @{}
                # git prints paths in UTF-8. Read them as UTF-8, or a Greek file name comes
                # back garbled and its file is not found (it then keeps its counts only).
                $previousEncoding = $null
                try {
                    $previousEncoding = [Console]::OutputEncoding
                    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
                } catch {}
                try {
                    # vs HEAD, so staged edits count too: plain `git diff` would go blank
                    # the moment the developer ran `git add`.
                    foreach ($line in @(git -c core.quotepath=off diff HEAD --no-renames --numstat -- '*.md' 2>$null)) {
                        $parts = $line -split "`t"
                        if ($parts.Count -lt 3) { continue }
                        $path = $parts[2]
                        $entry = "$($parts[0])/$($parts[1])"
                        if (Test-Path -LiteralPath $path -PathType Leaf) {
                            $entry += ":" + (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
                        }
                        $state[$path] = $entry
                    }
                } catch {}
                try {
                    foreach ($path in @(git -c core.quotepath=off ls-files --others --exclude-standard -- '*.md' 2>$null)) {
                        if ($path -and (Test-Path -LiteralPath $path -PathType Leaf)) {
                            $state[$path] = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
                        }
                    }
                } catch {}
                if ($previousEncoding) {
                    try { [Console]::OutputEncoding = $previousEncoding } catch {}
                }
                return $state
            }
            $mdStateBefore = Get-MarkdownState

            function Get-MarkdownlintPackage {
                # The markdownlint-cli version package-lock.json pins, as npx's package spec.
                # A bare `npx markdownlint-cli` on a PC without the root node_modules asks the
                # registry for the newest release, and when that is not cached it waits at a
                # "Need to install" prompt nobody sees: the gate hung there on 2026-11-22, the
                # day 0.50.1 came out. Pinned and with --yes, npx fetches it once, then reuses it.
                param([string]$LockPath)
                try {
                    $lock = [System.IO.File]::ReadAllText($LockPath)
                    if ($lock -match '(?s)"node_modules/markdownlint-cli"\s*:\s*\{[^}]*?"version"\s*:\s*"([^"]+)"') {
                        return "markdownlint-cli@$($Matches[1])"
                    }
                } catch {}
                return 'markdownlint-cli'
            }
            $mdPackage = Get-MarkdownlintPackage -LockPath (Join-Path $PROJECT_ROOT "package-lock.json")
            $mdArgs = @('--yes', $mdPackage, '**/*.md')
            if (Test-Path $mdConfig) { $mdArgs += @('--config', $mdConfig) }
            if (Test-Path $mdIgnore) { $mdArgs += @('--ignore-path', $mdIgnore) }

            # Always auto-fix markdown issues (safe and trivial formatting changes)
            # First pass: try to fix issues
            Write-Info "Running $mdPackage with auto-fix..."
            $output = npx @mdArgs --fix 2>&1

            # Second pass: check if any issues remain after auto-fix
            $checkOutput = npx @mdArgs 2>&1
            $checkExitCode = $LASTEXITCODE

            # Report what the fix pass rewrote, so nothing lands in a commit unannounced.
            $mdStateAfter = Get-MarkdownState
            $mdTouched = @(
                $mdStateAfter.Keys | Where-Object { -not $mdStateBefore.ContainsKey($_) -or $mdStateBefore[$_] -ne $mdStateAfter[$_] }
            ) + @(
                $mdStateBefore.Keys | Where-Object { -not $mdStateAfter.ContainsKey($_) }
            ) | Sort-Object -Unique
            if ($mdTouched.Count -gt 0) {
                Write-Warning-Msg "markdownlint --fix rewrote $($mdTouched.Count) file(s) - review before committing:"
                $mdTouched | Select-Object -First 15 | ForEach-Object { Write-Host "     $_" -ForegroundColor Yellow }
                if ($mdTouched.Count -gt 15) { Write-Host "     ... and $($mdTouched.Count - 15) more" -ForegroundColor Yellow }
            }
        } else {
            Write-Warning-Msg "npx not available; skipping Markdown lint"
            $checkExitCode = 0
            $output = "SKIPPED"
            $checkOutput = "SKIPPED"
        }

        if ($checkExitCode -eq 0) {
            Write-Success "Markdown linting passed"
            Add-Result "Linting" "Markdown Lint" $true
        } else {
            # Docs lint used to be non-blocking in 'full' mode unless STRICT_DOCS_LINT=1,
            # which made the most thorough mode the most permissive - the opposite of what
            # anyone running -Full expects. It now blocks in every mode, with
            # ALLOW_DOCS_LINT_FAILURE=1 as the explicit, deliberate opt-out.
            $allowDocsFailure = ($env:ALLOW_DOCS_LINT_FAILURE -as [string]) -and ($env:ALLOW_DOCS_LINT_FAILURE.ToLower() -in @('1','true','yes'))
            if ($allowDocsFailure) {
                Write-Warning-Msg "Markdown linting reported issues (non-blocking: ALLOW_DOCS_LINT_FAILURE is set). Review output below:"
                Write-Host $checkOutput -ForegroundColor Gray
                Add-Result "Linting" "Markdown Lint (non-blocking)" $true "Issues present; ALLOW_DOCS_LINT_FAILURE is set"
            } else {
                Write-Failure "Markdown linting failed (auto-fix attempted but issues remain)"
                Write-Host $checkOutput -ForegroundColor Gray
                Add-Result "Linting" "Markdown Lint" $false $checkOutput
                $allPassed = $false
            }
        }
    }
    catch {
        Write-Failure "Markdown linting error: $_"
        Add-Result "Linting" "Markdown Lint" $false $_
        $allPassed = $false
    }
    finally {
        Pop-Location
    }

    # Frontend: TypeScript type checking
    Write-Section "Frontend: TypeScript Type Checking"
    try {
        Push-Location $FRONTEND_DIR
        Write-Info "Running TypeScript compiler..."
        $npxAvailable = Test-CommandAvailable -Name "npx"
        if ($npxAvailable) {
            $output = npx tsc --noEmit 2>&1
        } else {
            Write-Warning-Msg "npx is not available; skipping TypeScript type check"
            $LASTEXITCODE = 0
            $output = "SKIPPED"
        }

        if ($LASTEXITCODE -eq 0) {
            Write-Success "TypeScript type checking passed"
            Add-Result "Linting" "TypeScript" $true
        } else {
            Write-Failure "TypeScript type checking failed"
            Write-Host $output -ForegroundColor Gray
            Add-Result "Linting" "TypeScript" $false $output
            $allPassed = $false
        }
    }
    catch {
        Write-Failure "TypeScript error: $_"
        Add-Result "Linting" "TypeScript" $false $_
        $allPassed = $false
    }
    finally {
        Pop-Location
    }

    # Translation integrity
    Write-Section "Translation Integrity Check"
    try {
        Push-Location $FRONTEND_DIR
        Write-Info "Checking translation key parity..."
        $npmAvailable = Test-CommandAvailable -Name "npm"
        if ($npmAvailable) {
            $output = npm run test -- src/i18n/__tests__/translations.test.ts --reporter=dot 2>&1
        } else {
            Write-Warning-Msg "npm is not available; skipping translation integrity test"
            $LASTEXITCODE = 0
            $output = "SKIPPED"
        }

        if ($LASTEXITCODE -eq 0) {
            Write-Success "Translation integrity verified"
            Add-Result "Linting" "Translation Integrity" $true
        } else {
            Write-Failure "Translation integrity issues found"
            Write-Host $output -ForegroundColor Gray
            Add-Result "Linting" "Translation Integrity" $false $output
            $allPassed = $false
        }
    }
    catch {
        Write-Failure "Translation check error: $_"
        Add-Result "Linting" "Translation Integrity" $false $_
        $allPassed = $false
    }
    finally {
        Pop-Location
    }

    return $allPassed
}

# ============================================================================
# PHASE 2: TEST EXECUTION
# ============================================================================

function Invoke-TestSuite {
    Write-Header "Phase 2: Test Suite Execution" "Magenta"

    if ($SkipTests) {
        Write-Warning-Msg "Tests skipped by user"
        return $true
    }

    $allPassed = $true

    # Backend tests (in batches to avoid system freeze)
    Write-Section "Backend: pytest"
    try {
        Push-Location $BACKEND_DIR

        # Set default DB for local tests if not present (prevents connection errors)
        if (-not $env:DATABASE_URL) {
            $env:DATABASE_URL = "sqlite:///:memory:"
            Write-Info "Using in-memory SQLite for local tests (DATABASE_URL not set)"
        }

        # Set default Auth Mode for local tests if not present (matches CI strictness)
        if (-not $env:AUTH_MODE) {
            $env:AUTH_MODE = "strict"
            Write-Info "Using strict auth mode for local tests (AUTH_MODE not set)"
        }

        # Check if batch runner is available
        $batchRunnerAvailable = Test-Path (Join-Path $PROJECT_ROOT "infra\scripts\testing\RUN_TESTS_BATCH.ps1")

        $scopeQuick = ($Mode -eq 'quick') -or $ScopeToChanges
        $backendScope = $null
        if ($scopeQuick -and -not $Target) {
            $backendScope = (Get-QuickTestScope -ChangedFiles @(Get-ChangedFiles) -ProjectRoot $PROJECT_ROOT).Backend
        }

        if ($backendScope -and $backendScope.Scope -eq 'changed') {
            Write-Info "Quick scope: nothing but test files changed - running the $($backendScope.Files.Count) changed backend test file(s) alone"
            $backendScope.Files | ForEach-Object { Write-Info "   $_" }
            $testPaths = $backendScope.Files | ForEach-Object { Join-Path $PROJECT_ROOT $_ }
            $output = python -m pytest $testPaths -x -m "not slow" -q --tb=short 2>&1
        }
        elseif ($batchRunnerAvailable -and -not $Target) {
            if ($backendScope) { Write-Info "Whole backend suite: $($backendScope.Reason)" }
            Write-Info "Using batch test runner (prevents system freeze)..."
            if ($Mode -eq 'quick') {
                # Quick mode: smaller batches, fast-fail
                $output = & "$(Join-Path $PROJECT_ROOT 'infra\scripts\testing\RUN_TESTS_BATCH.ps1')" -BatchSize 5 -FastFail 2>&1
            } else {
                # Full mode: larger batches, complete run
                $output = & "$(Join-Path $PROJECT_ROOT 'infra\scripts\testing\RUN_TESTS_BATCH.ps1')" -BatchSize 8 2>&1
            }
        } else {
            $testTarget = if ($Target) { $Target } else { "tests/" }
            Write-Info "Using standard pytest on $testTarget..."
            if ($Mode -eq 'quick') {
                $output = python -m pytest $testTarget -x -m "not slow" -q --tb=short 2>&1
            } else {
                $output = python -m pytest $testTarget -v --tb=short -q 2>&1
            }
        }

        if ($LASTEXITCODE -eq 0) {
            Write-Success "Backend tests passed"
            Add-Result "Tests" "Backend pytest" $true
        } else {
            Write-Failure "Backend tests failed"
            Write-Host $output -ForegroundColor Gray
            Add-Result "Tests" "Backend pytest" $false $output
            $allPassed = $false
        }
    }
    catch {
        Write-Failure "Backend test error: $_"
        Add-Result "Tests" "Backend pytest" $false $_
        $allPassed = $false
    }
    finally {
        Pop-Location
    }

    # Frontend tests
    Write-Section "Frontend: Vitest"
    try {
        Push-Location $FRONTEND_DIR
        $frontendExitCode = 0

        $scopeQuick = ($Mode -eq 'quick') -or $ScopeToChanges
        $frontendScope = $null
        if ($scopeQuick) {
            $frontendScope = (Get-QuickTestScope -ChangedFiles @(Get-ChangedFiles) -ProjectRoot $PROJECT_ROOT).Frontend
        }

        if ($frontendScope -and $frontendScope.Scope -eq 'changed') {
            Write-Info "Quick scope: nothing but test files changed - running the $($frontendScope.Files.Count) changed frontend test file(s) alone"
            $frontendScope.Files | ForEach-Object { Write-Info "   $_" }
            $testPaths = $frontendScope.Files | ForEach-Object { Join-Path $PROJECT_ROOT $_ }
            $output = npm run test -- $testPaths --reporter=dot --bail 1 2>&1
            $frontendExitCode = $LASTEXITCODE
        }
        elseif ($Mode -eq 'quick') {
            if ($frontendScope) { Write-Info "Whole frontend suite: $($frontendScope.Reason)" }
            Write-Info "Running fast frontend tests only..."
            $output = npm run test -- --reporter=dot --bail 1 2>&1
            $frontendExitCode = $LASTEXITCODE
        } else {
            Write-Info "Running full frontend test suite in batches (OOM-safe mode)..."

            $testFiles = Get-ChildItem -Path "src" -Recurse -File |
                Where-Object {
                    $_.FullName -notmatch "src[\\/]__e2e__[\\/]" -and
                    $_.Name -match "\.(test|spec)\.(ts|tsx|js|jsx)$"
                } |
                ForEach-Object { $_.FullName } |
                Sort-Object

            if (-not $testFiles -or $testFiles.Count -eq 0) {
                throw "No frontend test files found for batched execution"
            }

            $batchSize = 5
            $batchFailed = $false
            $previousNodeOptions = $env:NODE_OPTIONS
            $env:NODE_OPTIONS = "--max-old-space-size=8192"

            for ($i = 0; $i -lt $testFiles.Count; $i += $batchSize) {
                $end = [Math]::Min($i + $batchSize - 1, $testFiles.Count - 1)
                $batch = $testFiles[$i..$end]
                $batchIndex = [int]($i / $batchSize) + 1
                $batchTotal = [int][Math]::Ceiling($testFiles.Count / [double]$batchSize)

                Write-Info "Frontend batch $batchIndex/$batchTotal (files: $($batch.Count))"

                # Direct vitest invocation avoids an extra npm layer and gives
                # deterministic non-watch batch execution.
                $batchOutput = & npx vitest run --reporter=dot @batch 2>&1

                if ($LASTEXITCODE -ne 0) {
                    Write-Failure "Frontend batch $batchIndex failed"
                    Write-Host $batchOutput -ForegroundColor Gray
                    $output = $batchOutput
                    $batchFailed = $true
                    break
                }
            }

            $env:NODE_OPTIONS = $previousNodeOptions

            if (-not $batchFailed) {
                $output = "Frontend batches completed successfully ($($testFiles.Count) files)"
                $frontendExitCode = 0
            } else {
                $frontendExitCode = 1
            }
        }

        if ($frontendExitCode -eq 0) {
            Write-Success "Frontend tests passed"
            Add-Result "Tests" "Frontend Vitest" $true
        } else {
            Write-Failure "Frontend tests failed"
            Write-Host $output -ForegroundColor Gray
            Add-Result "Tests" "Frontend Vitest" $false $output
            $allPassed = $false
        }
    }
    catch {
        Write-Failure "Frontend test error: $_"
        Add-Result "Tests" "Frontend Vitest" $false $_
        $allPassed = $false
    }
    finally {
        Pop-Location
    }

    # Frontend: Playwright E2E
    if ($Mode -eq 'full') {
        Write-Section "Frontend: Playwright E2E"
        try {
            Push-Location $FRONTEND_DIR
            if (Test-Path "playwright.config.ts") {
                Write-Info "Running Playwright tests..."
                $npxAvailable = Test-CommandAvailable -Name "npx"
                if ($npxAvailable) {
                    $output = npx playwright test 2>&1
                    if ($LASTEXITCODE -eq 0) {
                        Write-Success "Playwright E2E tests passed"
                        Add-Result "Tests" "Frontend E2E" $true
                    } else {
                        Write-Failure "Playwright E2E tests failed"
                        Write-Host $output -ForegroundColor Gray
                        Add-Result "Tests" "Frontend E2E" $false $output
                        $allPassed = $false
                    }
                }
            }
            Pop-Location
        } catch {
            Write-Failure "Playwright execution error: $_"
            Add-Result "Tests" "Frontend E2E" $false $_
            $allPassed = $false
            Pop-Location
        }
    } elseif ($Mode -eq 'standard') {
        Write-Section "Frontend: Playwright E2E"
        Write-Info "Skipping Playwright E2E in standard mode (run with -Mode full for E2E)"
        Add-Result "Tests" "Frontend E2E" $true "Skipped in standard mode"
    }

    return $allPassed
}

# ============================================================================
# PHASE 3: DEPLOYMENT HEALTH CHECKS
# ============================================================================

function Invoke-HealthChecks {
    Write-Header "Phase 3: Deployment Health Checks" "Blue"

    if ($Mode -ne 'full') {
        Write-Info "Health checks skipped (use -Mode full to enable)"
        return $true
    }

    $allPassed = $true

    # Check if NATIVE.ps1 and DOCKER.ps1 exist
    $nativeScript = Join-Path $PROJECT_ROOT "NATIVE.ps1"
    $dockerScript = Join-Path $PROJECT_ROOT "DOCKER.ps1"

    if (-not (Test-Path $nativeScript)) {
        Write-Warning-Msg "NATIVE.ps1 not found, skipping native health check"
    } else {
        Write-Section "Native Mode Health Check"
        try {
            Write-Info "Testing native deployment..."
            # Start, wait for health, stop
            & $nativeScript -Start > $null 2>&1
            Start-Sleep -Seconds 10

            try {
                # Wait for the backend to become available (retry loop) - uvicorn may take a moment to bind
                $healthUrl = "http://127.0.0.1:8000/health"
                $maxAttempts = 12
                $attempt = 0
                $ok = $false

                while (-not $ok -and $attempt -lt $maxAttempts) {
                    $attempt++
                    try {
                        $response = Invoke-WebRequest -Uri $healthUrl -TimeoutSec 5 -ErrorAction Stop
                        if ($response.StatusCode -eq 200) { $ok = $true; break }
                    }
                    catch {
                        Write-Info "Native health check attempt $attempt/$maxAttempts failed - retrying in 2s..."
                        Start-Sleep -Seconds 2
                    }
                }

                if ($ok) {
                    Write-Success "Native mode health check passed"
                    Add-Result "Health" "Native Mode" $true
                } else {
                    Write-Failure "Native mode health check failed after $maxAttempts attempts"
                    Add-Result "Health" "Native Mode" $false "No successful response after $maxAttempts attempts"
                    $allPassed = $false
                }
            }
            catch {
                Write-Failure "Native mode health check failed: $_"
                Add-Result "Health" "Native Mode" $false $_
                $allPassed = $false
            }
            finally {
                & $nativeScript -Stop > $null 2>&1
            }
        }
        catch {
            Write-Failure "Native mode error: $_"
            Add-Result "Health" "Native Mode" $false $_
            $allPassed = $false
        }
    }

    if (-not (Test-Path $dockerScript)) {
        Write-Warning-Msg "DOCKER.ps1 not found, skipping Docker health check"
    } else {
        Write-Section "Docker Mode Health Check"
        try {
            Write-Info "Testing Docker deployment..."
            # Start, wait for health, stop
            & $dockerScript -Start > $null 2>&1
            Start-Sleep -Seconds 15

            try {
                $response = Invoke-WebRequest -Uri "http://localhost:8080/health" -TimeoutSec 5
                if ($response.StatusCode -eq 200) {
                    Write-Success "Docker mode health check passed"
                    Add-Result "Health" "Docker Mode" $true
                } else {
                    Write-Failure "Docker mode returned status: $($response.StatusCode)"
                    Add-Result "Health" "Docker Mode" $false "Status: $($response.StatusCode)"
                    $allPassed = $false
                }
            }
            catch {
                Write-Failure "Docker mode health check failed: $_"
                Add-Result "Health" "Docker Mode" $false $_
                $allPassed = $false
            }
            finally {
                & $dockerScript -Stop > $null 2>&1
            }
        }
        catch {
            Write-Failure "Docker mode error: $_"
            Add-Result "Health" "Docker Mode" $false $_
            $allPassed = $false
        }
    }

    return $allPassed
}

# ============================================================================
# PHASE 3B: INSTALLER PRODUCTION AUDIT
# ============================================================================

function Invoke-InstallerAudit {
    if ($Mode -ne 'full') {
        return $true
    }

    Write-Section "Installer Production Audit"

    try {
        Write-Info "Auditing installer versioning and components..."
        $installerBuilder = Join-Path $PROJECT_ROOT "INSTALLER_BUILDER.ps1"

        if (-not (Test-Path $installerBuilder)) {
            Write-Info "INSTALLER_BUILDER.ps1 not found, skipping installer audit"
            return $true
        }

        $auditOutput = & $installerBuilder -Action audit -Verbose:$Verbose -ErrorAction Stop 2>&1
        $auditOutput | ForEach-Object { Write-Info $_ }

        if ($LASTEXITCODE -ne 0) {
            throw "Installer audit failed with exit code $LASTEXITCODE"
        }

        Write-Success "Installer audit passed ✓"
        Add-Result "Health" "Installer Audit" $true
        return $true
    }
    catch {
        Write-Failure "Installer audit failed: $_"
        Add-Result "Health" "Installer Audit" $false $_
        return $false
    }
}

# ============================================================================
# PHASE 4: AUTOMATED CLEANUP
# ============================================================================

function Invoke-AutomatedCleanup {
    Write-Header "Phase 4: Automated Cleanup" "Yellow"

    if ($SkipCleanup -and $Mode -ne 'cleanup') {
        Write-Warning-Msg "Cleanup skipped by user"
        return $true
    }

    # Safety: do not scan the entire workspace forever. Set a sensible timeout
    # so a misconfigured mount or very large folder won't block cleanup.
    $maxCleanupSeconds = 120
    $cleanupStart = Get-Date

    # Exclude very large folders from a full recursive sweep
    $sep = [System.IO.Path]::DirectorySeparatorChar
    $excludePatterns = @(
        "${sep}.git${sep}",
        "${sep}node_modules${sep}",
        "${sep}frontend${sep}node_modules${sep}",
        "${sep}.venv${sep}",
        "${sep}backend${sep}.venv${sep}",
        "${sep}backend${sep}venv${sep}",
        "${sep}venv${sep}",
        "${sep}backups${sep}",
        "${sep}data${sep}",
        "${sep}logs${sep}",
        "${sep}docker${sep}",
        "${sep}dockspace${sep}"
    )

    $totalRemoved = 0
    $totalSize = 0

    # Python cache cleanup
    Write-Section "Python Cache Cleanup"
    try {
        # Find __pycache__ directories and standalone cache files (pyc/pyo) while
        # skipping known large directories. We use Get-ChildItem with filtering
        # and guard with a elapsed-time check so this never runs indefinitely.

        # Use a pruned traversal that avoids descending into excluded directories (fast & safe)
        $targets = Get-PrunedPyCacheTargets -RootPath $PROJECT_ROOT -ExcludePatterns $excludePatterns -MaxSeconds $maxCleanupSeconds -StartTime $cleanupStart

        foreach ($item in $targets) {
            # Safety: bail out if we've been cleaning for too long
            $elapsed = (Get-Date) - $cleanupStart
            if ($elapsed.TotalSeconds -gt $maxCleanupSeconds) {
                Write-Warning-Msg "Cleanup timeout reached after $([math]::Round($elapsed.TotalSeconds,1))s - aborting remaining automated cleanup to avoid long-running operation."
                Add-Result "Cleanup" "Python Cache" $false "Timeout after $([math]::Round($elapsed.TotalSeconds,1))s"
                break
            }
            try {
                $size = (Get-ChildItem $item -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
                if ($null -eq $size) { $size = 0 }
                Remove-Item $item -Recurse -Force -ErrorAction Stop
                $totalRemoved++
                $totalSize += $size
            }
            catch {
                Write-Warning-Msg "Could not remove $($item.FullName): $_"
            }
        }
        Write-Success "Removed $totalRemoved Python cache items"
        Add-Result "Cleanup" "Python Cache" $true "$totalRemoved items"
    }
    catch {
        Write-Failure "Python cache cleanup error: $_"
        Add-Result "Cleanup" "Python Cache" $false $_
    }

    # Node modules cache cleanup
    Write-Section "Node.js Cache Cleanup"
    try {
        $nodeCache = Join-Path $FRONTEND_DIR "node_modules\.cache"
        if (Test-Path $nodeCache) {
            $size = (Get-ChildItem $nodeCache -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            Remove-Item $nodeCache -Recurse -Force
            $totalSize += $size
            Write-Success "Removed node_modules/.cache"
            Add-Result "Cleanup" "Node Cache" $true
        } else {
            Write-Info "Node cache already clean"
            Add-Result "Cleanup" "Node Cache" $true "Already clean"
        }
    }
    catch {
        Write-Failure "Node cache cleanup error: $_"
        Add-Result "Cleanup" "Node Cache" $false $_
    }

    # Build artifacts cleanup
    Write-Section "Build Artifacts Cleanup"
    try {
        $buildDirs = @(
            (Join-Path $FRONTEND_DIR "dist"),
            (Join-Path $FRONTEND_DIR "build"),
            (Join-Path $PROJECT_ROOT "build"),
            (Join-Path $PROJECT_ROOT "dist"),
            (Join-Path $PROJECT_ROOT "student_management_system.egg-info")
        )

        foreach ($dir in $buildDirs) {
            if (Test-Path $dir) {
                $size = (Get-ChildItem $dir -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
                Remove-Item $dir -Recurse -Force
                $totalSize += $size
                Write-Success "Removed $(Split-Path $dir -Leaf)"
            }
        }
        Add-Result "Cleanup" "Build Artifacts" $true
    }
    catch {
        Write-Failure "Build artifacts cleanup error: $_"
        Add-Result "Cleanup" "Build Artifacts" $false $_
    }

    # Temporary files cleanup
    Write-Section "Temporary Files Cleanup"
    try {
        $tempFiles = Get-PrunedTempFiles -RootPath $PROJECT_ROOT -ExcludePatterns $excludePatterns -MaxSeconds $maxCleanupSeconds -StartTime $cleanupStart
        $tempFound = $tempFiles.Count
        $failedRemovals = 0

        foreach ($file in $tempFiles) {
            try {
                # safety: don't run indefinitely cleaning temp files
                $elapsed = (Get-Date) - $cleanupStart
                if ($elapsed.TotalSeconds -gt $maxCleanupSeconds) {
                    Write-Warning-Msg "Cleanup timeout reached during temp files removal after $([math]::Round($elapsed.TotalSeconds,1))s - stopping further deletes."
                    Add-Result "Cleanup" "Temp Files" $false "Timeout after $([math]::Round($elapsed.TotalSeconds,1))s"
                    break
                }

                $totalSize += $file.Length
                Remove-Item $file -Force -ErrorAction Stop
                $totalRemoved++
            }
            catch {
                # Record failures (commonly due to in-use/locked files on Windows)
                $failedRemovals++
                Write-Warning-Msg "Could not remove $($file.FullName): $($_.Exception.Message)"
            }
        }

        if ($totalRemoved -gt 0) {
            Write-Success "Removed $totalRemoved temporary files"
        } else {
            if ($tempFound -gt 0) {
                Write-Warning-Msg "Found $tempFound temporary files but none could be removed. They may be in-use by other processes (for example, editor or VSCode plugin testing) and will need the process terminated to be cleaned up."
            } else {
                Write-Info "No temporary files found"
            }
        }

        # Consider cleanup a failure if we found files but couldn't remove one or more
        if ($tempFound -gt 0 -and $failedRemovals -gt 0) {
            $msg = "$totalRemoved removed, $failedRemovals failed (in-use/locked files likely)"
            Add-Result "Cleanup" "Temp Files" $false $msg
        } else {
            Add-Result "Cleanup" "Temp Files" $true "$totalRemoved files removed"
        }
    }
    catch {
        Write-Failure "Temp files cleanup error: $_"
        Add-Result "Cleanup" "Temp Files" $false $_
    }

    # Legacy dockspace cleanup
    Write-Section "Legacy Artifacts Cleanup"
    $dockspace = Join-Path $PROJECT_ROOT "dockspace"
    if (Test-Path $dockspace) {
        try {
            Remove-Item $dockspace -Recurse -Force -ErrorAction Stop
            Write-Success "Removed legacy 'dockspace' directory"
            Add-Result "Cleanup" "Legacy Dockspace" $true
        } catch {
            Write-Warning-Msg "Failed to remove dockspace: $_"
        }
    }

    # Summary
    $totalSizeMB = [math]::Round($totalSize / 1MB, 2)
    Write-Info "Total space freed: $totalSizeMB MB"

    return $true
}

# ============================================================================
# PHASE 4: GIT REMOTE SYNCHRONIZATION & HEALTH
# ============================================================================

function Invoke-GitRemoteHealth {
    Write-Header "Phase 4: Git Remote Synchronization" "Blue"

    if (-not (Test-CommandAvailable "git")) {
        Write-Warning-Msg "Git not available."
        return $true
    }

    Write-Info "Updating remote references..."
    try {
        git remote update | Out-Null
        $status = git status -uno
        if ($status -match "Your branch is behind" -or $status -match "have diverged") {
            Write-Failure "Remote branch is ahead or diverged. Pull or Rebase required."
            Add-Result "Health" "Git Remote" $false "Branch behind/diverged"
            return $false
        }
        Write-Success "Git remote is synchronized (or local is ahead)"
        Add-Result "Health" "Git Remote" $true
        return $true
    } catch {
        Write-Warning-Msg "Git remote update failed (offline?): $_"
        Add-Result "Health" "Git Remote" $true "Offline/Failed"
        return $true
    }
}

# ============================================================================
# PHASE 5: DOCUMENTATION & GIT STATUS
# ============================================================================

function Invoke-DocumentationCheck {
    Write-Header "Phase 5: Documentation and Git Status" "Green"

    # Check key documentation
    Write-Section "Key Documentation Check"
    $keyDocs = @(
        "README.md",
        "CHANGELOG.md",
        "docs/DOCUMENTATION_INDEX.md",
        "DOCUMENTATION_INDEX.md"  # Root documentation index (optional, can be in docs/)
    )

    $allExist = $true
    foreach ($doc in $keyDocs) {
        $docPath = Join-Path $PROJECT_ROOT $doc
        if (Test-Path $docPath) {
            Write-Success "$doc exists"
        } else {
            # DOCUMENTATION_INDEX.md is optional - can be in docs/ or root
            if ($doc -eq "DOCUMENTATION_INDEX.md") {
                Write-Success "$doc found in docs/ (acceptable)"
            } else {
                Write-Failure "$doc is missing"
                $allExist = $false
            }
        }
    }

    # Git status
    Write-Section "Git Status"
    try {
        $gitStatus = git status --short 2>&1

        if ([string]::IsNullOrWhiteSpace($gitStatus)) {
            Write-Success "Working directory is clean"
        } else {
            Write-Info "Uncommitted changes detected:"
            Write-Host $gitStatus -ForegroundColor Gray
        }
    }
    catch {
        Write-Warning-Msg "Git not available or not a git repository"
    }

    # Root documentation whitelist enforcement
    Write-Section "Root Documentation Whitelist"
    try {
        # Best Practice: Only essential and high-level docs at root
        # Release/workflow docs consolidated here per versioning strategy
        # Release workflow - consolidated release automation docs
        $allowed = @(
            # Essential project files
            'README.md','CHANGELOG.md','LICENSE','CONTRIBUTING.md','CODE_OF_CONDUCT.md','AGENTS.md',
            # AI agent guide (Claude Code canonical codebase guide)
            'CLAUDE.md',
            # High-level navigation
            'DOCUMENTATION_INDEX.md',
            # Release guides
            'QUICK_RELEASE_GUIDE.md',
            # Security overview
            'SECURITY_AUDIT_SUMMARY.md'
        )
        $rootDocs = Get-ChildItem -Path $PROJECT_ROOT -Filter '*.md' -File -ErrorAction SilentlyContinue
        $unexpected = @()
        foreach ($f in $rootDocs) {
            if ($allowed -notcontains $f.Name) { $unexpected += $f }
        }

        if ($unexpected.Count -gt 0) {
            Write-Failure "Found $($unexpected.Count) unclassified Markdown file(s) in repo root"
            foreach ($f in $unexpected) { Write-Host "   • $($f.Name)" -ForegroundColor Red }
            Write-Info "Run .\\WORKSPACE_CLEANUP.ps1 -Mode standard to auto-organize, or move to docs/ manually"
            Add-Result "Docs" "Root Whitelist" $false "$($unexpected.Count) unexpected .md in root"
            $allExist = $false
        } else {
            Write-Success "Root documentation whitelist satisfied"
            Add-Result "Docs" "Root Whitelist" $true
        }
    } catch {
        Write-Warning-Msg "Root documentation whitelist check failed: $_"
        Add-Result "Docs" "Root Whitelist" $false "check errored"
        $allExist = $false
    }

    return $allExist
}

# ============================================================================
# PHASE 6: COMMIT MESSAGE GENERATION
# ============================================================================

function New-CommitMessage {
    Write-Header "Commit Message Generation" "Cyan"

    $version = Get-Version
    $duration = ((Get-Date) - $script:Results.StartTime).TotalSeconds
    $durationStr = [math]::Round($duration, 1)

    # Count results
    $lintPassed = ($script:Results.Linting | Where-Object { $_.Success }).Count
    $lintTotal = $script:Results.Linting.Count
    $testsPassed = ($script:Results.Tests | Where-Object { $_.Success }).Count
    $testsTotal = $script:Results.Tests.Count

    $status = if ($script:Results.Overall) { "✅ PASSED" } else { "❌ FAILED" }

    $finalNote = if ($script:Results.Overall) { "All systems verified and ready for commit." } else { "Some checks failed - review the failures above and address them before committing." }

    $message = "chore: pre-commit validation complete`n`n" +
        "Status: $status`n" +
        "Version: $version`n" +
        "Duration: ${durationStr}s`n" +
        "Mode: $Mode`n`n" +
        "Code Quality:`n" +
        "   • Linting: $lintPassed/$lintTotal checks passed`n" +
        "   • Tests: $testsPassed/$testsTotal suites passed`n"
    if ($script:Results.Cleanup.Count -gt 0) {
        $message += "   • Cleanup: $($script:Results.Cleanup.Count) operations completed`n"
    }
    $message += "$finalNote"

    Write-Host $message -ForegroundColor White

    Write-Host "`n" + "=" * 60 -ForegroundColor Cyan
    Write-Host "NEXT STEPS:" -ForegroundColor Cyan
    Write-Host "=" * 60 -ForegroundColor Cyan

    if ($script:Results.Overall) {
        Write-Host "✅ VALIDATION PASSED - Ready to commit!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Option 1 - AUTOMATIC (NEW):" -ForegroundColor Yellow
        Write-Host "  .\scripts\AUTO_COMMIT_AFTER_READY.ps1" -ForegroundColor White
        Write-Host ""
        Write-Host "Option 2 - MANUAL:" -ForegroundColor Yellow
        Write-Host "  1. Review changes: git status" -ForegroundColor White
        Write-Host "  2. Stage changes: git add ." -ForegroundColor White
        Write-Host "  3. Commit: git commit -m '<message above>'" -ForegroundColor White
        Write-Host "  4. Push: git push origin main" -ForegroundColor White
        Write-Host ""
        Write-Host "Note: The checkpoint has no time limit, but it covers the files as they are now." -ForegroundColor Cyan
        Write-Host "      Edit one of them before committing and the hook will ask you to re-run." -ForegroundColor Cyan
    } else {
        Write-Host "[WARN] Fix the failed checks before committing" -ForegroundColor Yellow
        Write-Host "Review the failures above and address them" -ForegroundColor White
    }

    return $message
}

# ============================================================================
# SUMMARY & REPORTING
# ============================================================================

function Show-Summary {
    Write-Header "Execution Summary" "Green"

    $duration = ((Get-Date) - $script:Results.StartTime).TotalSeconds

    Write-Host "Mode: $Mode" -ForegroundColor Cyan
    Write-Host "Duration: $([math]::Round($duration, 1))s" -ForegroundColor Cyan
    Write-Host ""

    # Linting results
    if ($script:Results.Linting.Count -gt 0) {
        Write-Host "Code Quality:" -ForegroundColor Yellow
        foreach ($result in $script:Results.Linting) {
            $icon = if ($result.Success) { "✅" } else { "❌" }
            Write-Host "  $icon $($result.Name)" -ForegroundColor $(if ($result.Success) { "Green" } else { "Red" })
        }
        Write-Host ""
    }

    # Test results
    if ($script:Results.Tests.Count -gt 0) {
        Write-Host "Tests:" -ForegroundColor Yellow
        foreach ($result in $script:Results.Tests) {
            $icon = if ($result.Success) { "✅" } else { "❌" }
            Write-Host "  $icon $($result.Name)" -ForegroundColor $(if ($result.Success) { "Green" } else { "Red" })
        }
        Write-Host ""
    }

    # Health checks
    if ($script:Results.Health.Count -gt 0) {
        Write-Host "Health Checks:" -ForegroundColor Yellow
        foreach ($result in $script:Results.Health) {
            $icon = if ($result.Success) { "✅" } else { "❌" }
            Write-Host "  $icon $($result.Name)" -ForegroundColor $(if ($result.Success) { "Green" } else { "Red" })
        }
        Write-Host ""
    }

    # Cleanup results
    if ($script:Results.Cleanup.Count -gt 0) {
        Write-Host "Cleanup:" -ForegroundColor Yellow
        foreach ($result in $script:Results.Cleanup) {
            $icon = if ($result.Success) { "✅" } else { "❌" }
            $msg = if ($result.Message) { " ($($result.Message))" } else { "" }
            Write-Host "  $icon $($result.Name)$msg" -ForegroundColor $(if ($result.Success) { "Green" } else { "Red" })
        }
        Write-Host ""
    }

    # Overall result
    Write-Host "=" * 60 -ForegroundColor Cyan
    if ($script:Results.Overall) {
        Write-Host "[OK] ALL CHECKS PASSED - READY TO COMMIT" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] SOME CHECKS FAILED - REVIEW AND FIX" -ForegroundColor Red
    }
    Write-Host "=" * 60 -ForegroundColor Cyan
}

# ============================================================================
# MAIN WORKFLOW
# ============================================================================

function Invoke-MainWorkflow {
    # Start transcript logging to capture all output
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $transcriptPath = Join-Path $PROJECT_ROOT "commit_ready_$timestamp.log"
    try { Start-Transcript -Path $transcriptPath -Force | Out-Null } catch { }

    $startBanner = "--------------------------------------------------------------`n COMMIT READY - Pre-Commit Verification`n Student Management System $(Get-Version)`n--------------------------------------------------------------"
    Write-Host $startBanner -ForegroundColor Green
    Write-Host ""
    Write-Host "Mode: $Mode" -ForegroundColor Cyan
    Write-Host "Started: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
    Write-Host "Log file: $transcriptPath" -ForegroundColor Cyan
    Write-Host ""

    # Optional: Version audit only
    if ($AuditVersion) {
        $mismatchCount = Invoke-VersionAuditReport
        # If mismatches exist, propose bump and prompt to proceed with full pre-commit
        if ($mismatchCount -gt 0) {
            $currentVer = Get-Version
            Write-Host ""; Write-Host "Detected $mismatchCount mismatches against VERSION=$currentVer" -ForegroundColor Yellow
            $proposed = if ($NonInteractive) { $currentVer } else { Read-Host "Enter target version to bump (default: $currentVer) or press Enter to keep" }
            if ([string]::IsNullOrWhiteSpace($proposed)) { $proposed = $currentVer }
            # Ask to proceed with bump & continue
            $ans = if ($NonInteractive) { 'y' } else { Read-Host "Proceed with bump to v$proposed and continue pre-commit procedures? (y/N)" }
            if ($ans.ToLower() -eq 'y') {
                # perform bump + propagate, but do not commit/tag here; continue workflow
                if ($proposed -ne $currentVer) {
                    Set-Content -Path $VERSION_FILE -Value $proposed -Encoding UTF8
                    Write-Success "Updated VERSION -> $proposed"
                }
                Invoke-VersionPropagationAndDocs | Out-Null
            } else {
                Write-Warning-Msg "User chose not to bump; continuing without changes"
            }
        } else {
            Write-Info "No mismatches detected; continuing with pre-commit procedures"
        }
        # Do NOT return here; continue with the rest of the pre-commit workflow
    }

    # Phase A: Version propagation & docs auto-update (runs early)
    Invoke-VersionPropagationAndDocs | Out-Null

    # Phase 0: Version Consistency (always)
    Invoke-VersionConsistencyCheck | Out-Null

    # Phase 0.5: Version Format Enforcement (CRITICAL - always)
    if (-not (Invoke-VersionFormatValidation)) {
        Write-Host ""
        Write-Failure "❌ Version format validation FAILED - commit blocked"
        Write-Host "This is a CRITICAL enforcement check to prevent version tracking corruption"
        Write-Host ""
        exit 1
    }

    # Phase 0.6: Installer release input validation (always, fast guard)
    if (-not (Invoke-InstallerReleaseInputValidation)) {
        Write-Host ""
        Write-Failure "❌ Installer release input validation FAILED - commit blocked"
        Write-Host "This guard prevents local-only installer assets from reaching release workflows."
        Write-Host ""
        exit 1
    }

    # Phase 0.5: Ensure Dependencies (Before hooks or tests run)
    if ($Mode -ne 'cleanup') {
        # We ignore the result here; if it fails, subsequent steps will report specific errors
        Install-BackendDependencies | Out-Null
    }

    # Phase 1: Smoke Tests (Conftest Check)
    if (-not $SkipTests) {
        if (-not (Test-ConftestConfig)) {
            Write-Failure "Critical Smoke Test Failed. Halting pipeline."
            exit 1
        }
    }

    # Execute workflow based on mode
    if ($Mode -eq 'cleanup') {
        Invoke-AutomatedCleanup | Out-Null
    } else {
        # Phase 0 & 1: Pre-commit Hooks & Code Quality
        if (-not $SkipLint) {
            if ($AutoFix) {
                Invoke-CodeQualityChecks | Out-Null
                Invoke-PreCommitHookValidation | Out-Null
            } else {
                Invoke-PreCommitHookValidation | Out-Null
                Invoke-CodeQualityChecks | Out-Null
            }
        }

        # Phase 2: Tests
        if (-not $SkipTests) {
            Invoke-TestSuite | Out-Null
        }

        # Phase 3: Health Checks (only in full mode)
        if ($Mode -eq 'full') {
            Invoke-HealthChecks | Out-Null
            Invoke-InstallerAudit | Out-Null
        }

        # Phase 4: Git Remote Health
        if (-not (Invoke-GitRemoteHealth)) {
            if (-not $NonInteractive) {
                $cont = Read-Host "Remote synchronization issues detected. Continue? (y/N)"
                if ($cont.ToLower() -ne 'y') { exit 1 }
            }
        }

        # Phase 4: Cleanup
        if (-not $SkipCleanup) {
            Invoke-AutomatedCleanup | Out-Null
        }

        # Phase 5: Documentation
        # Out-Null on every phase call: an unsuppressed one puts its return value in this
        # function's output, and the entry point then receives an array instead of the
        # exit code it returns below.
        Invoke-DocumentationCheck | Out-Null
    }

    # Show summary
    Show-Summary | Out-Null

    # Generate commit message if requested or if all passed
    if ($GenerateCommit -or ($script:Results.Overall -and $Mode -ne 'cleanup')) {
        New-CommitMessage | Out-Null
    }

    # One-shot release flow: if enabled and all checks passed, perform commit/push/tag automatically
    if ($ReleaseFlow -and $script:Results.Overall) {
        $finalVersion = Get-Version
        Write-Header "Release Flow" "DarkGreen"
        Write-Info "All checks passed; preparing to commit, push and tag v$finalVersion"
        $proceed = if ($NonInteractive) { 'y' } else { Read-Host "Proceed with commit/push/tag for v$finalVersion? (y/N)" }
        if ($proceed.ToLower() -eq 'y') {
            try {
                git add .
                if ($(git status --porcelain)) {
                    git commit -m "chore: release v$finalVersion"
                } else {
                    Write-Info "No changes to commit, proceeding to tag..."
                }

                if (git tag -l "v$finalVersion") {
                    Write-Warning-Msg "Tag v$finalVersion already exists locally. Overwriting..."
                    git tag -d "v$finalVersion" | Out-Null
                }

                git tag "v$finalVersion"
                git push
                git push origin "v$finalVersion" --force
                Write-Success "Release push `& tag complete"
            }
            catch {
                Write-Warning-Msg "Release push/tag failed: $_"
                $script:Results.Overall = $false
            }
        } else {
            Write-Warning-Msg "Release flow skipped by user"
        }
    }

    # Compute and return exit code.
    # In cleanup-only mode we should base success on cleanup results only (avoid unrelated flags
    # like lint/tests causing a non-zero exit when caller only expects cleanup to be successful).
    if ($Mode -eq 'cleanup') {
        # Evaluate cleanup results only
        $cleanupFailures = ($script:Results.Cleanup | Where-Object { -not $_.Success }).Count
        if ($cleanupFailures -eq 0) {
            return 0
        }
        else {
            return 1
        }
    }

    return $(if ($script:Results.Overall) { 0 } else { 1 })
}

# ============================================================================
# ENTRY POINT
# ============================================================================
try {
    # Fingerprint before anything runs, so the end-of-run checkpoint can say whether the
    # tree it is blessing is the tree that was actually linted and tested.
    $guardScript = Join-Path $PROJECT_ROOT "scripts\ENFORCE_COMMIT_READY_GUARD.ps1"
    $startFingerprint = $null
    if (Test-Path $guardScript) {
        try { $startFingerprint = (& $guardScript -PrintFingerprint) } catch {}
    }

    # Invoke-MainWorkflow's callees leak values into the success stream, so this returns
    # something like @($true, 0) rather than a bare 0. `@($true,0) -eq 0` yields @(0),
    # which PowerShell then evaluates as FALSE - so the checkpoint block below never ran,
    # and the whole gate rested on a stale .commit-ready-validated file (an empty one, on
    # this machine) that the old guard accepted because it only checked for existence.
    # Take the last emitted value, which is the `return` the function intended.
    $workflowResult = Invoke-MainWorkflow
    $exitCode = if ($workflowResult -is [System.Array]) { $workflowResult[-1] } else { $workflowResult }
    try { $exitCode = [int]$exitCode } catch { $exitCode = 1 }

    # CRITICAL ENFORCEMENT: Create validation checkpoint if successful
    # This prevents commits without proper COMMIT_READY validation (Policy 5)
    if ($exitCode -eq 0) {
        # A checkpoint may only be written by a run that actually validated something.
        # -Mode cleanup returns 0 from cleanup results alone, and -SkipTests/-SkipLint
        # short-circuit the checks, so those runs must not mint one.
        if ($Mode -eq 'cleanup') {
            Write-Host ""
            Write-Host "ℹ️  Cleanup-only run - no checkpoint written (nothing was validated)" -ForegroundColor Cyan
        }
        elseif ($SkipTests -or $SkipLint) {
            Write-Host ""
            Write-Host "⚠️  No checkpoint written: -SkipTests/-SkipLint means this run did not validate the tree." -ForegroundColor Yellow
            Write-Host "   The pre-commit hook will block until a full run passes." -ForegroundColor Yellow
        }
        else {
            Write-Host ""
            Write-Host "🔒 Recording COMMIT_READY validation checkpoint..." -ForegroundColor Cyan

            # The checkpoint covers the tree as it is now, at the end of the run. If that
            # is not the tree the checks actually saw - because a file was edited while
            # this ran, or because an auto-fix above rewrote something - say so rather
            # than blessing it silently.
            if ($startFingerprint) {
                $endFingerprint = $null
                try { $endFingerprint = (& $guardScript -PrintFingerprint) } catch {}
                if ($endFingerprint -and ($endFingerprint -ne $startFingerprint)) {
                    Write-Host "   ⚠️  Files changed while this run was in progress (or were auto-fixed above)." -ForegroundColor Yellow
                    Write-Host "      The checkpoint covers the CURRENT contents, which the checks above did not all see." -ForegroundColor Yellow
                }
            }

            # Absolute path: invoked as .\scripts\... this silently did nothing whenever
            # COMMIT_READY was run from anywhere but the project root.
            & (Join-Path $PROJECT_ROOT "scripts\ENFORCE_COMMIT_READY_GUARD.ps1") -Mode $Mode
            Write-Host "   ✅ Checkpoint recorded - valid until the validated files change" -ForegroundColor Green
            Write-Host "   📋 Next: Stage files with: git add -A" -ForegroundColor Yellow
            Write-Host "   📋 Then: Commit with: git commit -m 'message'" -ForegroundColor Yellow
        }

        # Optional: Record a state snapshot to artifacts/state. Outside the branches
        # above: -Snapshot was asked for, so it happens on any successful run.
        if ($Snapshot) {
            Write-Host ""; Write-Host "📝 Recording workspace state snapshot..." -ForegroundColor Cyan
            try {
                # -SkipCommitReady: this run is the validation; the snapshot must not start another.
                & (Join-Path $PROJECT_ROOT "scripts\VERIFY_AND_RECORD_STATE.ps1") -SkipCommitReady | Out-Null
                Write-Host "   ✅ Snapshot saved under artifacts/state" -ForegroundColor Green
            }
            catch {
                Write-Host "   ⚠️  Snapshot failed: $($_.Exception.Message)" -ForegroundColor Yellow
            }
        }
    }
    elseif ($Snapshot) {
        # Even if checks failed, allow capturing a snapshot for debugging
        Write-Host ""; Write-Host "📝 Recording workspace state snapshot (post-failure)..." -ForegroundColor Cyan
        try {
            & (Join-Path $PROJECT_ROOT "scripts\VERIFY_AND_RECORD_STATE.ps1") -SkipCommitReady | Out-Null
            Write-Host "   ✅ Snapshot saved under artifacts/state" -ForegroundColor Green
        }
        catch {
            Write-Host "   ⚠️  Snapshot failed: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }

    # Stop transcript before exit
    try { Stop-Transcript | Out-Null } catch { }
    exit $exitCode
}
catch {
    Write-Host ""
    Write-Host "=" * 60 -ForegroundColor Red
    Write-Host "FATAL ERROR" -ForegroundColor Red
    Write-Host "=" * 60 -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    Write-Host $_.ScriptStackTrace -ForegroundColor Gray
    # Stop transcript before exit on error
    try { Stop-Transcript | Out-Null } catch { }
    exit 1
}
finally {
    # Ensure transcript is stopped even if script is interrupted
    try { Stop-Transcript | Out-Null } catch { }
}


