"""mypy's configuration names only modules mypy sees, and mypy is pinned (plan todo 94).

mypy runs on ``src/backend`` from the repository root, so it names every checked file
``src.backend.<...>``. Until 2026-12-22 ``config/mypy.ini`` carried eight sections written for
``backend.<...>`` (and ``tests.*``) that matched no checked file: the routers, ``main``,
``admin_routes`` and ``error_handlers`` were type-checked although the file said they were not
(an error planted in each, and a ``list-item`` error in ``report_exporters``, was reported with
the sections in place). Renaming them to ``src.backend.<...>``, as the first version of #584
did, would have switched that checking off; so the file now carries none, and this test refuses
any per-module section that cannot match.

``mypy`` was only a floor (``>=``) in ``requirements-dev.txt``, so a new release turned ``main``
red before Dependabot's pull request arrived (21 December 2026). It is pinned like ``ruff``, and
Dependabot gets it out of the weekly group so that its pull request fails by itself.
"""

from __future__ import annotations

import configparser
import re
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[3]
MYPY_INI = REPO_ROOT / "config" / "mypy.ini"
REQUIREMENTS_DEV = REPO_ROOT / "src" / "backend" / "requirements-dev.txt"
DEPENDABOT = REPO_ROOT / ".github" / "dependabot.yml"


def _mypy_config() -> configparser.ConfigParser:
    parser = configparser.ConfigParser(interpolation=None)
    parser.read(MYPY_INI, encoding="utf-8")
    return parser


def test_every_per_module_section_names_a_module_mypy_checks():
    sections = [name for name in _mypy_config().sections() if name != "mypy"]
    dead = [name for name in sections if not name.startswith("mypy-src.backend.")]
    assert not dead, (
        f"{dead} cannot match: mypy names the checked files src.backend.<...>, so a section "
        "written for backend.<...> (or tests.*) applies to nothing. Delete it, or write it with "
        "the src.backend. prefix and show with a planted error that it does what it says."
    )


def test_migrations_and_tests_stay_out_of_mypy_by_exclude():
    # The dead [mypy-backend.migrations.*] and [mypy-backend.tests.*] sections were never what
    # kept these out of the check; `exclude` is.
    exclude = re.compile(_mypy_config()["mypy"]["exclude"])
    assert exclude.search("src/backend/migrations/versions/abc_example.py")
    assert exclude.search("src/backend/tests/test_example.py")
    assert not exclude.search("src/backend/routers/routers_exports.py")
    assert not exclude.search("src/backend/main.py")


def test_mypy_is_pinned_exactly_like_ruff():
    lines = REQUIREMENTS_DEV.read_text(encoding="utf-8").splitlines()
    mypy_lines = [line for line in lines if re.match(r"mypy\b", line)]
    assert len(mypy_lines) == 1, mypy_lines
    assert re.match(r"mypy==\d+\.\d+\.\d+(\s+#.*)?$", mypy_lines[0]), (
        f"{mypy_lines[0]!r}: a floor lets a new mypy release turn main red before Dependabot's "
        "pull request arrives; pin it with == (ruff is pinned the same way)"
    )


def test_dependabot_takes_mypy_out_of_the_weekly_group():
    text = DEPENDABOT.read_text(encoding="utf-8")
    start = text.index("pip-minor-patch:")
    group = text[start : text.index("commit-message:", start)]
    assert re.search(r'exclude-patterns:\s*\n\s*-\s*"mypy"', group), (
        "mypy stays in the pip-minor-patch group: a new release then fails the whole group's "
        "pull request instead of a pull request of its own"
    )
