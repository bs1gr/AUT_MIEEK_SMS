"""A silent install over an existing installation upgrades without asking.

Found on 2026-12-01 (plan todo 40, its last step): the Docker test install's update from the
page, v1.18.80 to v1.18.83, stopped at "Version v1.18.80 is already installed ... press YES to
update to v1.18.83 or NO to cancel" until the owner clicked Yes. The host task starts the
installer with /VERYSILENT /SUPPRESSMSGBOXES (scripts/update-watcher.ps1), and so does SMS Lite's
Update (LITE_INSTALLER_ARGS in backend/routers/control/maintenance.py), but /SUPPRESSMSGBOXES
never silences a MsgBox of the script's own [Code]: Inno Setup suppresses only its own message
boxes and SuppressibleMsgBox. Nobody may be at the PC to answer, so the update waited.

Read from the script: an installer built from it, run silently over an installation, is what
proves it (the next update from the page).
"""

import re
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[3]
ISS = (REPO_ROOT / "infra" / "installer" / "windows" / "SMS_Installer.iss").read_text(encoding="utf-8")


def _routine(name: str) -> str:
    match = re.search(rf"^function {name}\b.*?^end;", ISS, re.M | re.S | re.I)
    assert match, f"no function {name}"
    return match.group(0)


INITIALIZE_SETUP = _routine("InitializeSetup")


def test_a_silent_run_upgrades_without_the_question():
    # The silent branch answers Yes itself, and only a run that is not silent shows the box.
    assert re.search(
        r"if\s+WizardSilent\s+then\s+begin\b.*?Choice\s*:=\s*IDYES\s*;.*?end\s+else\s+Choice\s*:=\s*MsgBox\(",
        INITIALIZE_SETUP,
        re.S | re.I,
    ), "InitializeSetup must answer the upgrade question itself when the run is silent"


def test_the_question_is_the_only_box_and_it_is_never_shown_in_a_silent_run():
    boxes = re.findall(r"\bMsgBox\(", INITIALIZE_SETUP)
    assert len(boxes) == 1  # the upgrade or same-version question
    before_box = INITIALIZE_SETUP[: INITIALIZE_SETUP.index("MsgBox(")]
    assert re.search(r"\bWizardSilent\b", before_box), "the box comes before any check of a silent run"


def test_yes_still_means_an_upgrade_in_place():
    yes_branch = re.search(r"\bIDYES:\s*begin(.*?)end;", INITIALIZE_SETUP, re.S)
    assert yes_branch
    assert re.search(r"IsUpgrade\s*:=\s*True", yes_branch.group(1))
    assert re.search(r"Result\s*:=\s*True", yes_branch.group(1))


def test_a_double_clicked_installer_still_asks():
    # Someone at the PC still sees the question and can say No.
    assert "ExistingUpgradePrompt" in INITIALIZE_SETUP
    assert "ExistingSameVersionPrompt" in INITIALIZE_SETUP
    assert re.search(r"Choice\s*:=\s*MsgBox\(Msg,\s*mbInformation,\s*MB_YESNO\)", INITIALIZE_SETUP)
    assert re.search(r"\bIDNO:\s*begin.*?Result\s*:=\s*False", INITIALIZE_SETUP, re.S)
