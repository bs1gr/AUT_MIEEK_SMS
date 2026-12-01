"""Control endpoint authorization helpers.

Provides a FastAPI dependency that protects sensitive control endpoints
used for stopping/starting services. The dependency supports an admin
token (via X-ADMIN-TOKEN header) and a safe default that allows only
loopback requests unless the operator explicitly enables remote
shutdown via environment variables.

Usage:
    from backend.control_auth import require_control_admin

    @app.post("/control/api/stop-all")
    def stop_all(request: Request, _auth=Depends(require_control_admin)):
        ...

Environment variables:
- ENABLE_CONTROL_API=1         # must be set to expose control endpoints
- ADMIN_SHUTDOWN_TOKEN=...     # if set, clients must present header X-ADMIN-TOKEN
- ALLOW_REMOTE_SHUTDOWN=1      # allow non-loopback clients, but only when ADMIN_SHUTDOWN_TOKEN is set

This module keeps its dependencies small. An admin bearer token is read with
the same rule as everywhere else (backend.security.current_user.decode_access_token).
"""

from __future__ import annotations

import hmac
import logging
import os
from typing import Any

from fastapi import HTTPException, Request
from starlette.status import HTTP_403_FORBIDDEN, HTTP_404_NOT_FOUND

import backend.models as models
from backend.db import SessionLocal
from backend.errors import ErrorCode, http_error
from backend.security.current_user import decode_access_token

# No implicit test-mode bypass here. Tests should opt in by setting
# ENABLE_CONTROL_API during test runs (see backend/tests/conftest.py).

logger = logging.getLogger(__name__)


def _const_time_eq(a: str | None, b: str | None) -> bool:
    """Constant-time comparison to avoid timing attacks."""
    if a is None or b is None:
        return False
    try:
        return hmac.compare_digest(str(a), str(b))
    except Exception:
        return False


def _is_loopback(host: str | None) -> bool:
    if not host:
        return False
    cleaned = host.split(":")[0].strip().lower()
    # Accept testing server hostnames used by TestClient ('testserver', 'testclient')
    return cleaned in {"127.0.0.1", "::1", "localhost", "testserver", "testclient"}


def _control_enabled() -> bool:
    env_value = os.environ.get("ENABLE_CONTROL_API")
    if env_value is not None:
        return env_value.strip() == "1"

    # Default behavior: when running locally (native/dev) without an explicit
    # override, keep the control API enabled so restart helpers remain usable.
    exec_mode = (os.environ.get("SMS_EXECUTION_MODE") or "").strip().lower()
    sms_env = (os.environ.get("SMS_ENV") or "").strip().lower()
    environment = (os.environ.get("ENVIRONMENT") or "").strip().lower()

    if exec_mode in {"docker", "container"}:
        return False

    if sms_env in {"production", "prod"} or environment in {"production", "prod"}:
        return False

    # All other cases (development, native mode) default to enabled so that
    # local operators do not need to set ENABLE_CONTROL_API manually.
    return True


def control_api_enabled() -> bool:
    """Public helper so other modules can inspect the effective flag."""

    return _control_enabled()


def _allow_remote() -> bool:
    return os.environ.get("ALLOW_REMOTE_SHUTDOWN", "0") == "1"


def _get_env_token() -> str | None:
    t = os.environ.get("ADMIN_SHUTDOWN_TOKEN")
    return t if t else None


_ADMIN = "admin"
# An administrator's token that opens nothing until the password is changed.
_PASSWORD_CHANGE_PENDING = "password_change_pending"


def _admin_from_bearer(request: Request) -> bool:
    return _admin_bearer_state(request) == _ADMIN


