"""No workflow is triggered by `pull_request_target`: on a public repository GitHub refuses it.

Since 2 December 2026 GitHub blocks the `pull_request_target` event in public repositories
unless an Actions policy allows it. A workflow that asks for it does not fail in a job: the run
ends as "startup failure" with no job at all, which no required check notices. That is how
"Auto-approve Dependabot" (it approves Dependabot's minor and patch updates and lets the patch
ones merge by themselves) and "Require operator approval for operator scripts" stopped on
3 December 2026, on pull requests 540 and 541, with both files unchanged since November.

Both use `pull_request` now. For the Dependabot workflow that has a consequence, pinned below:
the workflow file is read from the pull request, so the job must not run for a bump of GitHub
Actions. It would start the new version of an action with the merge App's key in reach before
anyone has merged it.
"""

import re
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parents[3]
WORKFLOWS = REPO_ROOT / ".github" / "workflows"
DEPENDABOT_AUTO = WORKFLOWS / "dependabot-auto.yml"
OPERATOR_APPROVAL = WORKFLOWS / "operator-approval.yml"


def _without_comments(text: str) -> str:
    """The workflow's text with YAML comments removed (a `#` at the start of a line or after a blank)."""
    return "\n".join(re.sub(r"(^|\s)#.*$", "", line) for line in text.splitlines())


def _asks_for_pull_request_target(text: str) -> bool:
    return re.search(r"\bpull_request_target\b", _without_comments(text)) is not None


def _job_condition(workflow: Path, job: str) -> str:
    """The job-level `if:` of a job, on one line."""
    text = _without_comments(workflow.read_text(encoding="utf-8"))
    header = text.split(f"\n  {job}:", 1)[1].split("\n    steps:", 1)[0]
    condition = header.split("\n    if:", 1)[1]
    return " ".join(condition.replace(">-", "", 1).split())


@pytest.mark.parametrize(
    "text",
    [
        "on: pull_request_target\n",
        "on:\n  pull_request_target:\n    types: [opened]\n",
        "on: [push, pull_request_target]\n",
        "on:\n  pull_request_target: # for the labels\n",
    ],
)
def test_every_way_of_asking_for_the_event_is_seen(text):
    assert _asks_for_pull_request_target(text)


@pytest.mark.parametrize(
    "text",
    [
        "# `pull_request`, not `pull_request_target`: GitHub blocks it\non:\n  pull_request:\n",
        "on:\n  pull_request: # was pull_request_target\n    types: [opened]\n",
    ],
)
def test_a_comment_that_names_the_event_does_not_count(text):
    assert not _asks_for_pull_request_target(text)


def test_no_workflow_asks_for_pull_request_target():
    workflows = sorted([*WORKFLOWS.glob("*.yml"), *WORKFLOWS.glob("*.yaml")])
    assert workflows, "no workflow files found"

    blocked = [w.name for w in workflows if _asks_for_pull_request_target(w.read_text(encoding="utf-8"))]

    assert not blocked, (
        "GitHub blocks pull_request_target on public repositories (the run ends as 'startup failure'): "
        + ", ".join(blocked)
    )


@pytest.mark.parametrize("workflow", [DEPENDABOT_AUTO, OPERATOR_APPROVAL], ids=lambda w: w.name)
def test_the_two_workflows_that_used_it_run_on_pull_request(workflow):
    text = _without_comments(workflow.read_text(encoding="utf-8"))

    assert re.search(r"^on:\n  pull_request:\n    types: \[opened, ", text, flags=re.MULTILINE)


def test_the_dependabot_job_raises_its_read_only_token():
    text = _without_comments(DEPENDABOT_AUTO.read_text(encoding="utf-8"))
    header = text.split("\n  dependabot-auto-approve:", 1)[1].split("\n    steps:", 1)[0]

    # A run that Dependabot triggers on `pull_request` starts with a read-only token.
    assert re.search(r"\n    permissions:\n(      .+\n)*      pull-requests: write\n", header + "\n")


def test_the_dependabot_job_runs_only_for_dependabot_s_own_pull_requests():
    condition = _job_condition(DEPENDABOT_AUTO, "dependabot-auto-approve")

    assert "github.event.pull_request.user.login == 'dependabot[bot]'" in condition
    assert "github.actor == 'dependabot[bot]'" in condition
    assert "||" not in condition, "every part of the condition has to hold"


def test_the_dependabot_job_does_not_run_for_a_bump_of_github_actions():
    condition = _job_condition(DEPENDABOT_AUTO, "dependabot-auto-approve")

    assert "&& !startsWith(github.head_ref, 'dependabot/github_actions/')" in condition


def test_the_dependabot_workflow_never_fetches_the_pull_request_s_code():
    text = _without_comments(DEPENDABOT_AUTO.read_text(encoding="utf-8"))

    for fetch in ("actions/checkout", "git fetch", "git clone", "gh pr checkout", "gh pr diff"):
        assert fetch not in text, f"the job holds the merge App's key and must not fetch code: {fetch}"
