import atexit
import logging
import os
from pathlib import Path
import shutil
import sys
import tempfile


# ---------------------------------------------------------------------------
# Test runner guard (stability + policy enforcement)
# ---------------------------------------------------------------------------
# Direct pytest execution has been a recurrent source of VS Code crashes on
# this project. The official policy requires using RUN_TESTS_BATCH.ps1 for
# local runs. CI is allowed to invoke pytest directly. To bypass for a
# legitimate one-off, explicitly set SMS_ALLOW_DIRECT_PYTEST=1.


def _is_env_flag_set(value: str | None) -> bool:
    if value is None:
        return False
    return value.strip().lower() in {"1", "true", "yes", "on"}


def _is_test_runner_permitted() -> bool:
    # CI contexts are allowed to call pytest directly.
    if _is_env_flag_set(os.environ.get("GITHUB_ACTIONS")) or _is_env_flag_set(os.environ.get("CI")):
        return True

    # Batch runner sets this flag automatically; manual override is possible
    # with SMS_ALLOW_DIRECT_PYTEST=1 when absolutely necessary.
    if _is_env_flag_set(os.environ.get("SMS_ALLOW_DIRECT_PYTEST")):
        # Unlike the CI/batch-runner routes below, this one is a manual
        # override left in the environment can silently keep bypassing the
        # guard in every subsequent shell session with no indication it's
        # happening - print a loud, impossible-to-miss warning every time.
        print(
            "\n"
            "*** WARNING: bypassing the RUN_TESTS_BATCH.ps1 guard because "
            "SMS_ALLOW_DIRECT_PYTEST=1 is set in this environment. ***\n"
            "*** If you did not set this intentionally for a one-off run, "
            "unset it - direct pytest has crashed VS Code on this project. ***\n",
            file=sys.stderr,
        )
        return True

    # RUN_TESTS_BATCH.ps1 also sets this marker.
    if os.environ.get("SMS_TEST_RUNNER", "").strip().lower() == "batch":
        return True

    return False


if not _is_test_runner_permitted():
    raise RuntimeError(
        "Direct pytest execution is disabled for stability. "
        "Use RUN_TESTS_BATCH.ps1 (see docs/plans/UNIFIED_WORK_PLAN.md and Copilot instructions). "
        "To override intentionally, set SMS_ALLOW_DIRECT_PYTEST=1 for that invocation."
    )

# ---------------------------------------------------------------------------
# A backups folder of its own for the test run
# ---------------------------------------------------------------------------
# Without this the settings point at the installation's real folder (<project>/backups), and
# the tests that go through the backup endpoints wrote their files next to the developer's real
# backups and listed those. Set before anything of the backend is imported: three modules read
# BACKUPS_DIR once, when they are imported. Not an override a developer can undo from outside:
# a test run must never use a real backups folder.
TEST_BACKUPS_DIR = os.path.realpath(tempfile.mkdtemp(prefix="sms-test-backups-"))
os.environ["BACKUPS_DIR"] = TEST_BACKUPS_DIR
atexit.register(shutil.rmtree, TEST_BACKUPS_DIR, ignore_errors=True)

# The same for the log files (backend.logging_config.SMS_LOG_DIR): every test run used to add to
# the checkout's logs/migrations.log (900 KB in a clone), src/backend/logs/app.log (rotating, a few
# MB) and an empty src/logs/frontend-*.log per Control API start test.
TEST_LOG_DIR = os.path.realpath(tempfile.mkdtemp(prefix="sms-test-logs-"))
os.environ["SMS_LOG_DIR"] = TEST_LOG_DIR
atexit.register(shutil.rmtree, TEST_LOG_DIR, ignore_errors=True)

# ---------------------------------------------------------------------------
# An ordinary pwsh for the tests that start PowerShell
# ---------------------------------------------------------------------------
# Nineteen test files start `pwsh`, and the scripts they run start it again by name. When the
# first one on PATH is the Microsoft Store edition (an alias in a WindowsApps folder), every start
# goes through Windows' package activation, which blocked for minutes inside CreateProcess on
# 2026-12-03 and hung six commit gates (the whole account: ordinary_pwsh.py). When the PC also has
# a pwsh installed the ordinary way, its folder goes first on PATH: for this run, before the test
# files look for `pwsh`, and for everything the tests start.
from backend.tests.ordinary_pwsh import ordinary_pwsh_first