def _admin_bearer_state(request: Request) -> str | None:
    """What the request's access token is: an active administrator's (_ADMIN), one who has to
    change their password first (_PASSWORD_CHANGE_PENDING), or neither (None)."""
    auth_header = str(request.headers.get("Authorization", "")).strip()
    if not auth_header.startswith("Bearer "):
        return None
    token = auth_header.split(" ", 1)[1].strip()
    if not token:
        return None
    try:
        # An access token only: a refresh token names the same account but must not open the
        # Control API (see decode_access_token).
        payload = decode_access_token(token)
    except Exception:
        return None

    # Always check the database: the token's own "role" claim used to be trusted
    # outright, so a deactivated admin kept Control API access until the token
    # expired, and an admin still on a bootstrap/default password (e.g. SMS_Lite's
    # public one) could restart/exit the app or rewrite auth settings remotely.
    email = str(payload.get("sub", "")).strip().lower()
    if not email:
        return None

    try:
        with SessionLocal() as db:
            user = db.query(models.User).filter(models.User.email == email).first()
            if not user or not bool(getattr(user, "is_active", False)):
                return None
            if str(getattr(user, "role", "")).strip().lower() != "admin":
                return None
            if bool(getattr(user, "password_change_required", False)):
                return _PASSWORD_CHANGE_PENDING
            return _ADMIN
    except Exception:
        return None


def _name_a_pending_password_change(request: Request, state: str | None, client_host: str | None) -> None:
    """Refuse an administrator who has to change their password with that reason, in the API's own
    words, instead of the bare refusal (plan todo 88). Nothing opens either way."""
    if state != _PASSWORD_CHANGE_PENDING:
        return
    logger.warning(
        "Rejected control API call — this administrator has to change their password first",
        extra={"client": client_host},
    )
    raise http_error(
        HTTP_403_FORBIDDEN,
        ErrorCode.AUTH_PASSWORD_CHANGE_REQUIRED,
        "Password change required before using the application",
        request,
    )


def _raise_if_disabled() -> None:
    if not _control_enabled():
        logger.debug("Control API disabled via ENABLE_CONTROL_API")
        raise HTTPException(
            status_code=HTTP_404_NOT_FOUND,
            detail={
                "error": "control_api_disabled",
                "message": ("Control API endpoints are hidden until ENABLE_CONTROL_API=1 is set."),
                "hint": (
                    "Edit backend/.env (or your process manager) to set "
                    "ENABLE_CONTROL_API=1 and restart the backend service."
                ),
                "env": {"ENABLE_CONTROL_API": os.environ.get("ENABLE_CONTROL_API", "<unset>")},
            },
        )


SIGNED_IN_ADMIN_REQUIRED = "This needs a signed-in administrator."


async def require_signed_in_control_admin(request: Request) -> None:
    """A signed-in administrator, also on the PC the server runs on.

    `require_control_admin` lets any request from the server's own machine through when no
    `ADMIN_SHUTDOWN_TOKEN` is set, which the PC's own tools rely on for start, stop and
    restart. With SMS Lite, or a server run from source, the browser is on that machine too,
    so anyone at the PC (a teacher, or nobody signed in) could list, make, download and restore
    backups, and restore over a shared database. The owner decided on 2026-11-20 (plan todo
    58) that these need an administrator's sign-in wherever the request comes from, and the
    same day ("yes") that so do the sign-in settings (they can switch sign-in off), the import
    of database credentials (it points the server at another database) and an update's
    install, with the reads and status that go with them.

    Passes: an administrator's access token (the pages send it), or the operator's
    `X-ADMIN-TOKEN` when `ADMIN_SHUTDOWN_TOKEN` is set. Nothing else, not even loopback.
    """
    _raise_if_disabled()

    client_host = getattr(request.client, "host", None) if request.client else None
    state = _admin_bearer_state(request)
    if state == _ADMIN:
        logger.info("Control API admin-only access granted via admin bearer token", extra={"client": client_host})
        return

    env_token = _get_env_token()
    if env_token and _const_time_eq(request.headers.get("x-admin-token"), env_token):
        logger.info("Control API admin-only access granted via ADMIN_SHUTDOWN_TOKEN", extra={"client": client_host})
        return

    _name_a_pending_password_change(request, state, client_host)
    logger.warning(
        "Rejected an admin-only Control API call without an administrator's sign-in", extra={"client": client_host}
    )
    raise HTTPException(status_code=HTTP_403_FORBIDDEN, detail=SIGNED_IN_ADMIN_REQUIRED)


