"""Port 8000 when SMS Lite starts and something already holds it.

Until 2026-12-01 Lite asked whatever was there to stop, waited 8 s and started anyway. A
running SMS Lite takes 30 s to stop, so a second start failed and then took the first one
with it: starting Lite twice left none. The owner's rules since then:

- the same version of SMS Lite is running: open its page and leave it running;
- another version is running: ask it to stop and wait for it, then start;
- an SMS Lite that does not answer (hung): stop it;
- any other program: leave it running, name it, and let the user retry.

Runs before the database is chosen, so it imports no other backend module (and psutil only
when the holder of the port has to be found).
"""

from __future__ import annotations

import http.client
import json
import os
import socket
import time
import urllib.error
import urllib.request
from enum import Enum
from typing import Any, Callable

LITE_PROCESS_NAME = "SMS_Lite.exe"
# An SMS Lite that says nothing for this long counts as hung.
ANSWER_TIMEOUT_SECS = 10
# Lite exits 30 s after it is asked to (lite_simple_entrypoint, schedule-shutdown).
STOP_WAIT_SECS = 45
KILL_WAIT_SECS = 8

# Never through a proxy: the question is for this machine.
_LOCAL = urllib.request.build_opener(urllib.request.ProxyHandler({}))


class Outcome(Enum):
    START = "start"  # the port is free
    ALREADY_RUNNING = "already running"  # its page was opened
    GAVE_UP = "gave up"  # the user cancelled: another program holds the port


def port_in_use(port: int) -> bool:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as probe:
        probe.settimeout(0.5)
        return probe.connect_ex(("127.0.0.1", port)) == 0


def _answer(port: int, path: str, method: str = "GET") -> dict[str, Any] | None:
    """The JSON object the server on `port` answers with, or None."""
    request = urllib.request.Request(
        f"http://127.0.0.1:{port}{path}", data=b"" if method == "POST" else None, method=method
    )
    try:
        try:
            with _LOCAL.open(request, timeout=ANSWER_TIMEOUT_SECS) as response:
                body = response.read(65536)
        except urllib.error.HTTPError as error:
            body = error.read(65536)  # /health answers 503, with its body, when unhealthy
        data = json.loads(body)
    except (OSError, ValueError, http.client.HTTPException):
        return None
    return data if isinstance(data, dict) else None


def _is_lite(port: int) -> bool:
    """Only SMS Lite has the heartbeat; any other edition or program answers otherwise."""
    return (_answer(port, "/api/v1/lite/heartbeat") or {}).get("alive") is True


def _version_on(port: int) -> str | None:
    version = (_answer(port, "/health") or {}).get("version")
    return version if isinstance(version, str) and version != "unknown" else None


def listeners_on(port: int) -> list[Any]:
    """The other processes that listen on `port` on this machine (psutil.Process objects).

    Only a listening TCP socket holds the port. Windows lists a closed connection (TIME_WAIT)
    under PID 0, and a UDP socket can have the same number. psutil 7 named the attribute
    `net_connections` and refuses the older `connections`.
    """
    import psutil

    found = []
    for proc in psutil.process_iter(["pid", "name", "net_connections"]):
        info = getattr(proc, "info", None) or {}
        if proc.pid == os.getpid():
            continue
        for conn in info.get("net_connections") or []:
            if getattr(conn, "status", None) != psutil.CONN_LISTEN:
                continue
            if getattr(getattr(conn, "laddr", None), "port", None) == port:
                found.append(proc)
                break
    return found


def _name(proc: Any) -> str:
    return str((getattr(proc, "info", None) or {}).get("name") or "?")


def _holders(port: int, log: Callable[[str], None]) -> list[Any]:
    """listeners_on, never raising: without the list Lite can still tell the user."""
    try:
        return listeners_on(port)
    except Exception as error:  # psutil, or Windows underneath it
        log(f"Could not list the programs on port {port}: {error!r}")
        return []


def stop_hung_lite(port: int, log: Callable[[str], None]) -> list[int]:
    """Stop the SMS Lite processes that listen on `port`; returns their PIDs. Any other
    program is left alone."""
    import psutil

    stopped: list[int] = []
    for proc in _holders(port, log):
        if _name(proc).casefold() != LITE_PROCESS_NAME.casefold():
            continue
        log(f"Stopping the SMS Lite on port {port} that does not answer or did not stop (PID {proc.pid})")
        try:
            proc.kill()
        except psutil.Error as error:
            # Another account's process, or one that has just ended: try the others.
            log(f"Could not stop PID {proc.pid}: {error}")
        else:
            stopped.append(proc.pid)
    return stopped


def _wait_until_free(port: int, seconds: float) -> bool:
    deadline = time.monotonic() + seconds
    while port_in_use(port):
        if time.monotonic() >= deadline:
            return False
        time.sleep(0.5)
    return True


def port_busy_message(port: int, holders: list[Any]) -> str:
    """Shown when another program holds the port (EN + EL: no language setting this early)."""
    names = "; ".join(f"{_name(proc)}, process {proc.pid}" for proc in holders)
    greek = "; ".join(f"{_name(proc)}, διεργασία {proc.pid}" for proc in holders)
    return (
        f"SMS Lite cannot start: another program already uses port {port}"
        f"{f' ({names})' if names else ''}.\n\n"
        "Close that program, then press Retry.\n\n"
        f"Το SMS Lite δεν μπορεί να ξεκινήσει: τη θύρα {port} τη χρησιμοποιεί ήδη άλλο πρόγραμμα"
        f"{f' ({greek})' if greek else ''}.\n\n"
        "Κλείστε εκείνο το πρόγραμμα και πατήστε «Επανάληψη»."
    )


def make_way(
    port: int,
    own_version: str,
    *,
    open_page: Callable[[], None],
    ask_retry: Callable[[str], bool],
    log: Callable[[str], None],
) -> Outcome:
    """Decide what a starting SMS Lite does about `port`, and do everything but the start."""
    while port_in_use(port):
        if _is_lite(port):
            running = _version_on(port)
            if running is None or own_version in ("unknown", running):
                # A Logout may be about to end it, under the page that is opened now.
                _answer(port, "/api/v1/lite/cancel-shutdown", method="POST")
                log(f"SMS Lite {running or ''} is already running: opening its page")
                open_page()
                return Outcome.ALREADY_RUNNING
            log(f"SMS Lite {running} is running: asking it to stop, to start {own_version}")
            _answer(port, "/api/v1/lite/schedule-shutdown", method="POST")
            if _wait_until_free(port, STOP_WAIT_SECS):
                break
        if stop_hung_lite(port, log) and _wait_until_free(port, KILL_WAIT_SECS):
            break
        holders = _holders(port, log)
        if not port_in_use(port):
            break
        log(f"Port {port} is held by: {', '.join(f'{_name(p)} (PID {p.pid})' for p in holders) or 'unknown'}")
        if not ask_retry(port_busy_message(port, holders)):
            return Outcome.GAVE_UP
    return Outcome.START
