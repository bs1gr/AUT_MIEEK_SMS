"""Tests for scripts/ci/repo_housekeeping.py (the Repository Housekeeping workflow).

No network: the selection rules are pure functions, the request handling runs against a
scripted transport, and the whole clean-up runs against a fake API.
"""

from __future__ import annotations

import http.client
import importlib.util
import sys
import urllib.error
from datetime import UTC, datetime, timedelta
from pathlib import Path
from types import SimpleNamespace

import pytest

SCRIPT = Path(__file__).resolve().parents[1] / "ci" / "repo_housekeeping.py"
_spec = importlib.util.spec_from_file_location("repo_housekeeping", SCRIPT)
assert _spec and _spec.loader
hk = importlib.util.module_from_spec(_spec)
sys.modules["repo_housekeeping"] = hk
_spec.loader.exec_module(hk)

NOW = datetime(2026, 11, 30, 12, 0, tzinfo=UTC)
ARGS = SimpleNamespace(
    repo="o/r",
    run_days=30,
    keep_per_workflow=2,
    artifact_days=14,
    keep_deployments=3,
    current_run_id=None,
)


def ago(days: float) -> str:
    return (NOW - timedelta(days=days)).strftime("%Y-%m-%dT%H:%M:%SZ")


def run(id_, days, wf=1, branch="main", event="push", status="completed", sha=None):
    return {
        "id": id_,
        "workflow_id": wf,
        "created_at": ago(days),
        "head_branch": branch,
        "head_sha": sha or f"sha{id_}",
        "event": event,
        "status": status,
        "name": f"wf{wf}",
    }


def select(runs, live=frozenset({1, 2}), keep=2, current=None, protected=frozenset()):
    return hk.select_runs(
        runs,
        now=NOW,
        run_days=30,
        keep_per_workflow=keep,
        live_workflow_ids=set(live),
        protected_shas=set(protected),
        current_run_id=current,
    )


# ---------------------------------------------------------------- runs


def test_old_runs_go_recent_runs_stay():
    runs = [run(1, 1), run(2, 5), run(3, 40), run(4, 60)]
    assert [r["id"] for r in select(runs)] == [4, 3]  # oldest first


def test_newest_runs_of_each_live_workflow_are_kept_whatever_their_age():
    runs = [run(1, 100, wf=1), run(2, 200, wf=1), run(3, 300, wf=1), run(4, 90, wf=2)]
    assert [r["id"] for r in select(runs)] == [3]


def test_a_workflow_that_no_longer_exists_keeps_nothing_beyond_the_age_rule():
    runs = [run(1, 100, wf=9), run(2, 10, wf=9)]
    assert [r["id"] for r in select(runs)] == [1]


def test_release_runs_unfinished_runs_and_open_pull_requests_are_never_deleted():
    runs = [run(1, 1), run(2, 2)]  # fill the keep slots
    runs += [
        run(3, 99, branch="v1.18.83"),
        run(4, 99, event="release"),
        run(5, 99, status="in_progress"),
        run(6, 99, sha="open-pr-head"),
        run(7, 99, branch="v1.18.83-wip"),  # not a release tag
    ]
    assert [r["id"] for r in select(runs, protected={"open-pr-head"})] == [7]


def test_the_current_run_is_never_deleted():
    runs = [run(1, 1), run(2, 2), run(3, 50)]
    assert select(runs, current=3) == []


# ---------------------------------------------------------------- artifacts, deployments, caches


def test_artifacts_older_than_the_limit_except_expired_and_release_ones():
    arts = [
        {
            "id": 1,
            "created_at": ago(3),
            "expired": False,
            "workflow_run": {"head_branch": "main"},
        },
        {
            "id": 2,
            "created_at": ago(20),
            "expired": False,
            "workflow_run": {"head_branch": "main"},
        },
        {
            "id": 3,
            "created_at": ago(30),
            "expired": True,
            "workflow_run": {"head_branch": "main"},
        },
        {
            "id": 4,
            "created_at": ago(30),
            "expired": False,
            "workflow_run": {"head_branch": "v1.18.80"},
        },
        {"id": 5, "created_at": ago(25), "expired": False, "workflow_run": None},
    ]
    chosen = hk.select_artifacts(arts, now=NOW, artifact_days=14)
    assert [a["id"] for a in chosen] == [5, 2]


