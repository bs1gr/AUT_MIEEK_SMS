#!/usr/bin/env python3
"""Repository housekeeping for GitHub Actions, run by .github/workflows/repo-housekeeping.yml.

Deletes, oldest first:
  1. workflow runs older than --run-days (their logs and artifacts go with them). Always kept:
     the newest --keep-per-workflow runs of every workflow that still exists, every run of a
     release tag (v1.x.x) or a release event, the runs of an open pull request's head commit,
     and anything not finished;
  2. artifacts older than --artifact-days (except those of release-tag runs);
  3. Actions caches made for pull requests that are closed;
  4. deployments beyond the newest --keep-deployments of each environment.

Every number in its report counts what it actually did. GitHub asks for about a second between
deleting requests, and GITHUB_TOKEN allows 1,000 requests an hour for the whole repository: the
script paces itself, backs off when GitHub says so, stops without failing when --max-deletes is
used up or the hourly allowance runs low, and says how much is left for the next run. A request
that gets no answer (a dropped connection, a timeout) or a 502/503/504 is tried again up to three
times, 10, 30 and 90 seconds later. It exits 1 when a deletion failed (other than "already
gone") or the API could not be read or reached; the report still counts what is left.

Standard library only (the workflow installs nothing). The rules are tested without the network
in scripts/tests/test_repo_housekeeping.py. It lives in scripts/ci/ and not in .github/scripts/,
which is packed into the installer and the backend Docker image.
"""

from __future__ import annotations

import argparse
import http.client
import json
import os
import re
import sys
import time
import traceback
import urllib.error
import urllib.request
from collections import defaultdict
from collections.abc import Callable, Iterable, Iterator
from dataclasses import dataclass, field
from datetime import UTC, datetime, timedelta
from typing import Any

RELEASE_TAG = re.compile(r"^v1\.\d+\.\d+$")
PR_CACHE_REF = re.compile(r"^refs/pull/(\d+)/")
RATE_LIMIT_FLOOR = 50  # requests kept back from the hourly allowance
DELETE_PAUSE_SECONDS = 1.0  # GitHub: about one second between mutating requests
MAX_RETRIES = 3  # new tries after a secondary rate limit, no answer, or a 502/503/504
# The first wait after no answer or a 502/503/504; three times as long each time after that.
RETRY_PAUSE_SECONDS = 10.0
GATEWAY_ERRORS = frozenset({502, 503, 504})  # GitHub briefly overloaded or unavailable
# No answer at all: a dropped or reset connection, a timeout, a broken response.
NETWORK_ERRORS = (OSError, http.client.HTTPException)


def parse_time(value: str) -> datetime:
    return datetime.fromisoformat(value)


def is_release_branch(branch: str | None) -> bool:
    return branch is not None and RELEASE_TAG.match(branch) is not None


# --------------------------------------------------------------------------------------
# Selection rules (pure; tested)
# --------------------------------------------------------------------------------------


def select_runs(
    runs: Iterable[dict[str, Any]],
    *,
    now: datetime,
    run_days: int,
    keep_per_workflow: int,
    live_workflow_ids: set[int],
    protected_shas: set[str] | frozenset[str] = frozenset(),
    current_run_id: int | None = None,
) -> list[dict[str, Any]]:
    """Runs to delete, oldest first."""
    cutoff = now - timedelta(days=run_days)
    newest_first = sorted(runs, key=lambda r: r["created_at"], reverse=True)
    seen: dict[int, int] = defaultdict(int)
    chosen = []
    for run in newest_first:
        wf = run["workflow_id"]
        seen[wf] += 1
        if wf in live_workflow_ids and seen[wf] <= keep_per_workflow:
            continue
        if run["id"] == current_run_id or run.get("status") != "completed":
            continue
        if run.get("event") == "release" or is_release_branch(run.get("head_branch")):
            continue
        if run.get("head_sha") in protected_shas:
            continue
        if parse_time(run["created_at"]) >= cutoff:
            continue
        chosen.append(run)
    chosen.reverse()
    return chosen


def select_artifacts(
    artifacts: Iterable[dict[str, Any]], *, now: datetime, artifact_days: int
) -> list[dict[str, Any]]:
    """Artifacts to delete, oldest first."""
    cutoff = now - timedelta(days=artifact_days)
    chosen = [
        a
        for a in artifacts
        if not a.get("expired")
        and parse_time(a["created_at"]) < cutoff
        and not is_release_branch((a.get("workflow_run") or {}).get("head_branch"))
    ]
    return sorted(chosen, key=lambda a: a["created_at"])


