import base64
import binascii
import hashlib
import hmac

import bcrypt as _bcrypt

# All NEW hashes are bcrypt. Older rows can still hold a PBKDF2-SHA256 hash in passlib's format
# ("$pbkdf2-sha256$<rounds>$<salt>$<checksum>", salt and checksum in passlib's "ab64": base64
# with "." for "+" and no padding). They are checked here with the standard library and upgraded
# to bcrypt at the next sign-in (needs_rehash). passlib itself was removed on 2026-12-02 (the
# owner's decision: its 1.9.5 came from a new maintainer); tests/test_password_rehash.py checks
# hashes that passlib 1.7.4 made.
_PBKDF2_PREFIX = "$pbkdf2-sha256$"
_BCRYPT_PREFIXES = ("$2b$", "$2a$", "$2y$")


def get_password_hash(password: str) -> str:
    return _bcrypt.hashpw(password.encode(), _bcrypt.gensalt(rounds=12)).decode()


def _ab64_decode(text: str) -> bytes:
    if not text:
        raise ValueError("empty field")
    padded = text.replace(".", "+") + "=" * (-len(text) % 4)
    return base64.b64decode(padded, validate=True)


def _verify_legacy_pbkdf2(plain_password: str, hashed_password: str) -> bool:
    if not hashed_password.startswith(_PBKDF2_PREFIX):
        return False
    parts = hashed_password[len(_PBKDF2_PREFIX) :].split("$")
    if len(parts) != 3 or not parts[0].isdigit():
        return False
    rounds = int(parts[0])
    if rounds < 1:
        return False
    try:
        salt = _ab64_decode(parts[1])
        checksum = _ab64_decode(parts[2])
    except (ValueError, binascii.Error):
        return False
    if len(checksum) != 32:
        return False
    computed = hashlib.pbkdf2_hmac("sha256", plain_password.encode("utf-8"), salt, rounds, 32)
    return hmac.compare_digest(computed, checksum)


def verify_password(plain_password: str, hashed_password: str) -> bool:
    try:
        if hashed_password.startswith(_BCRYPT_PREFIXES):
            return _bcrypt.checkpw(plain_password.encode(), hashed_password.encode())
        return _verify_legacy_pbkdf2(plain_password, hashed_password)
    except Exception:
        return False


def needs_rehash(hashed_password: str) -> bool:
    """True when the stored hash should be upgraded to bcrypt at next login."""
    return not hashed_password.startswith(_BCRYPT_PREFIXES)