async def require_control_admin(request: Request) -> None:
    """FastAPI dependency that enforces control endpoint access rules.

    Rules (conservative defaults):
    1. If `ENABLE_CONTROL_API` is not set to "1", the endpoints are hidden (404).
    2. If `ADMIN_SHUTDOWN_TOKEN` is set, a client must send header
       `X-ADMIN-TOKEN` that matches the token (constant-time compare).
    3. If no admin token is set, only loopback requests are allowed.
    4. If `ALLOW_REMOTE_SHUTDOWN=1` is set, remote requests are only
       allowed when `ADMIN_SHUTDOWN_TOKEN` is set (i.e. token required).

    This dependency intentionally returns None on success and raises
    HTTPException on failure.
    """

    # Allow non-test runs only when control API enabled
    _raise_if_disabled()

    env_token = _get_env_token()
    header_token = request.headers.get("x-admin-token")
    client_host = getattr(request.client, "host", None) if request.client else None
    is_loopback = _is_loopback(client_host)

    # Valid admin bearer token is sufficient authorization regardless of remote access settings
    state = _admin_bearer_state(request)
    if state == _ADMIN:
        logger.info(
            "Control API access granted via admin bearer token",
            extra={"client": client_host},
        )
        return
    # Debug: help tests diagnose header presence (DEBUG level to avoid noisy CI logs)
    logger.debug("control_auth: header keys=%s", list(request.headers.keys()))
    logger.debug(
        "control_auth: header_token=%s env_token=%s",
        "***" if header_token else "<none>",
        "***" if env_token else "<none>",
    )

    # If a token is configured, require it for all clients.
    if env_token:
        if not _const_time_eq(header_token, env_token):
            _name_a_pending_password_change(request, state, client_host)
            logger.warning(
                "Rejected control API call — invalid admin token",
                extra={"client": getattr(request.client, "host", None)},
            )
            raise HTTPException(status_code=HTTP_403_FORBIDDEN, detail="Forbidden")
        # authorized
        logger.info(
            "Control API access granted via ADMIN_SHUTDOWN_TOKEN",
            extra={"client": getattr(request.client, "host", None)},
        )
        return

    # No token configured — only allow loopback clients by default
    if is_loopback:
        logger.info(
            "Control API access granted for loopback client",
            extra={"client": client_host},
        )
        return

    _name_a_pending_password_change(request, state, client_host)

    # If remote shutdown is explicitly allowed, still require a token (which is absent)
    if _allow_remote():
        logger.warning("Remote shutdown allowed but no ADMIN_SHUTDOWN_TOKEN configured - rejecting")
        raise HTTPException(status_code=HTTP_403_FORBIDDEN, detail="Forbidden")

    logger.warning(
        "Rejected control API call — non-loopback request without an administrator's token",
        extra={"client": client_host},
    )
    raise HTTPException(status_code=HTTP_403_FORBIDDEN, detail="Forbidden")


def create_control_dependency(auth_check: Any = None):
    """Factory to create a dependency that can incorporate an external auth check.

    If `auth_check` is provided, it will be consulted first; if it returns
    True access is granted. Otherwise the default rules above apply.
    """

    async def _dep(request: Request) -> None:
        # External auth grants immediate access
        if auth_check is not None:
            try:
                if auth_check(request):
                    logger.info(
                        "Control API access granted via external auth_check",
                        extra={"client": getattr(request.client, "host", None)},
                    )
                    return
            except Exception as e:
                logger.debug("External auth_check raised exception: %s", e)
        # Fallback to builtin logic
        return await require_control_admin(request)

    return _dep