def pr_number_of_cache(cache: dict[str, Any]) -> int | None:
    match = PR_CACHE_REF.match(cache.get("ref") or "")
    return int(match.group(1)) if match else None


def select_deployments(
    deployments: Iterable[dict[str, Any]], *, keep: int
) -> list[dict[str, Any]]:
    """Deployments beyond the newest `keep` of each environment, oldest first."""
    by_env: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for d in deployments:
        by_env[d.get("environment") or ""].append(d)
    chosen = []
    for items in by_env.values():
        items.sort(key=lambda d: d["created_at"], reverse=True)
        chosen.extend(items[keep:])
    return sorted(chosen, key=lambda d: d["created_at"])


# --------------------------------------------------------------------------------------
# GitHub API
# --------------------------------------------------------------------------------------


class Stop(Exception):
    """The deletion budget or the API allowance is used up: stop and report, do not fail."""


class ApiError(Exception):
    """A list request failed: report and fail."""


def next_link(link_header: str) -> str | None:
    for part in link_header.split(","):
        if 'rel="next"' in part:
            return part[part.index("<") + 1 : part.index(">")]
    return None


def _decode(raw: bytes) -> Any:
    try:
        return json.loads(raw) if raw else None
    except ValueError:
        return None


@dataclass
class Api:
    repo: str
    token: str
    base: str = "https://api.github.com"
    pause: float = DELETE_PAUSE_SECONDS
    sleep: Callable[[float], None] = time.sleep
    rate_remaining: int | None = None

    def _send(
        self, method: str, url: str, data: bytes | None
    ) -> tuple[int, bytes, dict[str, str]]:
        req = urllib.request.Request(url, data=data, method=method)
        req.add_header("Authorization", f"Bearer {self.token}")
        req.add_header("Accept", "application/vnd.github+json")
        req.add_header("X-GitHub-Api-Version", "2022-11-28")
        if data is not None:
            req.add_header("Content-Type", "application/json")
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                return (
                    resp.status,
                    resp.read(),
                    {k.lower(): v for k, v in resp.headers.items()},
                )
        except urllib.error.HTTPError as err:
            return (
                err.code,
                err.read(),
                {k.lower(): v for k, v in (err.headers or {}).items()},
            )

    def request(
        self, method: str, path: str, body: dict | None = None
    ) -> tuple[int, Any, dict[str, str]]:
        url = path if path.startswith("http") else f"{self.base}{path}"
        data = json.dumps(body).encode() if body is not None else None
        for attempt in range(MAX_RETRIES + 1):
            if (
                self.rate_remaining is not None
                and self.rate_remaining < RATE_LIMIT_FLOOR
            ):
                raise Stop(
                    f"API allowance low ({self.rate_remaining} requests left this hour)"
                )
            if method != "GET":
                self.sleep(self.pause)
            last_try = attempt == MAX_RETRIES
            try:
                status, raw, headers = self._send(method, url, data)
            except NETWORK_ERRORS as err:
                # A DELETE that was done before the connection dropped answers 404 next
                # time, which counts as "already gone".
                problem = f"{type(err).__name__}: {err}"
                if last_try:
                    raise ApiError(
                        f"{method} {url}: no answer after {MAX_RETRIES + 1} tries ({problem})"
                    ) from err
                self._wait_to_retry(attempt, method, url, problem)
                continue
            if "x-ratelimit-remaining" in headers:
                self.rate_remaining = int(headers["x-ratelimit-remaining"])
            payload = _decode(raw)
            if status in GATEWAY_ERRORS and not last_try:
                self._wait_to_retry(attempt, method, url, f"HTTP {status}")
                continue
            if status in (403, 429):
                if headers.get("x-ratelimit-remaining") == "0":
                    raise Stop("API allowance used up for this hour")
                message = (
                    payload.get("message", "") if isinstance(payload, dict) else ""
                )
                retry_after = headers.get("retry-after")
                if retry_after or "secondary rate limit" in message.lower():
                    if attempt == MAX_RETRIES:
                        raise Stop("GitHub's secondary rate limit")
                    self.sleep(min(float(retry_after or 60), 300))
                    continue
            return status, payload, headers
        raise AssertionError("unreachable")

    def _wait_to_retry(self, attempt: int, method: str, url: str, problem: str) -> None:
        pause = RETRY_PAUSE_SECONDS * 3**attempt
        print(
            f"{method} {url}: {problem}; trying again in {pause:g} s",
            file=sys.stderr,
            flush=True,
        )
        self.sleep(pause)

    def paginate(self, path: str, key: str | None) -> Iterator[dict[str, Any]]:
        sep = "&" if "?" in path else "?"
        url: str | None = f"{self.base}{path}{sep}per_page=100"
        while url:
            status, payload, headers = self.request("GET", url)
            if status != 200:
                message = (
                    payload.get("message") if isinstance(payload, dict) else payload
                )
                raise ApiError(f"GET {url} answered HTTP {status}: {message}")
            yield from (payload[key] if key else payload)
            url = next_link(headers.get("link", ""))