def test_deployments_keep_the_newest_of_every_environment():
    deps = [
        {"id": i, "environment": "staging", "created_at": ago(i)} for i in range(1, 6)
    ]
    deps += [{"id": 10, "environment": "production", "created_at": ago(50)}]
    chosen = hk.select_deployments(deps, keep=3)
    assert [d["id"] for d in chosen] == [5, 4]


@pytest.mark.parametrize(
    ("ref", "number"),
    [("refs/pull/512/merge", 512), ("refs/heads/main", None), ("", None)],
)
def test_pr_number_of_cache(ref, number):
    assert hk.pr_number_of_cache({"ref": ref}) == number


def test_next_link():
    header = '<https://api.github.com/x?page=2>; rel="next", <https://api.github.com/x?page=9>; rel="last"'
    assert hk.next_link(header) == "https://api.github.com/x?page=2"
    assert hk.next_link('<https://api.github.com/x?page=1>; rel="prev"') is None


# ---------------------------------------------------------------- requests: pacing, limits


class ScriptedApi(hk.Api):
    """hk.Api with the network replaced by a list of answers: (status, body, headers), or
    an exception that the network would raise."""

    def __init__(self, answers):
        self.slept: list[float] = []
        super().__init__(repo="o/r", token="t", sleep=self.slept.append)
        self.answers = list(answers)
        self.sent: list[tuple[str, str]] = []

    def _send(self, method, url, data):
        self.sent.append((method, url))
        answer = self.answers.pop(0)
        if isinstance(answer, BaseException):
            raise answer
        return answer


def test_deleting_requests_are_paced_and_reading_ones_are_not():
    api = ScriptedApi([(200, b"{}", {}), (204, b"", {})])
    api.request("GET", "/x")
    assert api.slept == []
    api.request("DELETE", "/x")
    assert api.slept == [hk.DELETE_PAUSE_SECONDS]


def test_secondary_rate_limit_waits_and_retries():
    api = ScriptedApi([(429, b"", {"retry-after": "7"}), (204, b"", {})])
    status, _, _ = api.request("DELETE", "/x")
    assert status == 204
    assert api.slept == [hk.DELETE_PAUSE_SECONDS, 7.0, hk.DELETE_PAUSE_SECONDS]


def test_secondary_rate_limit_without_retry_after_waits_a_minute():
    body = b'{"message": "You have exceeded a secondary rate limit."}'
    api = ScriptedApi([(403, body, {}), (204, b"", {})])
    assert api.request("GET", "/x")[0] == 204
    assert api.slept == [60.0]


def test_secondary_rate_limit_that_persists_stops_the_run():
    api = ScriptedApi([(429, b"", {"retry-after": "1"})] * (hk.MAX_RETRIES + 1))
    with pytest.raises(hk.Stop, match="secondary"):
        api.request("GET", "/x")


def test_a_used_up_allowance_stops_the_run():
    api = ScriptedApi([(403, b"{}", {"x-ratelimit-remaining": "0"})])
    with pytest.raises(hk.Stop, match="used up"):
        api.request("DELETE", "/x")


def test_a_low_allowance_stops_before_the_next_request():
    api = ScriptedApi(
        [(200, b"{}", {"x-ratelimit-remaining": str(hk.RATE_LIMIT_FLOOR - 1)})]
    )
    api.request("GET", "/x")
    with pytest.raises(hk.Stop, match="low"):
        api.request("GET", "/x")
    assert len(api.sent) == 1


def test_a_plain_403_is_returned_not_retried():
    api = ScriptedApi(
        [(403, b'{"message": "Resource not accessible by integration"}', {})]
    )
    assert api.request("DELETE", "/x")[0] == 403


def test_paginate_follows_links_and_fails_loudly():
    api = ScriptedApi(
        [
            (
                200,
                b'{"items": [1, 2]}',
                {"link": '<https://api.github.com/p2>; rel="next"'},
            ),
            (200, b'{"items": [3]}', {}),
        ]
    )
    assert list(api.paginate("/list", "items")) == [1, 2, 3]
    assert api.sent[0][1] == "https://api.github.com/list?per_page=100"
    api = ScriptedApi([(500, b'{"message": "boom"}', {})])
    with pytest.raises(hk.ApiError, match="HTTP 500: boom"):
        list(api.paginate("/list?a=1", "items"))
    assert api.sent[0][1].endswith("/list?a=1&per_page=100")


