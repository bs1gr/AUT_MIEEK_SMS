"""COMMIT_READY's dependency step gets past a ruff.exe that the editor is running (todo 96).

The editor's "ruff server" runs the venv's ruff.exe. When the ruff pin had moved, pip had to
replace that file: it moves the old one to %TEMP%, which from a venv on another drive is a copy
and a delete, and Windows does not delete a running program. The install failed with "Access is
denied" and RELEASE_READY stopped at its pre-flight (November, 14 and 22 December 2026).

Install-BackendDependencies is taken from COMMIT_READY.ps1 itself and run under pwsh against a
really running ruff.exe. pip is a stand-in that does what pip does from another drive (delete
the old program, write the new one), so that the test does not depend on the PC having two.
"""

import os
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

PWSH = shutil.which("pwsh") or ""
pytestmark = pytest.mark.skipif(
    sys.platform != "win32" or not PWSH, reason="Windows file locks, and pwsh, are required"
)

REPO_ROOT = Path(__file__).resolve().parents[3]
COMMIT_READY = REPO_ROOT / "infra" / "scripts" / "ops" / "COMMIT_READY.ps1"

HARNESS = r"""
param([string]$Script, [string]$Backend)
$ErrorActionPreference = 'Stop'

$tokens = $null; $parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Script, [ref]$tokens, [ref]$parseErrors)
$functions = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)
foreach ($wanted in 'Test-CommandAvailable', 'Move-RuffExeAside', 'Restore-RuffExe', 'Install-BackendDependencies') {
    $def = $functions | Where-Object { $_.Name -eq $wanted } | Select-Object -First 1
    if ($def) { . ([scriptblock]::Create($def.Extent.Text)) }
}

function Write-Section { param($Title) }
function Write-Info { param($Message) Write-Host $Message }
function Write-Success { param($Message) Write-Host $Message }
function Write-Failure { param($Message) Write-Host $Message }
function Write-Warning-Msg { param($Message) Write-Host $Message }
function Add-Result { param($Category, $Name, $Passed, $Details) }

$script:Results = @{ BackendDepsInstalled = $false }
$BACKEND_DIR = $Backend
if (Install-BackendDependencies) { exit 0 } else { exit 1 }
"""

# Stands in for pip, beside ruff.exe as a venv's pip is. "installed" holds ruff's version.
FAKE_PIP = r"""
import os
import re
import sys
from pathlib import Path

scripts = Path(__file__).parent
exe = scripts / "ruff.exe"
installed = scripts / "installed"
arguments = sys.argv[1:]

if arguments[:2] == ["show", "ruff"]:
    print("Name: ruff")
    print("Version: " + installed.read_text())
elif arguments[0] == "install":
    pin = re.search(r"^ruff==(\S+)", Path(arguments[-1]).read_text(), re.M)
    if pin:
        (scripts / "exe_at_install").write_text(str(exe.exists()))
        if os.environ.get("FAKE_PIP_FAILS"):
            sys.exit("ERROR: no matching distribution")
        if pin.group(1) != installed.read_text():
            if exe.exists():
                exe.unlink()  # PermissionError while it runs
            exe.write_bytes(b"ruff " + pin.group(1).encode())
            installed.write_text(pin.group(1))
"""

PROGRAM = Path(os.environ.get("SystemRoot", r"C:\Windows")) / "System32" / "PING.EXE"


class Venv:
    def __init__(self, root: Path, pinned: str, installed: str = "1.0.0"):
        self.root = root
        self.scripts = root / "Scripts"
        self.scripts.mkdir()
        self.backend = root / "backend"
        self.backend.mkdir()
        self.exe = self.scripts / "ruff.exe"
        shutil.copy(PROGRAM, self.exe)
        (self.scripts / "installed").write_text(installed)
        (self.scripts / "fake_pip.py").write_text(FAKE_PIP, encoding="utf-8")
        (self.scripts / "pip.cmd").write_text(f'@"{sys.executable}" "%~dp0fake_pip.py" %*\n')
        (self.backend / "requirements.txt").write_text("fastapi\n")
        (self.backend / "requirements-dev.txt").write_text(f"ruff=={pinned}\n")

    def install_dependencies(self, **environment: str) -> subprocess.CompletedProcess:
        harness = self.root / "harness.ps1"
        harness.write_text(HARNESS, encoding="utf-8")
        env = {**os.environ, **environment}
        env["PATH"] = f"{self.scripts}{os.pathsep}{env['PATH']}"
        arguments = [PWSH, "-NoProfile", "-NonInteractive", "-File", str(harness)]
        arguments += ["-Script", str(COMMIT_READY), "-Backend", str(self.backend)]
        return subprocess.run(
            arguments, env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=180
        )

    def aside(self) -> list[Path]:
        return sorted(self.scripts.glob("ruff.exe.old-*"))


@pytest.fixture
def run_program():
    """Start a program and keep it running until the test ends, as the editor keeps ruff server."""
    started = []

    def start(program: Path) -> subprocess.Popen:
        process = subprocess.Popen(
            [str(program), "-n", "600", "127.0.0.1"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
        )
        started.append(process)
        return process

    yield start
    for process in started:
        process.kill()
        process.wait()


def test_a_moved_pin_is_installed_while_ruff_is_running(tmp_path, run_program):
    venv = Venv(tmp_path, pinned="1.0.1")
    server = run_program(venv.exe)

    done = venv.install_dependencies()

    assert done.returncode == 0, done.stdout + done.stderr
    assert venv.exe.read_bytes() == b"ruff 1.0.1"
    assert server.poll() is None, "the editor's ruff server must be left running"


def test_ruff_exe_is_not_touched_when_the_pin_has_not_moved(tmp_path):
    venv = Venv(tmp_path, pinned="1.0.0")

    done = venv.install_dependencies()

    assert done.returncode == 0, done.stdout + done.stderr
    assert (venv.scripts / "exe_at_install").read_text() == "True"
    assert venv.exe.read_bytes() == PROGRAM.read_bytes()
    assert venv.aside() == []


def test_a_failed_install_leaves_ruff_exe_where_it_was(tmp_path, run_program):
    venv = Venv(tmp_path, pinned="1.0.1")
    run_program(venv.exe)

    done = venv.install_dependencies(FAKE_PIP_FAILS="1")

    assert done.returncode == 1, done.stdout + done.stderr
    assert venv.exe.read_bytes() == PROGRAM.read_bytes()
    assert venv.aside() == []


def test_a_run_that_was_killed_mid_install_is_repaired(tmp_path):
    venv = Venv(tmp_path, pinned="1.0.0")
    venv.exe.rename(venv.scripts / "ruff.exe.old-killed")

    done = venv.install_dependencies()

    assert done.returncode == 0, done.stdout + done.stderr
    assert venv.exe.read_bytes() == PROGRAM.read_bytes()
    assert venv.aside() == []


def test_copies_left_by_earlier_runs_are_removed_once_nothing_runs_them(tmp_path, run_program):
    venv = Venv(tmp_path, pinned="1.0.0")
    free = venv.scripts / "ruff.exe.old-free"
    free.write_bytes(b"old")
    held = venv.scripts / "ruff.exe.old-held"
    shutil.copy(PROGRAM, held)
    run_program(held)

    done = venv.install_dependencies()

    assert done.returncode == 0, done.stdout + done.stderr
    assert venv.aside() == [held]
