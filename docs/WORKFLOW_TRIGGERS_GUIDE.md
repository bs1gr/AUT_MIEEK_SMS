# GitHub Actions Workflow Triggers Guide

**Last Updated:** November 30, 2026

---

## Quick Reference

### 1. Manual Trigger (One-Click via GitHub UI)
Go to: `GitHub → Actions → Select Workflow → Run Workflow`

### 2. Command Line Trigger (CLI)
```bash
gh workflow run <workflow-name> --ref main
```

### 3. Scheduled Triggers (Automatic)
See the schedule section below.

---

## Repository Housekeeping (the one cleanup workflow)

**File:** `.github/workflows/repo-housekeeping.yml` (rules in `scripts/ci/repo_housekeeping.py`)

Since 2026-11-30 it replaces `orchestrated-maintenance.yml` (its cleanup deleted nothing: it
only ever saw the newest 20 runs), `cleanup-deployments.yml` (staging only) and `stale.yml`.
`codebase-cleanup.yml`, `docs-organization.yml` and `reset-workflows.yml` were removed with
them: they only printed reports.

### What it deletes, daily at 02:00 UTC

- Workflow runs older than 30 days (their logs and artifacts go with them). Always kept: the
  newest 10 runs of every workflow that still exists, every run of a release tag (`v1.x.x`) or
  a release event, the runs of an open pull request's head commit, and anything not finished.
- Artifacts older than 14 days (except those of release-tag runs).
- Actions caches made for pull requests that are closed.
- Deployments beyond the newest 3 of each environment.
- Stale issues and pull requests (`actions/stale`, the same settings as the old `stale.yml`).