os.environ["PATH"] = ordinary_pwsh_first(os.environ.get("PATH", ""))

import pytest
from fastapi import Depends, Request
from fastapi.testclient import TestClient

# Import shared DB setup to ensure singletons across pytest and direct imports
from backend.tests.db_setup import TestingSessionLocal, engine

# Import ORM Base for schema creation
from backend.models import Base

# Load the settings now, while the tests are being collected. In a tree without backend/.env
# (a fresh clone) the settings get a generated SECRET_KEY when they are first loaded under
# pytest - but only outside a running test: with PYTEST_CURRENT_TEST set, the placeholder key
# is refused on purpose (the tests of that refusal rely on it). When no test module of a run
# imported backend.config while it was collected, the first import happened inside the
# `client` fixture and every test that uses it failed with "SECRET_KEY SECURITY ISSUE". Which
# files share a batch is alphabetical, so adding one test file could turn a whole batch red
# (batch 11 of 33, 57 errors, on 2026-11-16).
import backend.config  # noqa: F401,E402

from backend.tests.process_state import restored_process_state

# CRITICAL: Create all database tables at module load time
# This ensures tables exist before any fixtures run or tests execute
# This is necessary for session-scoped fixtures to work properly in pytest
Base.metadata.create_all(bind=engine)

# ============================================================================
# Error Response Helper Functions (v1.15.0 - API Standardization)
# ============================================================================
# These helpers support the new standardized error response format while
# maintaining backward compatibility with existing test expectations.
#
# Response format changed from: response["detail"]["message"]
# To new standardized format: response["error"]["message"]


def get_error_message(response_data: dict) -> str:
    """Extract error message from new standardized error response format.

    New v1.15.0 format:
        {"error": {"message": "..."}, "data": null, "success": false, "meta": {...}}

    Old format (legacy):
        {"detail": {"message": "..."}}
    """
    if isinstance(response_data, dict):
        # Try new format first (v1.15.0+)
        if "error" in response_data and isinstance(response_data["error"], dict):
            err = response_data["error"]
            # First check for message directly in error
            if "message" in err and err["message"]:
                return str(err["message"])

            details = err.get("details")
            if isinstance(details, dict):
                # Check for message in details (from http_error() structured payload)
                if "message" in details and details["message"]:
                    return str(details["message"])

                # Check for validation errors list
                errors = details.get("errors") if isinstance(details.get("errors"), list) else None
                if errors:
                    first = errors[0]
                    if isinstance(first, dict):
                        for key in ("msg", "message", "detail"):
                            if key in first and first[key]:
                                return str(first[key])

                # Check for context error summary
                for key in ("error_summary", "message", "detail"):
                    if key in details and details[key]:
                        return str(details[key])

                ctx = details.get("context") if isinstance(details.get("context"), dict) else None
                if ctx:
                    for key in ("error_summary", "message", "detail"):
                        if key in ctx and ctx[key]:
                            return str(ctx[key])
            elif details:
                return str(details)

        # Fall back to old format for legacy tests
        if "detail" in response_data:
            detail = response_data["detail"]
            if isinstance(detail, dict):
                return detail.get("message", str(detail))
            return str(detail)
    return ""


def get_error_code(response_data: dict) -> str:
    """Extract error code from new standardized error response format."""
    if isinstance(response_data, dict):
        # Try new format first
        if "error" in response_data and isinstance(response_data["error"], dict):
            return response_data["error"].get("code", "")
        # Fall back to old format
        if "detail" in response_data and isinstance(response_data["detail"], dict):
            return response_data["detail"].get("error_id", "")
    return ""


def get_error_detail(response_data: dict) -> dict | None:
    """Extract detailed error info from new standardized error response format."""
    if isinstance(response_data, dict):
        # Try new format first
        if "error" in response_data and isinstance(response_data["error"], dict):
            details = response_data["error"].get("details")
            if details is not None:
                return details
            # Fall back to message if details are missing
            message = response_data["error"].get("message")
            if message:
                return message
            return response_data["error"]
        # Fall back to old format
        if "detail" in response_data and isinstance(response_data["detail"], dict):
            return response_data["detail"]
    return None


