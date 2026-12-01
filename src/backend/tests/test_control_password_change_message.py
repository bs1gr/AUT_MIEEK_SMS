"""The Control API says why it refuses an administrator who has to change their password.

Found on 2026-12-01 (plan todo 88): while a password change was pending, the Control Panel showed
only "Request failed with status code 403" and the server logged a "non-loopback request without
token", although the page had sent one. Access is unchanged (nothing opens until the password is
changed); the refusal and the log now name the reason, as the rest of the API does.
"""

from __future__ import annotations

import asyncio
import logging

import pytest
from fastapi import HTTPException
from starlette.requests import Request

import backend.control_auth as control_auth
from backend.errors import ErrorCode
from backend.tests.test_password_change_enforcement import _set_flag, strict_client  # noqa: F401
from backend.tests.test_rbac_enforcement import _login, _register_user

DEPENDENCIES = (control_auth.require_control_admin, control_auth.require_signed_in_control_admin)
# The Docker edition's browser reaches the container from the bridge, not from the loopback address.
REMOTE = "172.17.0.1"


def _request(token: str | None, host: str = REMOTE) -> Request:
    headers = [(b"authorization", f"Bearer {token}".encode())] if token else []
    return Request(
        {"type": "http", "method": "GET", "path": "/control/api/x", "headers": headers, "client": (host, 50000)}
    )


@pytest.fixture()
def control(monkeypatch, strict_client):  # noqa: F811
    from backend.db import get_session as db_get_session

    session_gen = strict_client.app.dependency_overrides[db_get_session]

    class _Session:
        def __enter__(self):
            self._gen = session_gen()
            return next(self._gen)

        def __exit__(self, *exc):
            self._gen.close()

    monkeypatch.setattr(control_auth, "SessionLocal", _Session)
    monkeypatch.setenv("ENABLE_CONTROL_API", "1")
    monkeypatch.delenv("ADMIN_SHUTDOWN_TOKEN", raising=False)
    monkeypatch.delenv("ALLOW_REMOTE_SHUTDOWN", raising=False)
    return strict_client


def _token_of(client, email: str, role: str = "admin", pending: bool = True) -> str:
    _register_user(client, email, "Initial-Pass1!", role=role)
    token = _login(client, email, "Initial-Pass1!")
    _set_flag(client, email, pending)
    return token


def _refusal(dependency, request: Request) -> HTTPException:
    with pytest.raises(HTTPException) as excinfo:
        asyncio.run(dependency(request))
    return excinfo.value


@pytest.mark.parametrize("dependency", DEPENDENCIES)
def test_a_pending_password_change_is_named(control, caplog, dependency):
    token = _token_of(control, "pending@example.com")

    with caplog.at_level(logging.WARNING, logger="backend.control_auth"):
        refusal = _refusal(dependency, _request(token))

    assert refusal.status_code == 403
    assert refusal.detail["error_id"] == ErrorCode.AUTH_PASSWORD_CHANGE_REQUIRED.value
    assert "change their password" in caplog.text
    assert "without token" not in caplog.text


@pytest.mark.parametrize("dependency", DEPENDENCIES)
def test_it_is_named_when_a_shutdown_token_is_configured_too(control, monkeypatch, dependency):
    monkeypatch.setenv("ADMIN_SHUTDOWN_TOKEN", "operator-secret")
    token = _token_of(control, "pending-token@example.com")

    refusal = _refusal(dependency, _request(token))

    assert refusal.detail["error_id"] == ErrorCode.AUTH_PASSWORD_CHANGE_REQUIRED.value


@pytest.mark.parametrize("dependency", DEPENDENCIES)
def test_other_callers_learn_nothing_new(control, dependency):
    teacher = _token_of(control, "teacher@example.com", role="teacher")

    for request in (_request(None), _request("not-a-token"), _request(teacher)):
        refusal = _refusal(dependency, request)
        assert isinstance(refusal.detail, str), refusal.detail


def test_the_servers_own_computer_is_still_let_in(control):
    # Unchanged: require_control_admin trusts a request from the server's own machine.
    token = _token_of(control, "local@example.com")

    assert asyncio.run(control_auth.require_control_admin(_request(token, host="127.0.0.1"))) is None


def test_a_changed_password_opens_the_control_api(control):
    token = _token_of(control, "done@example.com", pending=False)

    for dependency in DEPENDENCIES:
        assert asyncio.run(dependency(_request(token))) is None