# ---------------------------------------------------------------- requests: no answer at all


@pytest.mark.parametrize(
    "error",
    [
        # what stopped the backlog purge on 2026-12-01 after 1,821 deletions
        http.client.RemoteDisconnected("Remote end closed connection without response"),
        ConnectionResetError(10054, "An existing connection was forcibly closed"),
        TimeoutError("The read operation timed out"),
        urllib.error.URLError(ConnectionRefusedError(10061, "refused")),
        http.client.IncompleteRead(b"partial"),
    ],
    ids=lambda e: type(e).__name__,
)
def test_a_dropped_connection_is_tried_again_after_a_pause(error):
    api = ScriptedApi([error, (204, b"", {})])
    assert api.request("DELETE", "/x")[0] == 204
    assert len(api.sent) == 2
    assert api.slept == [hk.DELETE_PAUSE_SECONDS, 10.0, hk.DELETE_PAUSE_SECONDS]


def test_a_connection_that_stays_down_ends_in_an_error_that_names_it():
    api = ScriptedApi([ConnectionResetError("reset by peer")] * (hk.MAX_RETRIES + 1))
    with pytest.raises(hk.ApiError) as raised:
        api.request("GET", "/x")
    assert str(raised.value) == (
        "GET https://api.github.com/x: no answer after 4 tries "
        "(ConnectionResetError: reset by peer)"
    )
    assert api.slept == [10.0, 30.0, 90.0]


@pytest.mark.parametrize("status", [502, 503, 504])
def test_a_gateway_error_is_tried_again_after_a_pause(status):
    api = ScriptedApi([(status, b"", {}), (200, b"{}", {})])
    assert api.request("GET", "/x")[0] == 200
    assert api.slept == [10.0]


def test_a_gateway_error_that_persists_is_answered_like_any_other_status():
    api = ScriptedApi([(503, b"", {})] * (hk.MAX_RETRIES + 1))
    assert api.request("GET", "/x")[0] == 503
    assert api.slept == [10.0, 30.0, 90.0]


# ---------------------------------------------------------------- the deletion loop


class FakeApi:
    """Answers DELETE/POST/GET by path; lists come from `lists`, keyed by path prefix."""

    def __init__(self, answers=None, rate_after=None, lists=None):
        self.answers = answers or {}
        self.lists = lists or {}
        self.calls: list[tuple[str, str]] = []
        self.rate_after = rate_after

    def request(self, method, path, body=None):
        if self.rate_after is not None and len(self.calls) >= self.rate_after:
            raise hk.Stop("API allowance low")
        self.calls.append((method, path))
        answer = self.answers.get((method, path), 204)
        if isinstance(answer, list):
            answer = answer.pop(0)
        if isinstance(answer, BaseException):
            raise answer
        if isinstance(answer, tuple):
            return answer[0], answer[1], {}
        return answer, None, {}

    def paginate(self, path, key):
        for prefix, listed in self.lists.items():
            if path.startswith(prefix):
                return iter(listed)
        raise AssertionError(f"unexpected list {path}")


def items(n):
    return [{"id": i, "created_at": ago(100 - i)} for i in range(n)]


def keeper(api, dry_run=False, max_deletes=100):
    return hk.Housekeeper(api=api, dry_run=dry_run, max_deletes=max_deletes)


def test_dry_run_deletes_nothing_but_counts():
    api = FakeApi()
    k = keeper(api, dry_run=True)
    gone = k.delete_all("runs", items(5), lambda i: f"/r/{i['id']}", str)
    assert api.calls == []
    assert gone == {0, 1, 2, 3, 4}
    assert k.tallies["runs"].candidates == 5 and k.tallies["runs"].deleted == 0


