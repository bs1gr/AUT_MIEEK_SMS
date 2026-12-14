"""What SMS Lite does when it starts and port 8000 is taken (backend/lite_port.py).

Until 2026-12-01 a second start asked the running SMS Lite to stop, waited 8 s although a
stop takes 30 s, and failed; the running one then exited too. Starting Lite twice left none.
The owner's rules since then: the same version already running has its page opened; another
version is asked to stop and waited for; a hung SMS Lite is stopped; any other program is
left alone and named.

The running SMS Lite here is its real lifecycle (the endpoints of the entrypoint) on a real
server; the other programs are real processes.
"""

import importlib
import os
import runpy
import socket
import subprocess
import sys
import threading
import time
from contextlib import ExitStack, contextmanager
from types import SimpleNamespace

import psutil
import pytest
import uvicorn
from fastapi import FastAPI

from backend import lite_db, lite_port
from backend.lite_port import Outcome

OWN = "v9.9.9"


@pytest.fixture
def lite_module():
    saved_env = dict(os.environ)
    try:
        mod = importlib.import_module("backend.lite_simple_entrypoint")
    finally:
        os.environ.clear()
        os.environ.update(saved_env)
    mod._shutdown_after = None
    yield mod
    mod._shutdown_after = None


class Asked:
    """Records what the start asked of the user and of the desktop."""

    def __init__(self, retry=()):
        self.pages = 0
        self.messages: list[str] = []
        self._retry = list(retry)

    def open_page(self):
        self.pages += 1

    def ask_retry(self, message: str) -> bool:
        self.messages.append(message)
        answer = self._retry.pop(0) if self._retry else False
        return answer() if callable(answer) else answer


def _make_way(port: int, asked: Asked) -> Outcome:
    return lite_port.make_way(port, OWN, open_page=asked.open_page, ask_retry=asked.ask_retry, log=lambda text: None)


def _free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as probe:
        probe.bind(("127.0.0.1", 0))
        return probe.getsockname()[1]


@contextmanager
def _running_lite(lite_module, version: str | None, stops_after: float | None = None):
    """An SMS Lite of `version` on a free port (None: its /health does not answer). With
    `stops_after` it exits that many seconds after it is asked to stop."""
    app = FastAPI()
    lite_module._add_lite_lifecycle(app)
    if version is not None:
        app.add_api_route("/health", lambda: {"status": "healthy", "version": version})
    port = _free_port()
    server = uvicorn.Server(uvicorn.Config(app, host="127.0.0.1", port=port, log_level="critical"))
    thread = threading.Thread(target=server.run, daemon=True)
    thread.start()
    finished = threading.Event()

    def stop_when_asked():
        while not finished.is_set():
            if lite_module._shutdown_after is not None:
                time.sleep(stops_after)
                server.should_exit = True
                return
            time.sleep(0.1)

    if stops_after is not None:
        threading.Thread(target=stop_when_asked, daemon=True).start()
    try:
        deadline = time.time() + 20
        while not server.started and time.time() < deadline:
            time.sleep(0.05)
        assert server.started
        yield port
    finally:
        finished.set()
        server.should_exit = True
        thread.join(timeout=20)


class _PortRefused(Exception):
    """A child ended before it said it holds its port: its bind was refused."""


@contextmanager
def _child(code: str):
    """A process running `code`, which prints its PID once it holds what it binds. Yields that
    process: the interpreter's own, as on Windows a venv's python.exe is only its launcher."""
    process = subprocess.Popen([sys.executable, "-c", code], stdout=subprocess.PIPE)
    try:
        assert process.stdout is not None
        line = process.stdout.readline().strip()
        if not line:
            raise _PortRefused
        yield psutil.Process(int(line))
    finally:
        if process.poll() is None:
            try:
                for each in psutil.Process(process.pid).children(recursive=True):
                    each.kill()
            except psutil.NoSuchProcess:
                pass  # ended between the two questions
            process.kill()
        process.wait(timeout=15)
        if process.stdout is not None:
            process.stdout.close()


@contextmanager
def _holders(*codes, tries: int = 5):
    """Children that all bind the same free port; `codes` make each one's code from the port.
    Yields the port and the children. Windows can refuse a number bind(0) has just handed out
    (WinError 10013: a range it reserved meanwhile, seen 2026-12-14 minutes after Docker Desktop
    and WSL stopped): then they all move to another number."""
    for _ in range(tries):
        port = _free_port()
        with ExitStack() as started:
            try:
                children = [started.enter_context(_child(code(port))) for code in codes]
            except _PortRefused:
                continue
            yield port, children
            return
    pytest.fail(f"no port was let to the holders in {tries} tries")


