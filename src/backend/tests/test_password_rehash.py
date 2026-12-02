"""
Tests for the password hashing layer.

New hashes are bcrypt ($2b$). Legacy PBKDF2-SHA256 hashes are still verified
but are flagged for upgrade via needs_rehash().

The legacy hashes were made by passlib 1.7.4 (``passlib.hash.pbkdf2_sha256``)
on 2026-12-02, just before passlib was removed (the owner's decision): they
are the format every old row of a database holds, and they must keep
verifying without passlib.
"""

import subprocess
import sys
from pathlib import Path

import pytest

from backend.security.password_hash import (
    get_password_hash,
    needs_rehash,
    verify_password,
)

# (password, hash made by passlib 1.7.4)
PASSLIB_PBKDF2_VECTORS = [
    # passlib's defaults: 29000 rounds, 16-byte salt
    ("testpassword123", "$pbkdf2-sha256$29000$5Hyvtdb6n3OOEYIwRqg1Rg$5OrjtORMD1.cbsmpVRjFoxPu.H0SPh6zsFBG2Zl44hY"),
    ("Αβγδεζ#1 Ωμέγα", "$pbkdf2-sha256$29000$LcX4nxPiHAOAkNKas1ZKqQ$ezxdaoumEexAE64WWKq4DLO7iJRQvETCJ7ButYfN6hw"),
    # other rounds and salt sizes
    ("Initial-Pass1!", "$pbkdf2-sha256$1000$zXlPaU2pVco$M4ejQhP/OSDKIzC4MhiGtvaf3xIclM6yhjNuE8fL0a8"),
    (
        "x",
        "$pbkdf2-sha256$200000$IISQspbyXouR0vp/L.Wck7LWeo.Rcm7tfW.NcU7J.Z8$/5OtziVyAKr/Mo8mMKLBNfFYsXszNpIo2BSGZpSikIc",
    ),
    # CryptContext(schemes=["pbkdf2_sha256"]).hash(...), as the app used to make them
    ("default-ctx", "$pbkdf2-sha256$29000$ca41ZkwJwbi3FuJcKyVEyA$Xf5A9LHAs7nYOX.RMljC7ny/w96BpJBiH3GGTX32iUU"),
]

BACKEND = Path(__file__).resolve().parents[1]


def test_new_hash_is_bcrypt():
    h = get_password_hash("testpassword123")
    assert h.startswith("$2b$"), f"Expected bcrypt hash, got: {h[:20]}"


def test_bcrypt_hash_does_not_need_rehash():
    h = get_password_hash("testpassword123")
    assert needs_rehash(h) is False


@pytest.mark.parametrize(("password", "legacy"), PASSLIB_PBKDF2_VECTORS)
def test_pbkdf2_hash_needs_rehash(password, legacy):
    assert needs_rehash(legacy) is True


def test_verify_bcrypt_hash():
    password = "testpassword123"
    h = get_password_hash(password)
    assert verify_password(password, h) is True
    assert verify_password("wrongpassword", h) is False


@pytest.mark.parametrize(("password", "legacy"), PASSLIB_PBKDF2_VECTORS)
def test_verify_legacy_pbkdf2_hash(password, legacy):
    assert verify_password(password, legacy) is True
    assert verify_password(password + "x", legacy) is False
    assert verify_password(password.upper() if password != password.upper() else password.lower(), legacy) is False


@pytest.mark.parametrize(
    "broken",
    [
        "not-a-valid-hash",
        "",
        "$pbkdf2-sha256$29000$5Hyvtdb6n3OOEYIwRqg1Rg",  # no checksum
        "$pbkdf2-sha256$abc$5Hyvtdb6n3OOEYIwRqg1Rg$5OrjtORMD1.cbsmpVRjFoxPu.H0SPh6zsFBG2Zl44hY",  # rounds not a number
        "$pbkdf2-sha256$0$5Hyvtdb6n3OOEYIwRqg1Rg$5OrjtORMD1.cbsmpVRjFoxPu.H0SPh6zsFBG2Zl44hY",  # zero rounds
        "$pbkdf2-sha256$29000$5Hyv!!b6n3OOEYIwRqg1Rg$5OrjtORMD1.cbsmpVRjFoxPu.H0SPh6zsFBG2Zl44hY",  # not base64
        "$pbkdf2-sha256$29000$5Hyvtdb6n3OOEYIwRqg1Rg$5OrjtORMD1",  # checksum too short
        "$pbkdf2-sha512$25000$5Hyvtdb6n3OOEYIwRqg1Rg$5OrjtORMD1.cbsmpVRjFoxPu.H0SPh6zsFBG2Zl44hY",  # other scheme
    ],
)
def test_verify_invalid_hash_returns_false(broken):
    assert verify_password("testpassword123", broken) is False


def test_verify_does_not_need_passlib():
    """Old rows verify in an install that has no passlib (it left requirements.txt on 2026-12-02)."""
    password, legacy = PASSLIB_PBKDF2_VECTORS[0]
    # The module alone, by its path: the package's __init__ loads the app's settings.
    module_path = str(BACKEND / "security" / "password_hash.py")
    code = (
        "import sys, importlib.util; sys.modules['passlib'] = None\n"
        f"spec = importlib.util.spec_from_file_location('password_hash', {module_path!r})\n"
        "m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)\n"
        f"assert m.verify_password({password!r}, {legacy!r})\n"
        "assert m.verify_password('a', m.get_password_hash('a'))\n"
        "print('ok')\n"
    )
    result = subprocess.run(
        [sys.executable, "-I", "-c", code],
        cwd=BACKEND,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=60,
    )
    assert result.returncode == 0 and result.stdout.strip() == "ok", result.stderr[-2000:]


def test_requirements_pin_bcrypt_and_not_passlib():
    """password_hash.py imports bcrypt itself; it used to arrive only as passlib's [bcrypt] extra."""
    lines = [
        line.split("#", 1)[0].strip().lower()
        for line in (BACKEND / "requirements.txt").read_text(encoding="utf-8").splitlines()
    ]
    assert any(line.startswith("bcrypt==") for line in lines), "pin bcrypt in requirements.txt"
    assert not any(line.startswith("passlib") for line in lines), "passlib is no longer used"