def test_budget_stops_the_run_and_reports_what_is_left():
    api = FakeApi()
    k = keeper(api, max_deletes=3)
    gone = k.delete_all("runs", items(5), lambda i: f"/r/{i['id']}", str)
    k.delete_all("artifacts", items(4), lambda i: f"/a/{i['id']}", str)
    assert gone == {0, 1, 2}
    assert (k.tallies["runs"].deleted, k.tallies["runs"].left) == (3, 2)
    assert (k.tallies["artifacts"].deleted, k.tallies["artifacts"].left) == (0, 4)
    assert "budget" in k.stopped


def test_rate_limit_stops_without_failing():
    api = FakeApi(rate_after=2)
    k = keeper(api)
    k.delete_all("runs", items(5), lambda i: f"/r/{i['id']}", str)
    assert (
        k.tallies["runs"].deleted,
        k.tallies["runs"].left,
        k.tallies["runs"].failed,
    ) == (2, 3, 0)
    assert "allowance" in k.stopped


def test_already_gone_counts_as_deleted_and_errors_count_as_failed():
    api = FakeApi({("DELETE", "/r/1"): 404, ("DELETE", "/r/2"): 500})
    k = keeper(api)
    gone = k.delete_all(
        "runs", items(3), lambda i: f"/r/{i['id']}", lambda i: f"run {i['id']}"
    )
    assert gone == {0, 1}
    assert k.tallies["runs"].failed == 1
    assert k.tallies["runs"].failures == ["run 2 -> HTTP 500"]


def test_active_deployment_is_made_inactive_then_deleted():
    api = FakeApi({("DELETE", "/d/0"): [422, 204]})
    made_inactive = []
    k = keeper(api)
    k.delete_all(
        "deployments",
        items(1),
        lambda i: f"/d/{i['id']}",
        str,
        before=made_inactive.append,
    )
    assert made_inactive == [{"id": 0, "created_at": ago(100)}]
    assert k.tallies["deployments"].deleted == 1


def test_an_error_while_deleting_counts_that_item_and_the_rest_as_left():
    api = FakeApi({("DELETE", "/r/2"): hk.ApiError("DELETE /r/2: no answer")})
    k = keeper(api)
    with pytest.raises(hk.ApiError):
        k.delete_all("runs", items(5), lambda i: f"/r/{i['id']}", str)
    t = k.tallies["runs"]
    assert (t.candidates, t.deleted, t.failed, t.left) == (5, 2, 0, 3)


# ---------------------------------------------------------------- the whole clean-up


def repo_lists():
    old, new = ago(60), ago(1)
    runs = [run(i, 1 + i / 10) for i in (1, 2)]  # the two kept per workflow
    runs += [run(3, 60), run(4, 61, sha="open-head")]
    return {
        "/repos/o/r/actions/workflows": [{"id": 1, "state": "active"}],
        "/repos/o/r/pulls?state=open": [{"head": {"sha": "open-head"}}],
        "/repos/o/r/actions/runs": runs,
        "/repos/o/r/actions/artifacts": [
            {
                "id": 30,
                "created_at": old,
                "expired": False,
                "workflow_run": {"id": 3, "head_branch": "main"},
            },
            {
                "id": 40,
                "created_at": old,
                "expired": False,
                "workflow_run": {"id": 4, "head_branch": "main"},
            },
            {
                "id": 41,
                "created_at": new,
                "expired": False,
                "workflow_run": {"id": 4, "head_branch": "main"},
            },
        ],
        "/repos/o/r/actions/caches": [
            {
                "id": 50,
                "ref": "refs/pull/7/merge",
                "created_at": old,
                "size_in_bytes": 1024**3,
            },
            {
                "id": 51,
                "ref": "refs/pull/8/merge",
                "created_at": old,
                "size_in_bytes": 0,
            },
            {"id": 52, "ref": "refs/heads/main", "created_at": old, "size_in_bytes": 0},
        ],
        "/repos/o/r/deployments": [
            {"id": 60 + i, "environment": "staging", "created_at": ago(i)}
            for i in range(5)
        ],
    }


