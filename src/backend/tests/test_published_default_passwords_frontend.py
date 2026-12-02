"""The password forms know the server's list of publicly known passwords (todo 89).

`/auth/change-password` refuses every password in `security/default_passwords.py` as a new
password of one's own. The form "Change Your Password" checks the same list before sending
(`src/frontend/src/utils/passwordPolicy.ts`), so the user reads why instead of a bare 400. The
two lists have to stay equal: one more password on the server would bring the bare 400 back.
"""

from __future__ import annotations

import re
from pathlib import Path

from backend.security.default_passwords import PUBLISHED_DEFAULT_PASSWORDS

POLICY_TS = Path(__file__).resolve().parents[2] / "frontend" / "src" / "utils" / "passwordPolicy.ts"


def _frontend_list() -> set[str]:
    source = POLICY_TS.read_text(encoding="utf-8")
    match = re.search(r"PUBLISHED_DEFAULT_PASSWORDS[^=]*=\s*\[(.*?)\]", source, re.S)
    assert match, f"no PUBLISHED_DEFAULT_PASSWORDS array in {POLICY_TS}"
    return set(re.findall(r"'([^']*)'", match.group(1)))


def test_frontend_knows_every_published_password():
    assert _frontend_list() == set(PUBLISHED_DEFAULT_PASSWORDS)