def _program_code(port: int, answers: bool) -> str:
    """Another program on the port: a web server that knows nothing of SMS Lite (`answers`),
    or one that accepts connections and never says anything."""
    if answers:
        body = (
            "from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer\n"
            "class H(BaseHTTPRequestHandler):\n"
            "    def do_GET(self):\n"
            "        self.send_response(404); self.end_headers()\n"
            "    do_POST = do_GET\n"
            "    def log_message(self, *args): pass\n"
            f"s = ThreadingHTTPServer(('127.0.0.1', {port}), H)\n"
            "print(os.getpid(), flush=True)\n"
            "s.serve_forever()\n"
        )
    else:
        body = (
            "s = socket.socket()\n"
            f"s.bind(('127.0.0.1', {port}))\n"
            "s.listen()\n"
            "print(os.getpid(), flush=True)\n"
            "held = []\n"
            "while True:\n"
            "    held.append(s.accept())\n"
        )
    return "import os, socket\n" + body


@contextmanager
def _program(answers: bool):
    """Yields the port and the other program that holds it."""
    with _holders(lambda port: _program_code(port, answers)) as (port, [holder]):
        yield port, holder


def _exits(process: psutil.Process) -> bool:
    try:
        process.wait(timeout=15)
    except psutil.TimeoutExpired:
        return False
    return True


def test_a_free_port_starts_lite_without_asking_anything():
    asked = Asked()

    assert _make_way(_free_port(), asked) is Outcome.START
    assert (asked.pages, asked.messages) == (0, [])


def test_a_second_start_opens_the_running_lite_and_leaves_it_running(lite_module):
    asked = Asked()
    with _running_lite(lite_module, OWN) as port:
        assert _make_way(port, asked) is Outcome.ALREADY_RUNNING

        assert asked.pages == 1
        assert lite_module._shutdown_after is None  # never asked to stop
        assert lite_port.port_in_use(port)


def test_a_second_start_calls_off_a_logout_that_is_ending_the_running_lite(lite_module):
    """Someone logs out, closes the window and starts SMS Lite again within 30 s: without this
    it would exit under the page just opened."""
    asked = Asked()
    with _running_lite(lite_module, OWN) as port:
        lite_module._shutdown_after = time.time() + 20

        assert _make_way(port, asked) is Outcome.ALREADY_RUNNING

        assert lite_module._shutdown_after is None


def test_a_running_lite_whose_version_cannot_be_read_is_not_cut_off(lite_module):
    asked = Asked()
    with _running_lite(lite_module, None) as port:
        assert _make_way(port, asked) is Outcome.ALREADY_RUNNING

        assert asked.pages == 1
        assert lite_module._shutdown_after is None


def test_another_version_is_asked_to_stop_and_waited_for(lite_module):
    asked = Asked()
    with _running_lite(lite_module, "v1.0.0", stops_after=1.0) as port:
        assert _make_way(port, asked) is Outcome.START

        assert not lite_port.port_in_use(port)
        assert (asked.pages, asked.messages) == (0, [])


def test_the_wait_for_a_stop_is_longer_than_the_stop_takes(lite_module):
    """The 2026-12-01 fault in one line: 8 s of waiting for a stop that takes 30."""
    with _running_lite(lite_module, OWN) as port:
        answer = lite_port._answer(port, "/api/v1/lite/schedule-shutdown", method="POST")

    assert answer is not None
    assert lite_port.STOP_WAIT_SECS >= answer["scheduled_in"] + 10


def test_a_hung_sms_lite_is_stopped(monkeypatch):
    asked = Asked()
    with _program(answers=False) as (port, holder):
        # The test's process stands in for SMS_Lite.exe.
        monkeypatch.setattr(lite_port, "LITE_PROCESS_NAME", holder.name())
        monkeypatch.setattr(lite_port, "ANSWER_TIMEOUT_SECS", 1)

        assert _make_way(port, asked) is Outcome.START

        assert _exits(holder)
        assert asked.messages == []


