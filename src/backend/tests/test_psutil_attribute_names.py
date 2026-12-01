"""The names given to psutil are names the installed psutil knows.

psutil 6 renamed the process attribute `connections` to `net_connections`, and psutil 7 (the
version in requirements.txt) refuses the old name with "invalid attr name". Two places still
used it, and both swallowed the error:

- SMS Lite's last resort at startup, when port 8000 is held by something that does not answer
  its shutdown request: nothing was ever stopped, and Lite went on to fail on the busy port
  (it is in `lite_port.py` since December 2026).
- `GET /admin/debug-processes`: every call answered "Process diagnostics unavailable" (the
  endpoint itself was removed in November 2026; nothing called it).
"""

from __future__ import annotations

import ast
import os
import socket
import subprocess
import sys
from pathlib import Path

import psutil

from backend import lite_port

BACKEND_ROOT = Path(__file__).resolve().parents[1]


def _attribute_lists():
    """Every list of names passed to psutil.process_iter(...) or Process.as_dict(...) in the
    backend's own code, as (file:line, [names])."""
    found = []
    for folder, subfolders, files in os.walk(BACKEND_ROOT):
        subfolders[:] = [s for s in subfolders if s not in {"tests", "venv", "__pycache__"} and not s.startswith(".")]
        for name in files:
            if not name.endswith(".py"):
                continue
            path = Path(folder) / name
            tree = ast.parse(path.read_text(encoding="utf-8"))
            for node in ast.walk(tree):
                if not isinstance(node, ast.Call) or not isinstance(node.func, ast.Attribute):
                    continue
                if node.func.attr not in {"process_iter", "as_dict"}:
                    continue
                candidates = list(node.args[:1]) + [k.value for k in node.keywords if k.arg == "attrs"]
                for candidate in candidates:
                    if isinstance(candidate, (ast.List, ast.Tuple)) and all(
                        isinstance(e, ast.Constant) and isinstance(e.value, str) for e in candidate.elts
                    ):
                        found.append(
                            (
                                f"{path.relative_to(BACKEND_ROOT).as_posix()}:{node.lineno}",
                                [e.value for e in candidate.elts],
                            )
                        )
    return found


def test_every_attribute_name_given_to_psutil_exists():
    lists = _attribute_lists()
    # The call of SMS Lite's last resort must be among them, or the scan no longer finds calls.
    assert any(where.startswith("lite_port.py:") for where, _ in lists), lists

    known = set(psutil.Process().as_dict().keys())
    unknown = [f"{where}: {name}" for where, names in lists for name in names if name not in known]

    assert unknown == []


def _free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as probe:
        probe.bind(("127.0.0.1", 0))
        return probe.getsockname()[1]


def _listening(port: int) -> bool:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as probe:
        probe.settimeout(0.5)
        return probe.connect_ex(("127.0.0.1", port)) == 0


def test_lite_stops_the_process_that_holds_its_port(monkeypatch):
    """A process of this test's own listens on a free port, as a hung older instance would on
    8000. SMS Lite finds it by the port and stops it, and nothing else."""
    port = _free_port()
    holder = subprocess.Popen(
        [
            sys.executable,
            "-c",
            "import os, socket, time\n"
            "s = socket.socket()\n"
            f"s.bind(('127.0.0.1', {port}))\n"
            "s.listen()\n"
            "print(os.getpid(), flush=True)\n"
            "time.sleep(120)\n",
        ],
        stdout=subprocess.PIPE,
    )
    try:
        assert holder.stdout is not None
        # Its own PID, as it reports it: on Windows a virtual environment's python.exe is a
        # launcher, and the interpreter that holds the port is a child of the process started.
        listener_pid = int(holder.stdout.readline().strip())
        assert _listening(port)
        # Only SMS Lite is stopped: the test's process stands in for SMS_Lite.exe.
        monkeypatch.setattr(lite_port, "LITE_PROCESS_NAME", psutil.Process(listener_pid).name())

        stopped = lite_port.stop_hung_lite(port, log=lambda text: None)

        assert stopped == [listener_pid]
        holder.wait(timeout=15)
        assert not psutil.pid_exists(listener_pid)
        assert not _listening(port)
    finally:
        if holder.poll() is None:
            holder.kill()
            holder.wait(timeout=15)
        if holder.stdout is not None:
            holder.stdout.close()


def test_lite_stops_nothing_when_the_port_is_free():
    port = _free_port()

    assert lite_port.stop_hung_lite(port, log=lambda text: None) == []


def test_lite_never_stops_itself(monkeypatch):
    """The test process itself listens on the port."""
    monkeypatch.setattr(lite_port, "LITE_PROCESS_NAME", psutil.Process().name())
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as own:
        own.bind(("127.0.0.1", 0))
        own.listen()
        port = own.getsockname()[1]

        assert lite_port.listeners_on(port) == []
        assert lite_port.stop_hung_lite(port, log=lambda text: None) == []