# --------------------------------------------------------------------------------------
# Deleting and reporting
# --------------------------------------------------------------------------------------


@dataclass
class Tally:
    candidates: int = 0
    deleted: int = 0
    failed: int = 0
    left: int = 0
    oldest: str = ""
    newest: str = ""
    failures: list[str] = field(default_factory=list)


@dataclass
class Housekeeper:
    api: Any  # Api, or a fake in the tests
    dry_run: bool
    max_deletes: int
    deletes_done: int = 0
    stopped: str | None = None
    error: str | None = None
    tallies: dict[str, Tally] = field(default_factory=dict)

    def delete_all(
        self, kind: str, items: list[dict[str, Any]], path_of, label_of, before=None
    ) -> set[int]:
        """Delete `items` in order; return the ids deleted (all of them in a dry run)."""
        tally = self.tallies.setdefault(kind, Tally())
        tally.candidates = len(items)
        if items:
            tally.oldest = str(items[0].get("created_at", ""))[:10]
            tally.newest = str(items[-1].get("created_at", ""))[:10]
        if self.dry_run:
            return {item["id"] for item in items}
        deleted: set[int] = set()
        for index, item in enumerate(items):
            if self.stopped or self.deletes_done >= self.max_deletes:
                self.stopped = (
                    self.stopped
                    or f"the budget of {self.max_deletes} deletions is used up"
                )
                tally.left = len(items) - index
                break
            try:
                status = self._delete(path_of(item), before, item)
            except Stop as stop:
                self.stopped = str(stop)
                tally.left = len(items) - index
                break
            except Exception:  # an error ends the run: this item and the rest are left
                tally.left = len(items) - index
                raise
            self.deletes_done += 1
            if status in (202, 204, 404):  # 404: already gone
                tally.deleted += 1
                deleted.add(item["id"])
            else:
                tally.failed += 1
                tally.failures.append(f"{label_of(item)} -> HTTP {status}")
        return deleted

    def _delete(self, path: str, before, item) -> int:
        status, _, _ = self.api.request("DELETE", path)
        if status == 422 and before is not None:  # a deployment still marked active
            before(item)
            status, _, _ = self.api.request("DELETE", path)
        return status


def clean(
    api: Api,
    keeper: Housekeeper,
    args: argparse.Namespace,
    now: datetime,
    notes: list[str],
) -> None:
    repo = f"/repos/{args.repo}"

    workflows = list(api.paginate(f"{repo}/actions/workflows", "workflows"))
    live = {w["id"] for w in workflows if w.get("state") != "deleted"}
    open_heads = {
        pr["head"]["sha"] for pr in api.paginate(f"{repo}/pulls?state=open", None)
    }
    runs = list(
        api.paginate(f"{repo}/actions/runs?exclude_pull_requests=true", "workflow_runs")
    )
    notes.append(f"{len(runs)} workflow runs on record when this run started")
    old_runs = select_runs(
        runs,
        now=now,
        run_days=args.run_days,
        keep_per_workflow=args.keep_per_workflow,
        live_workflow_ids=live,
        protected_shas=open_heads,
        current_run_id=args.current_run_id,
    )
    gone_runs = keeper.delete_all(
        "workflow runs",
        old_runs,
        lambda r: f"{repo}/actions/runs/{r['id']}",
        lambda r: f"run {r['id']} ({r.get('name')}, {r['created_at']})",
    )

    # A deleted run takes its artifacts with it: neither count nor delete those twice.
    artifacts = [
        a
        for a in api.paginate(f"{repo}/actions/artifacts", "artifacts")
        if (a.get("workflow_run") or {}).get("id") not in gone_runs
    ]
    keeper.delete_all(
        "artifacts",
        select_artifacts(artifacts, now=now, artifact_days=args.artifact_days),
        lambda a: f"{repo}/actions/artifacts/{a['id']}",
        lambda a: f"artifact {a['id']} ({a.get('name')})",
    )

    caches = list(api.paginate(f"{repo}/actions/caches", "actions_caches"))
    size = sum(c.get("size_in_bytes", 0) for c in caches)
    notes.append(
        f"{len(caches)} caches ({size / 1024**3:.2f} GB) when this run started"
    )
    pr_of_cache = {c["id"]: pr_number_of_cache(c) for c in caches}
    closed: dict[int, bool] = {}
    for number in {n for n in pr_of_cache.values() if n is not None}:
        status, pr, _ = api.request("GET", f"{repo}/pulls/{number}")
        closed[number] = status == 404 or (
            status == 200 and pr.get("state") == "closed"
        )
    stale_caches = [
        c for c in caches if (n := pr_of_cache[c["id"]]) is not None and closed[n]
    ]
    keeper.delete_all(
        "caches of closed pull requests",
        sorted(stale_caches, key=lambda c: c["created_at"]),
        lambda c: f"{repo}/actions/caches/{c['id']}",
        lambda c: f"cache {c['id']} ({c.get('ref')})",
    )

    def make_inactive(d: dict[str, Any]) -> None:
        api.request(
            "POST", f"{repo}/deployments/{d['id']}/statuses", {"state": "inactive"}
        )

    keeper.delete_all(
        "deployments",
        select_deployments(
            api.paginate(f"{repo}/deployments", None), keep=args.keep_deployments
        ),
        lambda d: f"{repo}/deployments/{d['id']}",
        lambda d: f"deployment {d['id']} ({d.get('environment')})",
        before=make_inactive,
    )