# --- Security Configuration for Test Suite ---
# This object is detected by COMMIT_READY.ps1 static analysis to verify safe test config.
# Actual runtime enforcement is handled via monkeypatch in the 'client' fixture.
class MockSettings:
    AUTH_ENABLED = False


settings = MockSettings()


@pytest.fixture(scope="session", autouse=True)
def disable_startup_tasks_env():
    """Prevent FastAPI lifespan startup tasks (migrations/bootstrap) during tests."""

    original = os.environ.get("DISABLE_STARTUP_TASKS")
    os.environ["DISABLE_STARTUP_TASKS"] = "1"
    try:
        yield
    finally:
        if original is None:
            os.environ.pop("DISABLE_STARTUP_TASKS", None)
        else:
            os.environ["DISABLE_STARTUP_TASKS"] = original


@pytest.fixture(scope="session", autouse=True)
def protect_developer_env_file():
    """Tests must never modify the developer's real src/backend/.env.

    The control-panel settings endpoints write to it; an unsandboxed test once
    reset AUTH_MODE=permissive on every run, silently reopening the local dev
    server to anonymous writes. Snapshot it, restore it if anything changed it,
    and say so loudly so the offending test gets sandboxed.
    """
    env_file = Path(__file__).resolve().parents[1] / ".env"
    before = env_file.read_bytes() if env_file.exists() else None
    yield
    after = env_file.read_bytes() if env_file.exists() else None
    if after != before:
        if before is None:
            env_file.unlink(missing_ok=True)
        else:
            env_file.write_bytes(before)
        import warnings

        warnings.warn(
            f"A test modified {env_file}; it has been restored. Sandbox the test "
            "(monkeypatch the writer's path to tmp_path).",
            stacklevel=1,
        )


@pytest.fixture(scope="function", autouse=True)
def restore_process_state():
    """Nothing a test changes process-wide may reach the tests after it.

    CI runs the whole backend suite in one process. An Alembic run with an ini file calls
    logging.config.fileConfig(), which disables every existing logger, and a later test that reads
    its log output (test_performance_monitor) then fails although nothing in it is wrong.
    See tests/process_state.py for what is restored.
    """
    with restored_process_state():
        yield


@pytest.fixture(scope="function", autouse=True)
def patch_settings_for_tests(request, monkeypatch):
    """
    Fixture to patch application settings before any tests run.
    This ensures that authentication is disabled for the entire test suite,
    preventing widespread 401/403 errors in tests.
    """
    # If a test is marked with 'no_app_context', skip this fixture entirely.
    # This is crucial for tests that don't load the FastAPI app, like version checks.
    if "no_app_context" in request.keywords:
        logging.info("Skipping app context patch for test.")
        return

    settings = None
    try:
        from backend.config import settings
    except Exception:
        try:
            from backend.core.config import settings
        except Exception:
            logging.warning("Could not import 'settings' to disable auth for tests. Tests may fail.")
            return

    # Ensure Control API routes are exposed during tests (some tests expect 400/200 responses)
    os.environ["ENABLE_CONTROL_API"] = "1"

    # Helper to safely set attributes on Pydantic models or frozen objects
    def safe_patch(obj, attr, value):
        try:
            monkeypatch.setattr(obj, attr, value, raising=False)
        except Exception:
            try:
                object.__setattr__(obj, attr, value)
            except Exception as e:
                logging.warning(f"Failed to patch {attr}: {e}")

    # 1. Disable Auth for most tests (auth-specific tests can re-enable)
    safe_patch(settings, "AUTH_ENABLED", False)
    safe_patch(settings, "AUTH_MODE", "disabled")
    # Many fixtures/tests register a user via the public endpoint and log straight in.
    # Production default is "approval"; test_registration_approval.py covers it explicitly.
    safe_patch(settings, "SELF_REGISTRATION_MODE", "open")

    # 2. Ensure REFRESH_TOKEN_EXPIRE_DAYS exists
    if not hasattr(settings, "REFRESH_TOKEN_EXPIRE_DAYS"):
        safe_patch(settings, "REFRESH_TOKEN_EXPIRE_DAYS", 30)

    # 3. Disable CSRF in tests for simpler flows unless explicitly enabled by a test
    safe_patch(settings, "CSRF_ENABLED", False)

    # 4. Disable rate limiting explicitly (slowapi limiter may be imported before pytest sets env flags)
    try:
        from backend.rate_limiting import limiter

        limiter.enabled = False
    except Exception as e:
        logging.warning(f"Failed to disable rate limiter for tests: {e}")

    # 5. Reset login throttle state to avoid cross-test lockouts
    try:
        from backend.security.login_throttle import login_throttle

        login_throttle.clear()
    except Exception as e:
        logging.warning(f"Failed to reset login throttle for tests: {e}")

    logging.info("Successfully patched settings for test execution")


