"""The weekly dependency audit ignores one advisory, and the reason it is safe still holds (todo 95).

GHSA-rr9w-vmjp-9cg9 (CVE-2026-137940, published 2026-12-22): Pillow's ``ImageMath`` divide and
modulo overflow on ``INT32_MIN / -1`` and crash the process. It covers Pillow <= 13.0.0, the latest
release, so there is nothing to upgrade to, and it turned ``Backend Dependency Audit`` red for
every pull request that touches ``requirements*.txt`` and for the weekly run. Pillow cannot be
dropped (``reportlab`` needs it for the PDF reports), so ``backend-deps.yml`` passes
``--ignore-vuln GHSA-rr9w-vmjp-9cg9`` to pip-audit.

That is only safe while nothing calls ``ImageMath``. These tests pin the premise: the ignore list
is exactly this one id (a second ignore must be a decision, not a drive-by), no Python file of
ours uses ``ImageMath``, and neither does ``reportlab``, the one package that pulls Pillow in. A
``reportlab`` update that starts to use it fails here, in Dependabot's own pull request.

Remove the flag, the id below and these tests once a Pillow release lists the advisory as fixed.
"""

from __future__ import annotations

import importlib.util
import os
import re
from collections.abc import Iterator
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parents[3]
AUDIT_WORKFLOWS = [
    REPO_ROOT / ".github" / "workflows" / "backend-deps.yml",
    REPO_ROOT / ".github" / "workflows" / "ci-cd-pipeline.yml",
]
IGNORED_ADVISORIES = ["GHSA-rr9w-vmjp-9cg9"]
# Built here so that this file does not contain the word it looks for.
IMAGE_MATH = "Image" + "Math"

# Folders that hold code that is not ours (environments, caches, build output) or test code.
SKIPPED_DIRS = {".git", ".venv", "venv", "node_modules", "__pycache__", "site-packages", "dist", "build", "tests"}


def _python_files(root: Path) -> Iterator[Path]:
    for folder, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIPPED_DIRS and not d.endswith(".dist-info")]
        for name in files:
            if name.endswith(".py"):
                yield Path(folder) / name


def test_the_audit_ignores_exactly_the_pillow_advisory():
    ignored_by_workflow = {
        path.name: set(re.findall(r"--ignore-vuln[ =](\S+)", path.read_text(encoding="utf-8")))
        for path in AUDIT_WORKFLOWS
    }
    assert all(ignored == set(IGNORED_ADVISORIES) for ignored in ignored_by_workflow.values()), (
        f"audit workflows ignore {ignored_by_workflow}; the only advisory with a reason on record "
        f"is {IGNORED_ADVISORIES}. A new ignore needs its own reason, test and plan todo."
    )


def test_our_code_never_calls_imagemath():
    users = [
        str(path.relative_to(REPO_ROOT))
        for folder in ("src", "scripts", "infra", "tools")
        if (REPO_ROOT / folder).is_dir()
        for path in _python_files(REPO_ROOT / folder)
        if IMAGE_MATH in path.read_text(encoding="utf-8", errors="replace")
    ]
    assert not users, f"{users} use {IMAGE_MATH}: the Pillow advisory is no longer unreachable"


def test_reportlab_never_calls_imagemath():
    spec = importlib.util.find_spec("reportlab")  # looks the package up without importing it
    if spec is None or not spec.submodule_search_locations:
        pytest.skip("reportlab is not installed here")
    users = [
        str(path)
        for location in spec.submodule_search_locations
        for path in _python_files(Path(location))
        if IMAGE_MATH in path.read_text(encoding="utf-8", errors="replace")
    ]
    assert not users, (
        f"reportlab now uses {IMAGE_MATH} ({users[:3]}): the Pillow advisory GHSA-rr9w-vmjp-9cg9 "
        "is reachable through the PDF reports; do not ignore it any longer"
    )


def test_the_workflow_says_why_and_where_the_premise_is_pinned():
    backend_workflow = AUDIT_WORKFLOWS[0].read_text(encoding="utf-8")
    ci_workflow = AUDIT_WORKFLOWS[1].read_text(encoding="utf-8")
    assert "test_audit_ignores.py" in backend_workflow
    assert "plan todo 95" in backend_workflow
    assert "GHSA-rr9w-vmjp-9cg9" in ci_workflow
