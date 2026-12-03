"""Which ``pwsh`` the tests start.

Nineteen test files start PowerShell 7 through ``shutil.which("pwsh")``, and the scripts they
run start it again by name. On Windows the first ``pwsh`` on PATH can be the Microsoft Store
edition: an app execution alias in a ``WindowsApps`` folder. Starting that one is not an
ordinary process start, it goes through Windows' package activation.

On 2026-12-03 that activation blocked for 4 to more than 25 minutes at a time on the
development PC. The block sits inside ``CreateProcess``, where the ``timeout`` of
``subprocess.run`` does not reach, so a test batch stood still with no CPU use and no child
process, and six commit gates in a row were stopped as hung. Windows logged AppModel-Runtime
event 208 ("cannot create the process for package Microsoft.PowerShell ...
[FinishPackageActivation]") at the moment each one was stopped. The same tests passed whenever
the ``pwsh`` they found was the one installed the ordinary way (the MSI, in
``C:\\Program Files\\PowerShell\\7``): the gate started that way ran through at once.

A shell that was itself started from the Store edition has that edition's alias folder first on
PATH, whatever the PC's own PATH says, so the choice cannot be left to the PC's settings.
``conftest.py`` therefore puts the folder of an ordinary ``pwsh`` first for the test run, when
there is one and the Store's would otherwise be found.
"""

from __future__ import annotations

import os
from pathlib import Path
import shutil

STORE_FOLDER = "windowsapps"


def in_store_folder(location: str) -> bool:
    """True for a file or folder inside a ``WindowsApps`` folder (any letter case)."""
    return any(part.lower() == STORE_FOLDER for part in Path(location).parts)


def ordinary_pwsh_first(path: str) -> str:
    """Return ``path`` with the folder of an ordinary ``pwsh`` in front.

    Only when the first ``pwsh`` on ``path`` is the Store's alias and another folder on it holds
    an ordinary one. In every other case ``path`` comes back as it was: an ordinary ``pwsh``
    already found first, no ``pwsh`` at all, or the Store's as the only one.
    """
    first = shutil.which("pwsh", path=path)
    if first is None or not in_store_folder(first):
        return path
    folders = path.split(os.pathsep)
    for folder in folders:
        if not folder or in_store_folder(folder):
            continue
        if shutil.which("pwsh", path=folder):
            return os.pathsep.join([folder, *(other for other in folders if other != folder)])
    return path