@pytest.fixture(scope="session", autouse=True)
def setup_db_schema():
    """Create database schema once at the start of the test session.

    For in-memory SQLite with StaticPool, we create the schema once
    and rely on transaction rollback in the db fixture for cleanup.
    """
    # Create all tables once at session start
    Base.metadata.create_all(bind=engine)
    yield
    # Drop all at session end
    Base.metadata.drop_all(bind=engine)


@pytest.fixture(scope="function", autouse=True)
def setup_db(setup_db_schema):
    """Ensure database is clean before each test.

    Since we use session-scoped schema creation and transaction rollback
    in the db fixture, we just need to clean any data that might leak
    between tests (though transaction rollback should handle this).

    Note: Depends on setup_db_schema to ensure schema is created at session start.
    """
    yield
    # Cleanup after test - truncate all tables to ensure clean state
    # This is a safety measure in case any test commits outside the transaction
    with engine.begin() as connection:
        # Be resilient to tests that monkeypatch sqlalchemy.inspect (e.g., FakeInspector
        # without get_table_names). Prefer best-effort cleanup over strict reflection.
        existing_tables: set[str] | None = None
        try:
            from sqlalchemy import inspect

            inspector = inspect(engine)
            # Some tests monkeypatch sqlalchemy.inspect with a fake that may not
            # implement get_table_names. Guard accordingly.
            get_names = getattr(inspector, "get_table_names", None)
            if callable(get_names):
                existing_tables = set(get_names())
        except Exception:
            existing_tables = None

        for table in reversed(Base.metadata.sorted_tables):
            try:
                # If we couldn't determine existing tables safely, attempt delete anyway
                # and ignore errors; otherwise only delete known-existing tables.
                if existing_tables is None or table.name in existing_tables:
                    connection.execute(table.delete())
            except Exception:
                # Ignore errors for tables that don't exist or can't be truncated
                pass


def _clear_cached_answers() -> None:
    from backend.cache import redis_cache, response_cache
    from backend.routers import routers_metrics

    redis_cache.fallback_cache.clear()
    response_cache.clear()
    with routers_metrics._METRICS_CACHE_LOCK:
        routers_metrics._METRICS_CACHE.clear()


@pytest.fixture(scope="function", autouse=True)
def reset_cached_answers():
    """No answer a cache keeps may reach another test.

    The student performance report (15 minutes, keyed by the student's id) and the admin metrics
    (30 seconds, keyed by nothing) keep their answers in the process, and every test's database
    starts its ids at 1 again. When one process runs the whole suite, as CI does, a test was
    served what another had built: on 2026-11-23 test_reports_router read the report of
    test_late_is_attended's student, and test_metrics its 4 attendance records for 45.
    """
    _clear_cached_answers()
    yield
    _clear_cached_answers()


@pytest.fixture(scope="function")
def db(setup_db):
    """
    Creates a new database session for a test.
    Rolls back the transaction after the test is complete.
    """
    connection = engine.connect()
    transaction = connection.begin()
    session = TestingSessionLocal(bind=connection)
    yield session
    # Cleanup: Close session first, then rollback transaction, then close connection
    # This order prevents SQLAlchemy warnings about transaction deassociation
    session.close()
    if transaction.is_active:
        transaction.rollback()
    connection.close()


@pytest.fixture(scope="function")
def clean_db(db):
    """Fixture for tests that need a clean database with initialized schema."""
    # Create all tables for client tests that create new app instances
    from backend.models import Base

    Base.metadata.create_all(bind=engine)
    return db