def render_report(keeper: Housekeeper, args: Any, notes: list[str]) -> str:
    mode = "DRY RUN: nothing was deleted" if keeper.dry_run else "deletions performed"
    lines = [
        f"## Repository housekeeping ({mode})",
        "",
        (
            f"Rules: runs older than {args.run_days} days (kept: the newest {args.keep_per_workflow} "
            "of each workflow, release runs, open pull requests' runs), artifacts older than "
            f"{args.artifact_days} days, caches of closed pull requests, deployments beyond the "
            f"newest {args.keep_deployments} of each environment."
        ),
        "",
        "| What | To delete | Created | Deleted | Failed | Left for the next run |",
        "|---|---:|---|---:|---:|---:|",
    ]
    for kind, t in keeper.tallies.items():
        created = f"{t.oldest} to {t.newest}" if t.candidates else "-"
        lines.append(
            f"| {kind} | {t.candidates} | {created} | {t.deleted} | {t.failed} | {t.left} |"
        )
    lines.append("")
    lines.extend(f"- {n}" for n in notes)
    if keeper.stopped:
        lines.append(f"- Stopped early: {keeper.stopped}. The next run continues.")
    if keeper.error:
        lines.append(
            f"- **Error:** {keeper.error.rstrip('.')}. The run stopped there; "
            "the next run picks up what is left."
        )
    for kind, t in keeper.tallies.items():
        lines.extend(f"- Failed ({kind}): {failure}" for failure in t.failures[:20])
    return "\n".join(lines)


def run(args: argparse.Namespace) -> int:
    api = Api(repo=args.repo, token=args.token, base=args.api_url)
    keeper = Housekeeper(api=api, dry_run=args.dry_run, max_deletes=args.max_deletes)
    notes: list[str] = []
    try:
        clean(api, keeper, args, datetime.now(UTC), notes)
    except Stop as stop:
        keeper.stopped = str(stop)
    except (
        ApiError,
        OSError,
        ValueError,
        KeyError,
        TypeError,
    ) as err:  # report what was done, then fail
        traceback.print_exc()
        keeper.error = f"{type(err).__name__}: {err}"

    report = render_report(keeper, args, notes)
    print(report)
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as fh:
            fh.write(report + "\n")
    return 1 if keeper.error or any(t.failed for t in keeper.tallies.values()) else 0


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    p.add_argument("--repo", default=os.environ.get("GITHUB_REPOSITORY"))
    p.add_argument(
        "--api-url", default=os.environ.get("GITHUB_API_URL", "https://api.github.com")
    )
    # 7 days: the owner's choice on 2026-12-01 (30 days kept 4,383 runs on record).
    p.add_argument("--run-days", type=int, default=7)
    p.add_argument("--keep-per-workflow", type=int, default=10)
    p.add_argument("--artifact-days", type=int, default=14)
    p.add_argument("--keep-deployments", type=int, default=3)
    p.add_argument("--max-deletes", type=int, default=500)
    p.add_argument(
        "--current-run-id",
        type=int,
        default=int(os.environ.get("GITHUB_RUN_ID") or 0) or None,
    )
    p.add_argument("--dry-run", action="store_true")
    args = p.parse_args(argv)
    args.token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")
    if not args.repo or not args.token:
        p.error("GITHUB_REPOSITORY (or --repo) and GH_TOKEN must be set")
    return run(args)


if __name__ == "__main__":
    sys.exit(main())