def test_clean_deletes_by_the_rules_and_never_twice():
    api = FakeApi(
        answers={
            ("GET", "/repos/o/r/pulls/7"): (200, {"state": "closed"}),
            ("GET", "/repos/o/r/pulls/8"): (200, {"state": "open"}),
        },
        lists=repo_lists(),
    )
    k = keeper(api)
    notes: list[str] = []
    hk.clean(api, k, ARGS, NOW, notes)
    deleted = [path for method, path in api.calls if method == "DELETE"]
    assert deleted == [
        "/repos/o/r/actions/runs/3",  # run 4 belongs to an open pull request
        "/repos/o/r/actions/artifacts/40",  # 30 went with run 3; 41 is recent
        "/repos/o/r/actions/caches/50",  # pull request 7 is closed, 8 open
        "/repos/o/r/deployments/64",
        "/repos/o/r/deployments/63",
    ]
    assert notes == [
        "4 workflow runs on record when this run started",
        "3 caches (1.00 GB) when this run started",
    ]


def test_clean_in_a_dry_run_only_reads():
    api = FakeApi(
        answers={
            ("GET", "/repos/o/r/pulls/7"): (200, {"state": "closed"}),
            ("GET", "/repos/o/r/pulls/8"): (404, None),
        },
        lists=repo_lists(),
    )
    k = keeper(api, dry_run=True)
    hk.clean(api, k, ARGS, NOW, [])
    assert {method for method, _ in api.calls} == {"GET"}
    counts = {kind: t.candidates for kind, t in k.tallies.items()}
    assert counts == {
        "workflow runs": 1,
        "artifacts": 1,
        "caches of closed pull requests": 2,  # 404: the pull request is gone
        "deployments": 2,
    }


def test_report_shows_mode_counts_dates_stops_and_errors():
    k = keeper(FakeApi(), dry_run=True)
    k.delete_all("workflow runs", items(7), lambda i: "/x", str)
    k.stopped = "the budget of 500 deletions is used up"
    k.error = "ApiError: GET x answered HTTP 500: boom"
    text = hk.render_report(
        k, ARGS, ["7832 workflow runs on record when this run started"]
    )
    assert "DRY RUN: nothing was deleted" in text
    assert (
        f"| workflow runs | 7 | {ago(100)[:10]} to {ago(94)[:10]} | 0 | 0 | 0 |" in text
    )
    assert "Stopped early: the budget of 500 deletions is used up" in text
    assert (
        "**Error:** ApiError: GET x answered HTTP 500: boom. The run stopped there; "
        "the next run picks up what is left." in text
    )


class FrozenDatetime(datetime):
    @classmethod
    def now(cls, tz=None):
        return NOW


def test_run_reports_what_is_left_when_the_connection_stays_down(monkeypatch, capsys):
    """The purge of 2026-12-01: an error part-way reported "Left for the next run: 0"."""
    api = FakeApi(
        answers={
            ("DELETE", "/repos/o/r/actions/runs/3"): hk.ApiError(
                "DELETE /repos/o/r/actions/runs/3: no answer after 4 tries "
                "(RemoteDisconnected: Remote end closed connection without response)"
            )
        },
        lists=repo_lists(),
    )
    monkeypatch.setattr(hk, "Api", lambda **_: api)
    monkeypatch.setattr(hk, "datetime", FrozenDatetime)
    monkeypatch.delenv("GITHUB_STEP_SUMMARY", raising=False)  # set on a GitHub runner
    args = SimpleNamespace(
        **vars(ARGS), token="t", api_url="", dry_run=False, max_deletes=500
    )
    assert hk.run(args) == 1
    report = capsys.readouterr().out
    assert (
        f"| workflow runs | 1 | {ago(60)[:10]} to {ago(60)[:10]} | 0 | 0 | 1 |"
        in report
    )
    assert (
        "(RemoteDisconnected: Remote end closed connection without response). "
        in report
    )
    assert "The run stopped there; the next run picks up what is left." in report


def test_the_defaults_keep_runs_seven_days(monkeypatch):
    """The owner's choice on 2026-12-01: with 30 days, 4,383 runs stayed on record."""
    seen = {}

    def fake_run(args):
        seen["args"] = args
        return 0

    monkeypatch.setattr(hk, "run", fake_run)
    monkeypatch.setenv("GH_TOKEN", "t")
    assert hk.main(["--repo", "o/r"]) == 0
    args = seen["args"]
    assert args.run_days == 7
    assert (
        args.keep_per_workflow,
        args.artifact_days,
        args.keep_deployments,
        args.max_deletes,
        args.dry_run,
    ) == (10, 14, 3, 500, False)