def started_installation(db) -> None:
    """Give the test database what an installation has once it has started.

    Start-up tasks are off in tests, so the role tables are empty, and an account a test puts
    straight into the database has no role row. An account may do what its rows say and
    nothing else (backend.rbac has no built-in list), so a test that acts as a teacher or an
    administrator with authentication on calls this after creating its accounts. It leaves
    the database as `ensure_defaults_startup` does at every start: the standard roles,
    permissions and grants, and for every account the row of the role its Role column names.

    It can be called again after more accounts were added.
    """
    from backend.routers.routers_rbac import _seed_defaults

    _seed_defaults(db)


class _ClientProxy:
    """Proxy wrapper to accept extra kwargs like add_auth and forward to TestClient."""

    def __init__(self, inner: TestClient):
        self._inner = inner

    @property
    def app(self):
        return self._inner.app

    @property
    def cookies(self):
        return self._inner.cookies

    def _call(self, method: str, *args, **kwargs):
        # Drop test-only kwarg to avoid TypeError. If needed, implement auto-token injection later.
        kwargs.pop("add_auth", None)
        fn = getattr(self._inner, method)
        return fn(*args, **kwargs)

    def get(self, *args, **kwargs):
        return self._call("get", *args, **kwargs)

    def post(self, *args, **kwargs):
        return self._call("post", *args, **kwargs)

    def put(self, *args, **kwargs):
        return self._call("put", *args, **kwargs)

    def delete(self, *args, **kwargs):
        return self._call("delete", *args, **kwargs)

    def patch(self, *args, **kwargs):
        return self._call("patch", *args, **kwargs)


class _SameSession:
    """Stands in for a sessionmaker: hands out the test's own session and leaves it open.

    A second session that closes would roll back the test's uncommitted rows (the test
    database is one shared connection), so the Control API's check of an administrator's token
    reads through the test's session instead.
    """

    def __init__(self, session):
        self._session = session

    def __call__(self):
        return self

    def __enter__(self):
        return self._session

    def __exit__(self, *exc):
        return False


@pytest.fixture(scope="function")
def client(db, monkeypatch):
    """
    Get a TestClient instance that uses the test database.
    Accepts add_auth kw to align with test expectations (no-op for now).
    """
    from types import SimpleNamespace

    import backend.control_auth
    from backend.config import settings as cfg
    from backend.db import get_session
    from backend.dependencies import get_db
    from backend.main import app
    from backend.security.current_user import get_current_user as real_get_current_user

    def _override_session():
        # Provide a generator to satisfy tests that call `next()` on the override
        yield db

    app.dependency_overrides[get_session] = _override_session
    app.dependency_overrides[get_db] = _override_session  # Also override get_db for routers using it
    # control_auth opens its own session to check an administrator's token. Before this it
    # looked in another database, found nobody, and the Control API passed tests only because
    # the test client counts as the server's own machine.
    monkeypatch.setattr(backend.control_auth, "SessionLocal", _SameSession(db))

    async def _override_current_user(request: Request, token: str | None = None, db=Depends(get_session)):
        from backend.errors import ErrorCode, http_error

        path = str(getattr(getattr(request, "url", None), "path", "") or "")
        auth_endpoint = "/auth/" in path

        # Try to resolve bearer token from headers when not provided directly
        if not token:
            try:
                auth_header = str(request.headers.get("Authorization", ""))
            except Exception:
                auth_header = ""
            if auth_header.startswith("Bearer "):
                token = auth_header.split(" ", 1)[1].strip()

        # If the caller supplied a token (directly or from header), always delegate to real dependency
        if token:
            return await real_get_current_user(request=request, token=token, db=db)

        auth_enabled = getattr(cfg, "AUTH_ENABLED", False)
        auth_mode = str(getattr(cfg, "AUTH_MODE", "disabled") or "disabled").lower()

        # Enforce token requirement for auth endpoints even when auth is disabled (no dummy user)
        if auth_endpoint:
            raise http_error(
                401,
                ErrorCode.UNAUTHORIZED,
                "Missing bearer token",
                request,
                headers={"WWW-Authenticate": "Bearer"},
            )

        if not auth_enabled or auth_mode == "disabled":
            return SimpleNamespace(
                id=1,
                email="admin@example.com",
                role="admin",
                is_active=True,
                full_name="Admin User",
            )

        return await real_get_current_user(request=request, token=token, db=db)

    app.dependency_overrides[real_get_current_user] = _override_current_user
    with TestClient(app) as c:
        yield _ClientProxy(c)
    app.dependency_overrides.clear()
    # Note: Do not drop tables here; session-scoped setup/teardown manages schema.