def test_another_program_is_named_and_left_running():
    asked = Asked(retry=[False])
    with _program(answers=True) as (port, holder):
        assert _make_way(port, asked) is Outcome.GAVE_UP

        assert holder.is_running()
        assert lite_port.port_in_use(port)
        assert asked.pages == 0
        [message] = asked.messages
        assert f"{holder.name()}, process {holder.pid}" in message
        assert str(port) in message
        assert "Επανάληψη" in message  # bilingual, like Lite's other start-up messages


def test_the_user_is_still_asked_when_the_programs_cannot_be_listed(monkeypatch):
    def refuse(attrs=None):
        raise psutil.AccessDenied()

    asked = Asked(retry=[False])
    logged: list[str] = []
    with _program(answers=True) as (port, _):
        monkeypatch.setattr(psutil, "process_iter", refuse)

        outcome = lite_port.make_way(port, OWN, open_page=asked.open_page, ask_retry=asked.ask_retry, log=logged.append)

    assert outcome is Outcome.GAVE_UP
    [message] = asked.messages
    assert f"uses port {port}." in message  # no name to give
    assert any("Could not list" in line for line in logged)


def test_retry_starts_lite_once_the_other_program_has_closed():
    with _program(answers=True) as (port, holder):

        def close_it_and_retry():
            holder.kill()
            holder.wait(timeout=15)
            return True

        asked = Asked(retry=[close_it_and_retry])

        assert _make_way(port, asked) is Outcome.START
        assert len(asked.messages) == 1


def test_retry_asks_again_while_the_other_program_stays():
    asked = Asked(retry=[True, False])
    with _program(answers=True) as (port, holder):
        assert _make_way(port, asked) is Outcome.GAVE_UP

        assert len(asked.messages) == 2
        assert holder.is_running()


# --- Who holds the port --------------------------------------------------------------------
# Found with the packaged v1.18.83 code: the search took every connection with that local port
# for a holder. Windows lists a closed connection (TIME_WAIT) under PID 0, which cannot be
# stopped, and that one refusal ended it: nothing was stopped.


def _holder_code(port: int, kind: str = "SOCK_STREAM", then: str = "time.sleep(120)") -> str:
    listen = "s.listen()\n" if kind == "SOCK_STREAM" else ""
    return (
        "import os, socket, time\n"
        f"s = socket.socket(socket.AF_INET, socket.{kind})\n"
        f"s.bind(('127.0.0.1', {port}))\n"
        f"{listen}"
        "print(os.getpid(), flush=True)\n"
        f"{then}\n"
    )


def test_a_closed_connection_does_not_hide_the_program_on_the_port():
    """The listener closes a connection first, as a web server that answers an error does."""
    closes_one = "c, _ = s.accept()\nc.close()\ntime.sleep(120)"
    with _holders(lambda port: _holder_code(port, then=closes_one)) as (port, [listener]):
        with socket.create_connection(("127.0.0.1", port), timeout=5) as client:
            assert client.recv(1) == b""  # closed by the listener: its side stays in TIME_WAIT

        assert [p.pid for p in lite_port.listeners_on(port)] == [listener.pid]


def test_a_program_that_only_shares_the_port_number_does_not_hold_it():
    """A UDP socket with the same number does not hold the TCP port Lite needs."""
    with _holders(lambda port: _holder_code(port, kind="SOCK_DGRAM"), _holder_code) as (port, [_, listener]):
        assert [p.pid for p in lite_port.listeners_on(port)] == [listener.pid]


def test_the_holders_move_to_another_port_when_windows_refuses_one(monkeypatch):
    """Found by RELEASE_READY on 2026-12-14: one holder's bind was refused, the test died on
    its missing PID and then again in its clean-up. A port this process holds stands in for
    the refused one: the UDP holder gets it, the TCP one is refused."""
    with socket.socket() as taken:
        taken.bind(("127.0.0.1", 0))
        taken.listen()
        refused = taken.getsockname()[1]
        offered = [refused, _free_port()]
        monkeypatch.setattr(sys.modules[__name__], "_free_port", lambda: offered.pop(0))

        with _holders(lambda port: _holder_code(port, kind="SOCK_DGRAM"), _holder_code) as (port, [udp, tcp]):
            assert port != refused
            assert udp.is_running() and tcp.is_running()

    assert offered == []


