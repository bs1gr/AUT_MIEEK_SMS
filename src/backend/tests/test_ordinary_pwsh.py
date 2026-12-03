"""The test run starts an ordinary pwsh, not the Microsoft Store edition.

Starting the Store edition (an alias in a ``WindowsApps`` folder) goes through Windows' package
activation. On 2026-12-03 that blocked for minutes inside ``CreateProcess`` and six commit gates
were stopped as hung (see ``ordinary_pwsh.py``). ``conftest.py`` puts the folder of an ordinary
``pwsh`` first on PATH when the Store's would otherwise be found.

The first tests build a PATH of their own from folders with a stand-in ``pwsh`` in them, so they
run on any system. The last one looks at the PATH of this very test run.
"""

from __future__ import annotations

import os
from pathlib import Path
import shutil
import sys

import pytest

from backend.tests.ordinary_pwsh import in_store_folder, ordinary_pwsh_first

PWSH_FILE = "pwsh.exe" if sys.platform == "win32" else "pwsh"


def _folder_with_pwsh(folder: Path) -> str:
    """A folder that holds something ``shutil.which("pwsh")`` accepts."""
    folder.mkdir(parents=True)
    stand_in = folder / PWSH_FILE
    stand_in.write_bytes(b"")
    stand_in.chmod(0o755)
    return str(folder)


def _folder_without_pwsh(folder: Path) -> str:
    folder.mkdir(parents=True)
    return str(folder)


def _path(*folders: str) -> str:
    return os.pathsep.join(folders)


def test_the_store_pwsh_found_first_gives_way_to_an_ordinary_one(tmp_path: Path) -> None:
    store = _folder_with_pwsh(tmp_path / "Local" / "Microsoft" / "WindowsApps" / "Microsoft.PowerShell_8wekyb3d8bbwe")
    tools = _folder_without_pwsh(tmp_path / "tools")
    ordinary = _folder_with_pwsh(tmp_path / "Program Files" / "PowerShell" / "7")
    before = _path(store, tools, ordinary)
    found_before = shutil.which("pwsh", path=before)
    assert found_before is not None and in_store_folder(found_before), "the Store's pwsh is the one found first"

    after = ordinary_pwsh_first(before)

    assert after == _path(ordinary, store, tools)
    found_after = shutil.which("pwsh", path=after)
    assert found_after is not None and Path(found_after).parent == Path(ordinary)


def test_the_folder_name_counts_in_any_letter_case(tmp_path: Path) -> None:
    store = _folder_with_pwsh(tmp_path / "windowsapps")
    ordinary = _folder_with_pwsh(tmp_path / "PowerShell" / "7")

    assert ordinary_pwsh_first(_path(store, ordinary)) == _path(ordinary, store)


def test_an_ordinary_pwsh_found_first_leaves_the_path_alone(tmp_path: Path) -> None:
    ordinary = _folder_with_pwsh(tmp_path / "PowerShell" / "7")
    store = _folder_with_pwsh(tmp_path / "WindowsApps")
    before = _path(ordinary, store)

    assert ordinary_pwsh_first(before) == before


def test_the_store_pwsh_as_the_only_one_stays(tmp_path: Path) -> None:
    store = _folder_with_pwsh(tmp_path / "WindowsApps")
    tools = _folder_without_pwsh(tmp_path / "tools")
    before = _path(tools, store)

    assert ordinary_pwsh_first(before) == before


def test_a_path_without_pwsh_stays(tmp_path: Path) -> None:
    before = _path(_folder_without_pwsh(tmp_path / "a"), _folder_without_pwsh(tmp_path / "b"))

    assert ordinary_pwsh_first(before) == before
    assert ordinary_pwsh_first("") == ""


def test_the_other_folders_keep_their_order_and_the_empty_entries(tmp_path: Path) -> None:
    store = _folder_with_pwsh(tmp_path / "WindowsApps")
    first = _folder_without_pwsh(tmp_path / "first")
    second = _folder_without_pwsh(tmp_path / "second")
    ordinary = _folder_with_pwsh(tmp_path / "PowerShell" / "7")
    later = _folder_with_pwsh(tmp_path / "PowerShell" / "preview")

    after = ordinary_pwsh_first(_path(first, store, "", second, ordinary, later, ordinary))

    assert after == _path(ordinary, first, store, "", second, later)


def test_this_test_run_starts_an_ordinary_pwsh_when_the_pc_has_one() -> None:
    """What conftest.py did to the PATH of this run: the one the other test files read."""
    path = os.environ.get("PATH", "")
    ordinary = [
        folder
        for folder in path.split(os.pathsep)
        if folder and not in_store_folder(folder) and shutil.which("pwsh", path=folder)
    ]
    if not ordinary:
        pytest.skip("no ordinary pwsh on PATH: nothing to choose between")

    found = shutil.which("pwsh")

    assert found is not None
    assert not in_store_folder(found), f"the tests would start the Store's pwsh: {found}"
    assert ordinary_pwsh_first(path) == path, "conftest.py has already made the choice"