@pytest.fixture(scope="function")
def bootstrap_admin():
    """Returns bootstrap admin credentials for tests."""
    return {"email": "admin@example.com", "password": "Admin@12345678", "role": "admin"}


@pytest.fixture(scope="function")
def admin_token(client, bootstrap_admin):
    """Create admin user and return auth token."""
    # Register admin
    reg_resp = client.post(
        "/api/v1/auth/register",
        json={
            "email": bootstrap_admin["email"],
            "password": bootstrap_admin["password"],
            "full_name": "Admin User",
            "role": "admin",
        },
    )
    assert reg_resp.status_code in (200, 201), f"Admin registration failed: {reg_resp.text}"

    # Login to get token
    login_resp = client.post(
        "/api/v1/auth/login", json={"email": bootstrap_admin["email"], "password": bootstrap_admin["password"]}
    )
    assert login_resp.status_code == 200, f"Admin login failed: {login_resp.text}"
    token = login_resp.json().get("access_token")
    assert token, "No access_token in login response"
    return token


@pytest.fixture(scope="function")
def teacher_token(client):
    """Create teacher user and return auth token."""
    # Register teacher
    teacher_data = {
        "email": "teacher@example.com",
        "password": "Teacher123!",
        "full_name": "Teacher User",
        "role": "teacher",
    }

    reg_resp = client.post("/api/v1/auth/register", json=teacher_data)
    assert reg_resp.status_code in (200, 201), f"Teacher registration failed: {reg_resp.text}"

    # Login to get token
    login_resp = client.post(
        "/api/v1/auth/login", json={"email": teacher_data["email"], "password": teacher_data["password"]}
    )
    assert login_resp.status_code == 200, f"Teacher login failed: {login_resp.text}"
    token = login_resp.json().get("access_token")
    assert token, "No access_token in login response"
    return token


@pytest.fixture
def mock_db_engine(monkeypatch):
    """Mock database engine for health check tests."""
    from unittest.mock import MagicMock

    mock_engine = MagicMock()
    return mock_engine


@pytest.fixture(scope="function")
def admin_headers(admin_token: str) -> dict[str, str]:
    """Return headers with admin authentication."""
    return {"Authorization": f"Bearer {admin_token}"}


@pytest.fixture(scope="function")
def control_admin_headers(client, db) -> dict[str, str]:
    """An administrator's access token, for the Control API's backups and restore.

    `admin_token` registers through the API, and registration never grants the role admin:
    that account is a teacher. The Control API checks the role in the database, so this
    account is written there as an active administrator who needs no password change.
    """
    from backend.models import User
    from backend.routers.routers_auth import create_access_token

    email = "control-admin@example.com"
    if db.query(User).filter(User.email == email).first() is None:
        db.add(User(email=email, hashed_password="x", role="admin", is_active=True, full_name="Control Admin"))
        db.commit()
    return {"Authorization": f"Bearer {create_access_token(subject=email, role='admin')}"}


@pytest.fixture(scope="function", autouse=True)
def patch_async_export_service_db(monkeypatch):
    """Patch backend.db.SessionLocal to use test database for background tasks.

    This ensures that when background tasks import and use SessionLocal,
    they get the test database (TestingSessionLocal) instead of production.
    """
    try:
        import backend.db
        from backend.tests.db_setup import TestingSessionLocal

        # Replace the SessionLocal that will be imported by background tasks
        monkeypatch.setattr(backend.db, "SessionLocal", TestingSessionLocal)
    except Exception as e:
        # If patching fails, tests will still run but background tasks might fail
        print(f"Failed to patch SessionLocal: {e}")
        pass