The run's summary page has a table of what was actually deleted, what failed and what is left.
`GITHUB_TOKEN` allows 1,000 API requests an hour for the whole repository, so one run deletes
at most 500 items, about a second apart (GitHub's advice for deleting requests), and the next
run continues. A failed deletion fails the run. A request that gets no answer (a dropped
connection, a timeout) or a 502/503/504 is tried again up to three times, 10, 30 and 90 seconds
later; when GitHub stays out of reach the run stops and fails, and the table still counts what
is left. A pull request that changes the workflow, its script or the script's tests runs those
tests and a dry run against the real repository.

### Run it by hand

GitHub → Actions → "Repository Housekeeping" → Run workflow. **`dry_run` is ticked by
default**: the run only reports what it would delete. Untick it to delete.

```bash
gh workflow run repo-housekeeping.yml --ref main                     # dry run
gh workflow run repo-housekeeping.yml --ref main -f dry_run=false    # delete
```

---

## EXISTING KEY WORKFLOWS

### Main CI/CD Pipeline

**File:** `.github/workflows/ci-cd-pipeline.yml`

#### Manual Trigger
```bash
gh workflow run ci-cd-pipeline.yml --ref main
```

#### Or via UI
1. GitHub → Actions → "CI/CD Pipeline - Student Management System"
2. "Run workflow" button
3. Deploy environment: `staging` or `production` (optional)
4. Run workflow

#### What It Does
- Version validation
- Linting (backend & frontend)
- Tests (pytest, vitest)
- Security scans (CodeQL, Trivy)
- Build Docker images
- Deploy to staging/production (if configured)

---

### CodeQL Security Analysis

**File:** `.github/workflows/codeql.yml`

#### Manual Trigger
```bash
gh workflow run codeql.yml --ref main
```

#### Schedule
- Runs on pull requests automatically
- Can be manually triggered any time

---

### Trivy Vulnerability Scan

**File:** `.github/workflows/trivy-scan.yml`

#### Manual Trigger
```bash
gh workflow run trivy-scan.yml --ref main
```

#### What It Does
- Scans Docker images for vulnerabilities
- Generates SARIF reports
- Uploads to GitHub Security tab

---

### Backend & Frontend Dependency Audits

#### Backend Dependencies
```bash
gh workflow run backend-deps.yml --ref main
```

#### Frontend Dependencies
```bash
gh workflow run frontend-deps.yml --ref main
```

---

## Complete Workflow Schedule

```
┌─────────────────────────────────────────────────────────┐
│           GITHUB ACTIONS SCHEDULE REFERENCE             │
└─────────────────────────────────────────────────────────┘

TIME (UTC)    DAY           WORKFLOW
────────────────────────────────────────────────────────────
2:00 AM       Every Day     Repository Housekeeping
              (Daily)       ├─ Runs (>30 days, newest 10 per workflow kept)
                           ├─ Artifacts (>14 days)
                           ├─ Caches of closed PRs, old deployments
                           └─ Stale issues/PRs

On-Demand     Any Time      Manual Triggers Available:
                           ├─ CI/CD Pipeline
                           ├─ CodeQL Security
                           ├─ Trivy Scan
                           ├─ Dependency Audits
                           └─ All other workflows
```

---

## Monitoring Workflow Status

### Via GitHub UI
1. Go to: https://github.com/bs1gr/AUT_MIEEK_SMS/actions
2. See all workflows and their status
3. Click any workflow to see details
4. View logs, artifacts, and timing

### Via CLI
```bash
# List recent workflow runs
gh run list --repo bs1gr/AUT_MIEEK_SMS --limit 10

# View specific workflow run
gh run view <RUN_ID>

# Monitor in real-time (requires watch tool)
watch -n 5 'gh run list --repo bs1gr/AUT_MIEEK_SMS --limit 5'
```

### Via PowerShell
```powershell
# List workflows
gh workflow list

# Get recent runs
gh run list --repo bs1gr/AUT_MIEEK_SMS --limit 10

# Check specific run status
gh run view 26563059656
```

---

## View Reports & Artifacts

### Via GitHub UI
1. Go to: https://github.com/bs1gr/AUT_MIEEK_SMS/actions
2. Click on a completed workflow run
3. Scroll to "Artifacts" section
4. Download any report file

### Via CLI
```bash
# List artifacts from a run
gh run view <RUN_ID> --json artifacts

# Download artifact
gh run download <RUN_ID> -n <ARTIFACT_NAME>
```

### Reports
- Repository Housekeeping: the run's summary page (no artifact)

---

## Bulk Trigger All Workflows

### Option 1: Trigger Main Workflows (PowerShell)
```powershell
cd d:\SMS\student-management-system

# Housekeeping (dry run by default)
gh workflow run repo-housekeeping.yml --ref main

# Trigger key existing workflows
gh workflow run ci-cd-pipeline.yml --ref main
gh workflow run codeql.yml --ref main
gh workflow run trivy-scan.yml --ref main
```

### Option 2: Trigger All (Script)
```bash
#!/bin/bash
WORKFLOWS=(
  "ci-cd-pipeline.yml"
  "codeql.yml"
  "trivy-scan.yml"
  "backend-deps.yml"
  "frontend-deps.yml"
)

for workflow in "${WORKFLOWS[@]}"; do
  echo "Triggering: $workflow"
  gh workflow run "$workflow" --ref main
  sleep 2  # Brief delay between triggers
done
```

---

## Automation Settings

### Current Schedules (UTC)
All schedules use UTC time. To convert to your timezone:
- UTC-5 (EST): Subtract 5 hours
- UTC-7 (MST): Subtract 7 hours
- UTC+1 (CET): Add 1 hour
- UTC+8 (Singapore): Add 8 hours

### Modify Schedule
Edit the workflow files and update the `schedule` section:
```yaml
on:
  schedule:
    - cron: '0 2 * * *'  # Change these numbers
```

Cron format: `minute hour day-of-month month day-of-week`

Examples:
- `0 9 * * *` = 9 AM every day
- `0 3 * * 0` = 3 AM every Sunday
- `*/30 * * * *` = Every 30 minutes
- `0 0 1 * *` = Midnight on 1st of month

---

## Workflow Dependencies & Order

```
CI/CD Pipeline (Main)
├─ Version validation
├─ Linting
│  └─ Passed? → Continue
├─ Tests
│  └─ Passed? → Continue
├─ Security Scans (CodeQL, Trivy)
│  └─ Passed? → Continue
└─ Build & Deploy
   └─ Docker images
      └─ Staging/Production

Repository Housekeeping (Daily)
├─ Runs, artifacts, caches, deployments
├─ Stale issues/PRs
└─ Summary table on the run page
```

---

## Troubleshooting

### Workflow Not Running on Schedule
1. Check if workflow file is valid YAML
2. Verify cron syntax is correct
3. Ensure workflow has `on: schedule:` section
4. Wait for next scheduled time
5. Can manually trigger meanwhile

### Workflow Run Fails
1. Check logs in GitHub UI
2. See "Annotations" for issues
3. Fix underlying issue
4. Re-trigger workflow manually

### Need to Skip a Scheduled Run
Edit workflow file and comment out schedule:
```yaml
# on:
#   schedule:
#     - cron: '0 2 * * *'
```

Re-enable when ready.

---

## Best Practices

✅ **Do:**
- Review workflow logs after runs
- Monitor artifact generation
- Check reports regularly
- Keep schedules UTC-aligned
- Document any custom schedules

❌ **Don't:**
- Modify workflows without testing locally first
- Trigger all workflows simultaneously (use staggered times)
- Ignore workflow failures
- Set cron to `:00` minute mark (causes load spikes)

---

## Quick Command Reference

```bash
# List all workflows
gh workflow list

# Run a workflow
gh workflow run <workflow-file.yml> --ref main

# List recent runs
gh run list

# View run details
gh run view <RUN_ID>

# Download artifact
gh run download <RUN_ID> -n <ARTIFACT_NAME>

# Check workflow status
gh run list --workflow=<workflow-file.yml> --limit 1

# Watch runs
gh run list --watch
```

---

## Support & Debugging

**For issues with workflows:**
1. Check GitHub Actions logs
2. Review workflow file YAML syntax
3. Verify cron expression (crontab.guru)
4. Check branch name matches
5. Ensure file exists in `.github/workflows/`

**Documentation:**
- GitHub Actions Docs: https://docs.github.com/en/actions
- Cron Syntax: https://crontab.guru
- Workflow Syntax: https://docs.github.com/en/actions/using-workflows

---

**Status:** ✅ All workflows operational and triggerable
**Last Review:** 2026-11-30