class _FakeProcess:
    """What psutil.process_iter yields, for the cases only Windows produces by itself."""

    def __init__(self, pid: int, status: str, name: str = "SMS_Lite.exe", refuses: bool = False):
        connection = SimpleNamespace(laddr=SimpleNamespace(ip="127.0.0.1", port=8000), status=status)
        self.pid = pid
        self.info = {"pid": pid, "name": name, "net_connections": [connection]}
        self.refuses = refuses
        self.killed = False

    def kill(self):
        if self.refuses:
            raise psutil.AccessDenied(pid=self.pid)
        self.killed = True


def _processes(monkeypatch, *processes):
    monkeypatch.setattr(psutil, "process_iter", lambda attrs=None: iter(processes))


def test_a_time_wait_entry_under_pid_0_is_not_a_holder(monkeypatch):
    idle = _FakeProcess(0, psutil.CONN_TIME_WAIT, name="System Idle Process", refuses=True)
    server = _FakeProcess(4_000_001, psutil.CONN_LISTEN)
    _processes(monkeypatch, idle, server)

    assert lite_port.listeners_on(8000) == [server]


def test_only_sms_lite_is_stopped_and_one_refusal_does_not_save_the_others(monkeypatch):
    protected = _FakeProcess(4_000_001, psutil.CONN_LISTEN, refuses=True)
    other = _FakeProcess(4_000_002, psutil.CONN_LISTEN, name="python.exe")
    hung = _FakeProcess(4_000_003, psutil.CONN_LISTEN, name="sms_lite.EXE")  # Windows: any case
    _processes(monkeypatch, protected, other, hung)

    assert lite_port.stop_hung_lite(8000, log=lambda text: None) == [hung.pid]
    assert hung.killed
    assert not other.killed


# --- The entry point -----------------------------------------------------------------------


@pytest.mark.parametrize(("outcome", "exit_code"), [(Outcome.ALREADY_RUNNING, 0), (Outcome.GAVE_UP, 1)])
def test_a_start_with_nothing_to_start_ends_before_the_database_is_touched(monkeypatch, outcome, exit_code):
    monkeypatch.setattr(lite_port, "make_way", lambda *args, **kwargs: outcome)
    monkeypatch.setattr(lite_db, "select_database", lambda *args, **kwargs: pytest.fail("the database was chosen"))
    saved = dict(os.environ)
    try:
        sys.modules.pop("backend.lite_simple_entrypoint", None)
        with pytest.raises(SystemExit) as ended:
            runpy.run_module("backend.lite_simple_entrypoint", run_name="__main__")
    finally:
        os.environ.clear()
        os.environ.update(saved)

    assert ended.value.code == exit_code


@pytest.mark.parametrize("outcome", [Outcome.START, Outcome.ALREADY_RUNNING])
def test_main_looks_at_the_port_again_before_the_shutdown_timer_and_the_server(
    monkeypatch, tmp_path, lite_module, outcome
):
    """Two starts made together both pass the first check. The timer comes after the second
    one: it would end Lite after 90 s, under a Retry box still open."""
    from backend.scripts.admin import bootstrap
    from backend.scripts.migrate import runner

    events: list[str] = []

    class Timer:
        def __init__(self, target=None, daemon=None, name=None):
            self.name = name or getattr(target, "__name__", "?")

        def start(self):
            events.append(f"thread {self.name}")

    def make_way(*args, **kwargs):
        events.append("port")
        return outcome

    app = FastAPI()
    app.add_api_route("/control/api/status", lambda: {})
    (tmp_path / "frontend" / "dist" / "assets").mkdir(parents=True)
    monkeypatch.chdir(tmp_path)
    monkeypatch.setattr(lite_module, "__file__", str(tmp_path / "backend" / "lite_simple_entrypoint.py"))
    monkeypatch.setattr(lite_module, "make_way", make_way)
    monkeypatch.setattr(lite_module, "threading", SimpleNamespace(Thread=Timer, Lock=threading.Lock))
    monkeypatch.setattr(runner, "run_migrations", lambda **kwargs: True)
    monkeypatch.setattr(bootstrap, "ensure_default_admin_account", lambda **kwargs: None)
    monkeypatch.setattr("backend.app_factory.create_app", lambda: app)
    monkeypatch.setattr(uvicorn, "run", lambda *args, **kwargs: events.append("serve"))

    if outcome is Outcome.START:
        lite_module.main()
        assert events == ["port", "thread lite-shutdown-monitor", "thread _open_browser_async", "serve"]
    else:
        with pytest.raises(SystemExit) as ended:
            lite_module.main()
        assert ended.value.code == 0
        assert events == ["port"]
