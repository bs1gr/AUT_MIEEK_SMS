# Unified Work Plan - Student Management System

**Current Version**: 1.18.91
**Last Updated**: December 30, 2026
**Status**: ✅ **v1.18.91 released 2026-12-29** (tag on `b51f7b749`, published 21:34 local, run by
the assistant; the owner: "release v1.18.91"). It carries todos 97 and 98 (under "In v1.18.91"):
the analytics PDF's categories table stays on the page (#614) and the Android app's heartbeat
follows the server address (#615). **No database change:** v1.18.85 to v1.18.91 work on the same
database. **The cloud VM and the Docker test install are on v1.18.91 since 30 December** (below;
the owner: "update the VM and the test install to v1.18.91"). **The owner's phone has the
v1.18.91 app too** (30 December: "android app updated properly, all ok"). **On `main` since,
unreleased:** dependency updates of build tools only (under "In v1.18.92").

- **How it went:** a smoke test of the code of `48835c24b` first: v1.18.90 seeds a profile of
  SMS Lite (17/17), v1.18.91 on it (15/15), every page as a teacher (14) and an administrator
  (17) in English and Greek, an encrypted backup made, listed and restored (4 students before and
  after), the update check offers no update, v1.18.90 again on it (6/6). The packaged app's PDFs
  were looked at, with 15 categories on a course without evaluation rules: two tables inside the
  margins, both with the students' names. (In a course with rules the table shows the rules'
  categories only.) The same upgrade and pages on PostgreSQL 14 from source, with no error in the
  server's log. The Android app, a debug build of the same code, on an emulator (Android 16):
  server setup, sign-in, 10 pages, the offline cache with 82 files, no error, and 13 heartbeats
  in 130 s to the server with SMS Lite still running. (The first Android run could not connect:
  the script started SMS Lite before the emulator, and Lite stopped after 90 s with no page open,
  as it should; the script now starts the emulator first.) `RELEASE_READY` passed in one run
  (19:42 to 21:15, at least 11 GB free throughout); the hand-written release body again went in
  while the installer was building. CI/CD, E2E, the Android build check and the Docker build
  check (amd64 and arm64) were green on `b51f7b749` before the tag.
- **Verified:** installer 89,131,760 B, SHA-256 `1462afb6…4c2d` = GitHub's digest, Authenticode
  Valid (AUT MIEEK, `2693C1B1…075D`, DigiCert timestamp), file version v1.18.91, not the local
  build (90,737,432 B); APK 4,702,004 B `034e9ee0…6d31` = digest, versionCode 118091, min SDK 26,
  target 37, signer `686fb6ed…d2ea` as before; the release body equals the notes file; latest.
  The APK was not installed on a phone before publishing; the owner installed it on 30 December.
- **The cloud VM, v1.18.90 → v1.18.91** (30 December, 08:39 to 08:42 UTC, from the tag): built in
  110 s, healthy after 135 s; no migration, so no pre-migration backup (the daily backup of 29
  December, 15:04 UTC, is there). Afterwards: database connected, no error in the log (the one
  warning is the standing CSRF notice), `/health` v1.18.91 from the VM and over the tailnet, the
  students API 401 without a sign-in, the keep-alive service and the off-site copy timer active.
- **The Docker test install, v1.18.90 → v1.18.91 from Control Panel → Updates** (30 December,
  11:14 to 11:16 local; the assistant started the app and the owner pressed Update): database
  backup `sms_backup_20261230_111505_02CC10BD.db`, the installer it downloaded = the published
  one, `/health` v1.18.91 and healthy on its SQLite test database, the same 1 student, 26
  courses, 2 enrolments, no grades and 1 account as before, no error in the app's log, the update
  watcher writing its heartbeat.

**Previously: v1.18.90 released 2026-12-29** (tag on `64ab56c5d`, published 02:41 local, run by
the assistant; the owner: "release the 28 December updates", then "fix the PDF faults and include
them in v1.18.90"). It carries everything that was on `main` since v1.18.89 (under "In v1.18.90"):
the dependency updates of 28 December (FastAPI 0.168.4, Starlette 1.11.2, psycopg 3.3.11,
ReportLab 5.2.0, APScheduler 3.11.4, Capacitor 9.2.1, axios 1.23.0, Vite 8.4.6 among them), the
PDF export fixes (#612) and, with nothing shipped, todo 96. **No database change:** v1.18.85 to
v1.18.90 work on the same database. **The cloud VM and the Docker test install are on v1.18.90
since 29 December** (below; the owner: "update the VM and the test install to v1.18.90").

- **How it went:** the smoke test of SMS Lite from `ecf42b0dd` passed its claims, and then the
  PDF pages were opened for the first time: faults that v1.18.89 has too. After the fixes (#612),
  the test again on the same code (`4ac2603b2`, the tree of `1548045ee`): v1.18.89 seeds a profile
  (17/17), v1.18.90 on it (15/15), every page as a teacher (14) and an administrator (17) in
  English and Greek, an encrypted backup made, listed and restored (4 students before and after),
  the update check says "no update", v1.18.89 again on it (6/6), and the packaged app's PDF pages
  looked at. The same upgrade and pages on PostgreSQL 14 from source (the two error lines in its
  log are one Windows connection reset). The Android app, a debug build of `ecf42b0dd`, on an
  emulator (Android 16): server setup, sign-in, 10 pages, the offline cache with 82 files, no
  error. `RELEASE_READY` passed in one run (23:08 to 00:34, at least 10 GB free throughout); the
  hand-written release body again went in while the installer was building. CI/CD, E2E, the
  Android build check and the Docker build check (amd64 and arm64) were green on `64ab56c5d`
  before the tag.
- **Verified:** installer 89,108,864 B, SHA-256 `81dae467…d870` = GitHub's digest, Authenticode
  Valid (AUT MIEEK, `2693C1B1…075D`, DigiCert timestamp), file version v1.18.90, not the local
  build (90,761,544 B); APK 4,701,948 B `34dca8b6…504c` = digest, versionCode 118090, min SDK 26,
  target 37, signer `686fb6ed…d2ea` as before; the release body equals the notes file; latest.
  The APK was not installed on a phone.
- **The cloud VM, v1.18.89 → v1.18.90** (29 December, 06:59 to 07:03 UTC, from the tag): built in
  177 s, healthy after 202 s; no migration, so no pre-migration backup (the daily backup of 28
  December, 15:22 UTC, is there). Afterwards: database connected, no error in the log (the one
  warning is the standing CSRF notice), `/health` v1.18.90 from the VM and over the tailnet, the
  students API 401 without a sign-in, the keep-alive service and the off-site copy timer active.
- **The Docker test install, v1.18.89 → v1.18.90 from Control Panel → Updates** (29 December,
  09:05 to 09:07 local; the assistant started the app and the owner pressed Update): database
  backup `sms_backup_20261229_090538_E8E1A001.db`, `/health` v1.18.90 and healthy on its SQLite
  test database, the same 1 student, 26 courses, 2 enrolments, no grades and 1 account as before,
  no error in the app's log, the update watcher running again. **It stays on SQLite** (the owner,
  29 December: "keep it on SQLite"); the real database is the cloud VM's.

**Previously: v1.18.89 released 2026-12-22** (tag on `542064821`, 17:33 local, run by the
assistant; the owner: "release v1.18.89"). It carries everything that was on `main` since
v1.18.88 (under "In v1.18.89"): #588 (the Android app on Capacitor 9: **Android 7, API 24 and
25, can no longer install it**; minimum API 26), #590 (the app's offline cache installs), the
dependency updates of 14, 21 and 22 December (FastAPI 0.168.3, Starlette 1.11.1, Uvicorn 0.58.0,
OpenTelemetry 1.46.2, 217 package versions in the web interface's lock file, Vite 8.4.4 among
them) and, with nothing shipped, #569, #584, #591 and #600 (tests, CI and configuration).
**No database change:** v1.18.85 to v1.18.89 work on the same database. **The cloud VM and the
Docker test install are on v1.18.89 since 28 December** (below; the owner: "update the VM and the
test install to v1.18.89").

- **How it went:** a smoke test of SMS Lite built from `66adde89c` (VERSION v1.18.89; `npm ci` in
  the main tree first, and the smoke venv brought to the new requirements): v1.18.88 seeds a
  profile (17/17), v1.18.89 on it (15/15), every page as a teacher (14) and an administrator
  (17) in English and Greek, an encrypted backup made, listed and restored (4 students before
  and after), the update check says "no update", v1.18.88 again on it (6/6). **`RELEASE_READY`'s
  first run stopped at its dependency step, before any bump:** `pip install --upgrade -r
  requirements-dev.txt` could not replace `.venv\Scripts\ruff.exe`, which the editor's `ruff
  server` holds open (the same as in November and on 14 December). Renaming the file aside
  (`ruff.exe.old-…`; Windows allows that for a running program) and installing by hand (ruff
  0.17.8, mypy 2.5.0, pypdf 7.4.2) fixed it; the second run (15:45 to 17:14) passed and went out
  as one commit, `542064821`. **The hand-written release body went in without a second gate:**
  `GENERATE_RELEASE_DOCS.ps1` keeps notes that already exist ("curated"), so the two note files
  were placed in the working tree while the installer was building, and the run's own final
  `COMMIT_READY -Quick` covered them. The editor had rewritten `student-management-system.code-workspace`
  (a Java setting) after the run began; `git update-index --assume-unchanged` kept it out of the
  release commit and was undone afterwards, the file on disk untouched. CI/CD, E2E, the Android
  build check and the Docker build check (amd64 and arm64) were green on `542064821` before the tag.
- **Verified:** installer 88,074,208 B, SHA-256 `358d9778…228c` = GitHub's digest, Authenticode
  Valid (AUT MIEEK, `2693C1B1…075D`, DigiCert timestamp), file version v1.18.89, not the local
  build (90,687,616 B); APK 4,700,216 B `84ccae3f…4837` = digest, versionCode 118089, min SDK 26,
  target 37, signer `686fb6ed…d2ea` as before; the release body equals the notes file; latest.
  The APK was not installed on a phone after publication; the Capacitor 9 build and the cache fix
  were tried on the emulator and on the owner's phone as test builds (#588, #590).
- **The cloud VM, v1.18.88 → v1.18.89** (28 December, 17:17 to 17:21 UTC, from the tag): built in
  211 s, healthy after 237 s; no migration, so no pre-migration backup (that day's daily backup
  is from 15:22 UTC). Afterwards: database healthy, no error in the log (the one warning is the
  standing CSRF notice), `/health/live` 200 over the tailnet, the students API 401 without a
  sign-in, the keep-alive service and the off-site copy timer active.
- **The Docker test install, v1.18.88 → v1.18.89 from Control Panel → Updates** (28 December,
  19:27 to 19:29 local; the assistant started Docker Desktop and the app, and the owner pressed
  Update): backup `pre_upgrade_2026-12-28_192707`, `/health` v1.18.89 and healthy on its SQLite
  test database, the same 1 student, 26 courses, 2 enrolments and 1 account as before, no error
  in the app's log, the update watcher's heartbeat still written. Docker Desktop stopped after.

**Previously: v1.18.88 released 2026-12-14** (tag on `e810cf18e`, 06:11 local, run by the
assistant; the owner: "remove exit-all, then release v1.18.88"). It carries everything that was
on `main` since v1.18.87 (under "In v1.18.88"): #559 (SMS Lite comes back by itself after its
own Update, and Setup starts it without administrator rights), #560 (the broken `exit-all`
endpoint removed), the dependency updates #556, #557, #544, #546, #555 and #558, and #541 and
#542 (tests and CI). **No database change:** v1.18.84 to v1.18.88 work on the same database.
**Releases up to v1.18.87 do not start SMS Lite again after their Update:** the notes tell the
user to start it once from the Start menu after this update. **Every install is on v1.18.88:**
the owner updated the Docker test install from its page (image built 08:13 local; `/health`
v1.18.88, image `sms-fullstack:v1.18.88`), and the cloud VM followed on the owner's word "yes,
update the cloud VM" (06:17 to 06:21 UTC: built in 192 s, healthy after 217 s, no migration,
so no pre-migration backup; the daily backup stays at about 15:30 UTC).

- **How it went:** a smoke test of SMS Lite built from `055b243a5` with the dependencies the
  release ships (`cryptography` 51.0.1; Vite 8.4.1 after an `npm ci` in the main tree, whose
  `node_modules` was still from before #555): v1.18.87 seeds a profile (17/17), v1.18.88 on it
  (15/15), every page as a teacher (14) and an administrator (17) in English and Greek, an
  encrypted backup made, downloaded and restored (8/8), v1.18.87 again on it (6/6).
  `RELEASE_READY` passed its checks twice (the first run stopped at the pre-flight on
  `test_lite_port.py`, todo 91); its `git add -A` then failed on a passing "Permission denied"
  in `.git/objects`, so only the generated notes went out (`88efbed97`). The version bump it
  had validated and the hand-written release body went to `main` as `e810cf18e`, gated in a
  clone. CI/CD, E2E and the Docker build check (amd64 and arm64, 7 min) passed on it.
- **Verified:** installer 87,751,496 B, SHA-256 `565afff3…9eb8` = GitHub's digest, Authenticode
  Valid (AUT MIEEK, `2693C1B1…075D`, DigiCert timestamp), file version v1.18.88, not the local
  build (90,365,272 B); APK 4,687,952 B `3500ca8b…2dbd` = digest, versionCode 118088, signer
  `686fb6ed…d2ea` as before; the release body equals the notes file; latest.

**Previously: v1.18.87 released 2026-12-03** (tag on `137ab5adf`, 11:40 local, run by the
assistant; the owner: "release v1.18.87"). It carries #540 only (under "In v1.18.87": the
Updates timeline on Docker leaves out SMS Lite's installer lines). **No database change:**
v1.18.84 to v1.18.87 work on the same database. **Both updates are done** (below): the cloud VM,
and the Docker test install from its page. **On `main` since, unreleased:** #541 and #542,
tests and CI only; #556 (`filelock` 4.3.3, the OpenTelemetry set moved together), the pip
updates of 9 December, #557, #544 (`cryptography` 51.0.1) and #546, and the frontend's npm
group #555 (74 updates, `vite` 8.4.1 and `axios` 1.22.0 among them), #558 (the unused
`orjson` pin removed), #559 (SMS Lite comes back after its own Update, and Setup starts it
without administrator rights) and #560 (the broken `exit-all` endpoint removed; all under "On
`main` since v1.18.87").

- **The Docker test install, v1.18.86 → v1.18.87 from Control Panel → Updates** (3 December,
  17:21:40 to 17:24:26 local; the owner: "update the test install from the page", and pressed
  Update; the assistant started Docker Desktop and followed the job's status file): 15 %
  downloading, 55 % installing at 17:21:46, 75 % rebuilding at 17:22:26 (no build cache since
  the morning's cleanup: 2 min), 100 % "Updated to 1.18.87". Backup
  `pre_upgrade_2026-12-03_172157`; `/health` v1.18.87, migrations healthy; image
  `sms-fullstack:v1.18.87`.

- **The cloud VM on the `v1.18.87` tag** (`137ab5adf`; 14:27 to 14:29 UTC on 3 December, on
  the owner's "update the VM to v1.18.87"): built in 105 s, healthy 125 s after the start; no
  migration, so no pre-migration backup; `/health` v1.18.87 on PostgreSQL, migrations healthy.
  Script `D:\tmp\sms-tools\vm_update_1_18_87.sh`.

- **Smoke test before the release** (on `9c443d729`, the code of #540, VERSION v1.18.87; scripts
  in `D:\tmp\sms-tools\smoke87`; old = the released v1.18.86 Lite): v1.18.86 seeds a profile
  (17 of 17), the new build on it (15 of 15), every page as a teacher (14) and an administrator
  (17) in English and Greek with no API answer of 400 or more and no console error, the update
  check answers "no update" on v1.18.87, v1.18.86 again on the same profile (6 of 6).
- **Before the tag:** no open pull request, Dependabot quiet, Docker Desktop stopped.
  `RELEASE_READY` (09:41 to 10:59 local): backend 2,599 passed of 2,645 in 46 batches, 0
  failed; the frontend suite passed; release commit `7a56e1248`; the local test installer
  90,276,576 bytes, never uploaded. The hand-written notes commit `137ab5adf` passed
  `COMMIT_READY -Quick` in a clone; `DOCKER_BUILD_CHECK.ps1 -Version 1.18.87` on it: amd64 and
  arm64 in 5.1 min; CI/CD and E2E green on the same commit.
- **Verified on the published assets:** `SMS_Installer_1.18.87.exe` 87,658,384 bytes, SHA-256
  `f5d3ba95…1774` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped by DigiCert, file version v1.18.87, not the local build;
  `SMS_Android_1.18.87.apk` 4,685,700 bytes, SHA-256 `cb0466db…a8ae` = GitHub's digest,
  `versionCode 118087`, signer `686fb6ed…d2ea` as before. The release text is identical to
  `.github/RELEASE_NOTES_v1.18.87.md`; it is the latest release.
- **Docker housekeeping on this PC** (the owner, 3 December): the images `sms-fullstack`
  v1.18.79, v1.18.80, v1.18.83 and v1.18.85 and `redis:7-alpine` (a trial; only the
  multi-container compose layout uses it) removed, 3.4 GB; the whole build cache cleared, 7.03
  GB. Kept: `sms-fullstack:v1.18.86` (the test install), `postgres:16-alpine` (the installer's
  connection test runs it with `--pull=never`), `postgres:14-alpine` (smoke tests; the NAS runs
  14) and `alpine:latest` (`DOCKER.ps1`'s volume work). The next rebuild has no cache: slower,
  within the page's 20-minute wait.

**Before that: v1.18.86 released 2026-12-03** (tag on `6033c1d09`, 01:35 local, run by the
assistant; the owner: "release v1.18.86", then "continue unattended until the release is
finished"). It carries #539 only (under "In v1.18.86": the Updates page asks again after a
Docker update). **No database change:** v1.18.84 to v1.18.86 work on the same database. **Both
updates are done** (below): the cloud VM, and the Docker test install from its page, which
proved todo 40 to the end.

- **The Docker test install, v1.18.85 → v1.18.86 from Control Panel → Updates** (3 December,
  08:46:42 to 08:49:05 local; the owner: "update the test install from the page", and pressed
  Update; the assistant started Docker Desktop and followed the job's status file). **The owner
  saw no console window, no UAC prompt and no question** (#531's hidden rebuild and #528), and
  **the card then said Current Version v1.18.86** (#539). **The timeline followed every phase**
  (#529): 5 % handed to the host task, 15 % downloading, 45 % checking SHA-256 and signature,
  55 % installing (08:47:01 to 08:47:36), 75 % rebuilding, 100 % "Updated to 1.18.86" at
  08:49:01. Backup `pre_upgrade_2026-12-03_084705`; `/health` v1.18.86, migrations healthy; the
  data the same (1 student, 26 courses, 2 enrolments); the watcher restarted itself. **Todo 40 is
  proven to the end.** Found: the timeline's "Installer: Pending" and "Downloaded: 0" beside
  "Installing 1.18.86" (fixed in v1.18.87, under "In v1.18.87").
- **The cloud VM on the `v1.18.86` tag** (`6033c1d09`; 06:15 to 06:17 UTC on 3 December, on
  the owner's "update the VM to v1.18.86"): built in 106 s, healthy 126 s after the start; no
  migration, so no pre-migration backup; `/health` v1.18.86 on PostgreSQL, migrations healthy.
  Script `D:\tmp\sms-tools\vm_update_1_18_86.sh`.

- **Smoke test before the release** (on `03a98759b`, VERSION v1.18.86; scripts in
  `D:\tmp\sms-tools\smoke86`; old = the released v1.18.85 Lite): v1.18.85 seeds a profile (17
  of 17), the new build on it (15 of 15), every page as a teacher (14) and an administrator
  (17) in English and Greek with no API answer of 400 or more and no console error, the update
  check answers "no update" on v1.18.86, v1.18.85 again on the same profile (6 of 6).
- **Before the tag:** no open pull request, Dependabot quiet, Docker Desktop stopped.
  `RELEASE_READY` (23:31 on 2 December to 00:55 local): backend 2,599 passed of
  2,645 in 46 batches, 0 failed; the frontend suite passed; release commit `e28409fc7`; the
  local test installer 90,273,488 bytes, never uploaded. The hand-written notes commit
  `6033c1d09` passed `COMMIT_READY -Quick` in a clone; `DOCKER_BUILD_CHECK.ps1 -Version
  1.18.86` on it: amd64 and arm64 in 5.4 min; CI/CD and E2E green on the same commit.
- **Verified on the published assets:** `SMS_Installer_1.18.86.exe` 87,643,024 bytes, SHA-256
  `13094bb6…56c8` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped by DigiCert, file version v1.18.86, not the local build;
  `SMS_Android_1.18.86.apk` 4,685,720 bytes, SHA-256 `36752d8c…82a5` = GitHub's digest,
  `versionCode 118086`, signer `686fb6ed…d2ea` as before. The release text is identical to
  `.github/RELEASE_NOTES_v1.18.86.md`; it is the latest release.

**Before that: v1.18.85 released 2026-12-02** (tag on `50d1ef470`, run by the assistant; the
owner, the same day: "Release, then VM to 85"). It carries everything under "In v1.18.85" below:
the change-password form says why the server refuses (todo 89, #537) and `passlib` removed, old
PBKDF2 hashes checked with `hashlib`, `bcrypt` pinned (#538). **No database change:** v1.18.84
and v1.18.85 work on the same database. **Both updates the owner chose are done** (below): the
Docker test install from its page, and the cloud VM straight from v1.18.83.

- **The Docker test install, v1.18.83 → v1.18.85 from Control Panel → Updates** (14:34 local;
  the owner pressed Update: the admin's password is the owner's own). **No click and no UAC
  prompt** (#528): the installer ran 14:34:07 to 14:34:41 without its upgrade question (on
  2026-12-01 it waited until the owner clicked "Ναι"), made `pre_upgrade_2026-12-02_143425` and
  a database backup, the rebuild followed and the app answered as v1.18.85 at 14:36:10; the
  watcher logged "Updated to 1.18.85" and restarted itself; the data the same (1 student, 26
  courses, 2 enrolments); the page said "Updated to 1.18.85". **Still to prove on the next
  update:** the rebuild's console window was visible, because the watcher running was v1.18.83's
  code loaded on 1 December (the installed `update-watcher.ps1` is v1.18.85's, with the hidden
  rebuild of #531), and the timeline stayed at 5 % for the same reason (#529). Found: the card's
  stale version (fixed in v1.18.86, under "In v1.18.86").
- **The cloud VM on the `v1.18.85` tag** (`50d1ef470`; 12:36 to 12:40 UTC, on the owner's
  "Release, then VM to 85"): built in 179 s, healthy 205 s after; no migration, so no
  pre-migration backup; `/health` v1.18.85 on PostgreSQL. Script
  `D:\tmp\sms-tools\vm_update_1_18_85.sh`.

- **Smoke test before the release** (on the code of #538, VERSION v1.18.85; scripts in
  `D:\tmp\sms-tools\smoke85`; old = the released v1.18.84 Lite): the released Lite → the new
  build on one profile → v1.18.84 again, 58 checks, all passed; on the new Lite an account whose
  row held a passlib hash signed in and its row became bcrypt; passlib is not packed, bcrypt is;
  the change-password form on SMS Lite and on a source server, English and Greek.
- **Before the tag:** no open pull request, Dependabot quiet, Docker Desktop stopped.
  `RELEASE_READY` (11:00 to 12:55 local): backend 2,599 passed of 2,645 in 46 batches, 0 failed;
  the frontend suite passed; release commit `4608389c7`; the local test installer 90,281,736
  bytes, never uploaded. The hand-written notes commit `50d1ef470` passed `COMMIT_READY -Quick`
  in a clone; `DOCKER_BUILD_CHECK.ps1 -Version 1.18.85` on it: amd64 and arm64 in 4 min; CI/CD
  and E2E (77 passed) green on the same commit.
- **Verified on the published assets:** `SMS_Installer_1.18.85.exe` 87,632,280 bytes, SHA-256
  `f53ddba0…3742` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped by DigiCert, file version v1.18.85, not the local build;
  `SMS_Android_1.18.85.apk` 4,685,664 bytes, SHA-256 `b74ca5ff…1079` = GitHub's digest,
  `versionCode 118085`, signer `686fb6ed…d2ea` as before. The release text is identical to
  `.github/RELEASE_NOTES_v1.18.85.md`; it is the latest release.

**Before that: v1.18.84 released 2026-12-02** (tag on `e7bc71630`, run by the assistant; the
owner: "proceed with release", then "continue unattended until finish all"). It carries
everything under "In v1.18.84" below: SMS Lite's second start and port rules (#532), Add Course
saving without the year box (#533, found by this release's smoke test), the update from the page
running without a click and ending right (#528 to #531), and the dependency and security updates
of 30 November and 1 December (`cross-spawn`, `glob`, `minimatch`, `tar`, the npm and pip
groups). **No database change:** v1.18.83 and v1.18.84 work on the same database. **The cloud
VM still runs v1.18.83:** its update waits for the owner's word.

- **Smoke test before the release** (on `e1e4b0f00`, the code of #533; scripts in
  `D:\tmp\sms-tools\smoke84`; old = the released v1.18.83 Lite): the released Lite → the new
  build on one profile → v1.18.83 again, 17 + 15 + 6 checks, all passed; the pending-password
  notice, its 403 by name, the update check and a Greek PDF report (3 + 11 + 8); the add and
  edit forms of students and courses in English and Greek, against v1.18.83 (that comparison
  found #533: v1.18.83 cannot add a course without an edited year); every page as a teacher (14)
  and as an administrator (17), in both languages, clean; the Attendance courses of the day, 8 +
  8; SMS Lite started twice, after a Logout, over a hung copy, against another program (Retry,
  Cancel), next to a UDP program, over v1.18.83 (replaced in 37 s) and the Control Panel's
  restart. #536 (`tar`) and the two `minimatch` bumps came after it and change only build
  tooling packages in the lockfile.
- **Before the tag:** the first `RELEASE_READY` run (22:37 local) hung: Dependabot auto-merged
  the two `minimatch` pull requests 1 and 4 minutes after it started, its gate said "Remote
  branch is ahead or diverged" and waited; it was stopped by hand before any bump. #536 went
  in first, then the second run (00:02 to 01:24, never under 5.7 GB free, Docker Desktop
  stopped): backend 2,580 passed, 46 skipped, 0 failed; the frontend suite passed; release
  commit `0d0dc2332`; the local test installer 90,670,504 bytes, signed, never uploaded. The
  hand-written notes commit `e7bc71630` passed `COMMIT_READY -Quick` in a clone;
  `DOCKER_BUILD_CHECK.ps1 -Version 1.18.84` on it: amd64 and arm64 in 6.1 min; CI/CD (backend
  2,567 passed / 59 skipped, frontend 184 files / 2,424 tests) and E2E green on the same commit.
- **Verified on the published assets:** `SMS_Installer_1.18.84.exe` 88,030,672 bytes, SHA-256
  `6bb0708a…5f74` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped by DigiCert, file version v1.18.84, not the local build;
  `SMS_Android_1.18.84.apk` 4,685,264 bytes, SHA-256 `f05339f0…1897` = GitHub's digest,
  `versionCode 118084`, signer `686fb6ed…d2ea` as before. The release text is identical to
  `.github/RELEASE_NOTES_v1.18.84.md`; it is the latest release.
- **Mail:** the owner changed the Brevo SMTP key on 2026-12-01 and saved it on the cloud VM
  (Control Panel → Email, 22:52 local; the test mail arrived). The home app has it too (the
  owner, 2026-12-02: saved there earlier).

**Before that: v1.18.83 released 2026-11-28** (tag on `7f548ee89`, run by the assistant; the
owner: "release v1.18.83"). It carries PRs 510 and 511, under "In v1.18.83" below: the
Attendance page lists only the courses taught on the selected day (511), and `pypdf` held below
7.2 for the report PDF tests (510). **No database change:** v1.18.82 and v1.18.83 work on the same
database. **The cloud VM runs v1.18.83** (below).

- **Before the tag:** `RELEASE_READY` ran twice. The first run (with the suites: backend 2,538
  passed, the frontend suite passed, never under 7.7 GB free, Docker Desktop stopped) stopped at
  signing the local test installer: the timestamp server did not answer once. It answered
  minutes later; the second run, with `-SkipTests` on the same code, made the release commit
  `4fcbef6cf` and the local test installer (90,440,072 bytes, signed, never uploaded). The
  hand-written notes commit `7f548ee89` passed `COMMIT_READY -Quick` in a clone (backend 2,538
  passed); `DOCKER_BUILD_CHECK.ps1 -Version 1.18.83` on it: amd64 and arm64 in 5.4 min; CI/CD and
  E2E green on the same commit.
- **Smoke test before the release** (on `c8d46f79b`, the final code; scripts in
  `D:\tmp\sms-tools\smoke83`): the released v1.18.82 Lite → the new build on one profile → v1.18.82
  again, 17 + 15 + 6 checks, all passed; a browser walk of the new Lite as a teacher (14 pages)
  and as an administrator (17), in English and Greek, clean; the Attendance course list by day, 8
  checks in each language, all passed. No PostgreSQL run: no backend or database change since
  v1.18.82, whose smoke ran on PostgreSQL 14.
- **Verified on the published assets:** `SMS_Installer_1.18.83.exe` 87,735,688 bytes, SHA-256
  `9643dc78…bc61` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped by DigiCert, file version v1.18.83, not the local build;
  `SMS_Android_1.18.83.apk` 4,682,343 bytes, SHA-256 `d1db2bba…6e6f` = GitHub's digest,
  `versionCode 118083`, signer `686fb6ed…d2ea` as before. The release text is identical to
  `.github/RELEASE_NOTES_v1.18.83.md`.
- **The cloud VM runs v1.18.83** (2026-11-28, 21:02 to 21:04 UTC, over SSH; the owner: "update
  the VM to v1.18.83"): `git checkout v1.18.83` (`7f548ee89`), `docker compose up -d --build`
  (105 s), healthy 130 s after the start. No migration and no pre-migration backup (none was
  due); `/health` v1.18.83, the database connected, the migrations at head; the shared database
  stays at `e5c1a7d9b3f2`. No forced backup (the daily one stays at about 15:56 UTC). Script:
  `D:\tmp\sms-tools\vm_update_1_18_83.sh`.

**Before that: v1.18.82 released 2026-11-25** (tag on `2aacc4291`, run by the assistant; the
owner, offered it with the dead code: "do all suggested"). It carries PRs 502 to 509, under "In
v1.18.82" below: the Semester Archive preview's 500 of v1.18.81 fixed (502), a failed student
recorded as failed at the archive run and the course taken again fresh (503, todo 87), the
Analytics export following the filters (504), the custom reports' sort, filters, CSV and GPA
templates (505) and their builder (506), Utils → Reports tidied (507), the Grading page's form
kept while the list reloads (508), the dead code removed (509). **Two database changes:**
migration `d8b3f1a6c2e9` (additive: `student_course_performance.fail_reason`,
`semester_archive_exports.enrollments_failed`, the unique index limited to passed records) and
`e5c1a7d9b3f2` (data only: the three GPA templates on the percent scale). **The shared database
is at `e5c1a7d9b3f2` since 2026-11-25, 03:55 UTC** (the cloud VM's first start on v1.18.82,
below). **v1.18.81 keeps working on the new schema, with one exception:** once v1.18.82 saves a
custom report (filters and sort as lists), v1.18.81's list of custom reports answers 500
(Pydantic `dict_type`); the release text says to update every installation sharing a database
together.

- **Before the tag:** `RELEASE_READY` (release commit `48c4d2854`, about 70 min under the memory
  watchdog, never under 5.0 GB free, Docker Desktop stopped): backend 2,538 passed, 46 skipped,
  0 failed; the frontend suite passed; the local test installer 90,465,984 bytes, never uploaded.
  The notes commit `2aacc4291` passed `COMMIT_READY -Quick` in a clone; `DOCKER_BUILD_CHECK.ps1
  -Version 1.18.82` on it: amd64 and arm64 in 4.3 min; CI/CD (backend 2,527 passed and 57
  skipped, frontend 181 files) and E2E green on the same commit.
- **Smoke test before the release** (on `e7ce48f71`, the final code; scripts in
  `D:\tmp\sms-tools\smoke82`): SMS Lite v1.18.81's code → the new build on one profile, 17, 15
  and 6 checks (the migrations to the head, Greek intact, the stored GPA templates repaired, an old
  report's dict sort applied in a CSV with a byte-order mark, two filters and a sort saved as
  lists, the Analytics Excel following a course filter, the archive preview and run with two
  failed students, one enrolled again with a clean record, v1.18.81 on the new schema);
  PostgreSQL 14.25 the same 17 + 15 + 6, both migrations down and up, Greek intact; a browser walk
  of the new Lite as a teacher (14 pages) and as an administrator (17), in English and Greek, no
  failed request and no console error.
- **Verified on the published assets:** `SMS_Installer_1.18.82.exe` 87,717,312 bytes, SHA-256
  `30f1450a…9747` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped by DigiCert, file version v1.18.82, not the local build;
  `SMS_Android_1.18.82.apk` 4,681,559 bytes, SHA-256 `c6fbd9dc…33da` = GitHub's digest,
  `versionCode 118082`, signer `686fb6ed…d2ea` as before. The release text is identical to
  `.github/RELEASE_NOTES_v1.18.82.md`; the release has those two files only and is the latest.
- **The cloud VM runs v1.18.82** (2026-11-25, 03:53 to 03:55 UTC, over SSH; the owner: "update
  the VM to v1.18.82"): `git checkout v1.18.82` (`2aacc4291`), `docker compose up -d --build`
  (114 s), healthy 144 s after the start. The first start made
  `pre_migration_20261125_035507.enc` by itself, then ran `c7d4e2a9f1b6 -> d8b3f1a6c2e9 ->
  e5c1a7d9b3f2` on the shared database; no error line in the log; `/health` v1.18.82, the
  database connected, the migrations at head. No forced backup (the daily one stays at about
  15:29 UTC). Script: `D:\tmp\sms-tools\vm_update_1_18_82.sh`.

**Before that: v1.18.81 released 2026-11-24** (tag on `ec257a61b`, run by the assistant; the
owner, asked when to release: "After todo 83"). It carries PRs 472 to 501, under "In v1.18.81"
below. **Final grades change in some courses:** a teacher marks a Midterm or Final Exam grade as
the retake, which replaces the earlier sitting, and a final exam retake under 50 fails the course
(todo 80); a Late counts as attended in an Attendance rule too, with the number of Lates shown
where the teacher evaluates (todo 77); rules find their grades whatever the spelling, a final quiz
is coursework (todos 77 and 86); a course without rules counts the Weight (todo 77); the Students
page, the Profile and the student report show a course's average until its Final Exam is graded,
then its final grade (todo 83). Also: the grade sheets and Analytics by category (todo 75, stages 1
to 3), Excused days close Rate (todo 78), the semester archive keeps failed students out (todo 85),
the page's language for Greek capitals (todo 76), todos 81, 82 and 84, the gate and CI fixes 472 to
475 and 488, and the Dependabot batches 476 to 482. **One database change:** migration
`c7d4e2a9f1b6`, additive (`grades.is_retake`, NOT NULL with the server default false, so no stored
grade is a retake). **The shared database is at `c7d4e2a9f1b6` since 2026-11-24, 14:22 UTC**,
migrated by a dev backend started from the main tree, not by the cloud VM (below). **A
v1.18.80 server keeps working on a database that has it** (tried before the tag on PostgreSQL 14:
it read and made grades, the server default filling the new column; its startup log says "Can't
locate revision" and nothing else changes).

- **Before the tag:** `RELEASE_READY` (no `-TagRelease`, release commit `547e368f1`, 71 min
  under the memory watchdog, never under 10.7 GB free, with Docker Desktop stopped): exit 0,
  backend 2,534 passed, 49 skipped, 0 failed, the frontend suite passed; the local test
  installer built (90,465,608 bytes, never uploaded). The hand-written notes commit `ec257a61b`
  passed `COMMIT_READY -Quick` (in a clone); `DOCKER_BUILD_CHECK.ps1 -Version 1.18.81` on it: the
  image builds for amd64 and arm64 (5.4 min; the release commit's own run passed too); CI/CD
  (backend 2,523 passed and 60 skipped, frontend 2,424) and E2E (77 passed) green on the same
  commit.
- **Smoke test before the release** (on the final code, the tree of `ce7173bdc`): SMS Lite
  v1.18.80 → the new build on one profile, 32 of 33 checks (the one miss was the check's own
  mistake, two retakes marked at once, and passed once fixed; the data kept, the migration on SQLite, no stored grade
  a retake, Greek text intact, the latest sitting counting without a mark, a marked retake under 50
  failing the course with the grade kept, a homework refused as a retake with 422, the courses
  summary's `final_grade_ready`, the grade sheet's failed retake); PostgreSQL 14.25, 34 of 34:
  the same checks, v1.18.80 run again on the upgraded database, and the migration down and up; a
  browser walk as a teacher (12 pages) and as an administrator (15), in English and Greek, no
  failed request and no console error.
- **The tag's release, installer and APK workflows succeeded. Verified on the published
  assets:** `SMS_Installer_1.18.81.exe` 87,729,120 bytes, SHA-256 `f8d83f6a…2e18` = GitHub's
  digest, Authenticode Valid, CN=AUT MIEEK, thumbprint `2693C1B1…075D`, timestamped by DigiCert,
  file version v1.18.81, not the local build (90,465,608 bytes); `SMS_Android_1.18.81.apk`
  4,679,983 bytes, SHA-256 `f71f8af7…7754` = GitHub's digest, `versionCode 118081`, signer
  `686fb6ed…d2ea` as before. The release has the hand-written text (identical to
  `.github/RELEASE_NOTES_v1.18.81.md`) and those two files only, and is the latest release.
- **The shared database was migrated from the dev PC, two minutes before the VM's update**
  (2026-11-24, 16:22 local, 14:22 UTC): a backend started from the main tree (v1.18.81, the
  main tree's `.env` naming the shared database; not started by the assistant; a browser loaded
  its sign-in page, and it was stopped again at about 16:25) made
  `backups/database/pre_migration_20261124_162254.enc` on the dev PC (531,092 bytes, encrypted
  with the dev PC's key), then ran `f4c2a8d6e1b3 -> c7d4e2a9f1b6`. The VM, still on v1.18.80,
  ran on the migrated database for about five minutes (its `/health` healthy, `at_head: false`),
  as tried before the tag. That backup is on the dev PC only: the off-site copies send the VM's.
- **The cloud VM runs v1.18.81** (2026-11-24, 14:24 to 14:28 UTC, over SSH; the owner, offered
  the update: "do all suggested"): `git checkout v1.18.81` (`ec257a61b`), `docker compose up -d
  --build` (206 s), healthy 231 s after the build began. It had nothing to migrate, so it made no
  backup of its own (its newest is still the daily one of 2026-11-23, 15:34 UTC; the next is due
  at about 15:34 UTC). `/health` v1.18.81, the database connected, the migrations at head; read
  only, 38 grades, none marked as a retake; the student list answers 401 without a sign-in; the
  Privacy page answers `configured: true`; no ERROR line, no traceback (one WARNING, the standing
  CSRF notice); the off-site timer active.

**Before that: v1.18.80 released 2026-11-22** (tag on `ce5d07cc1`, run by the assistant; the
owner: "continue unattended for all pending tasks until successfully reach to v1.18.80"). It
carries PRs 464 to 471, under "In v1.18.80" below: the Docker host task's rebuild starts from
"C:\Program Files\SMS" (464), the cloud VM's backups copied to Oracle Object Storage (465,
running on the VM since 2026-11-21), every course change in the audit log (466, todo 70), a
warning before a save changes a course's absence limits (467, todo 69), a schedule changed in
the middle of a semester keeps the weeks already taught (468, todo 71), attendance recorded
where the schedule has no lesson shown (469, todo 72), SMS Lite and a page in the background
(470, todo 67), the Updates panel's failures in the page's language (471, the rest of todo 66).
**One database change:** migration `f4c2a8d6e1b3`, additive (a nullable
`courses.semester_periods`, empty for every course). **The shared database is at
`f4c2a8d6e1b3` since 2026-11-22, 06:32 UTC** (the cloud VM's first start on v1.18.80, below).
**A v1.18.79 server keeps working on a database that has it** (tried
2026-11-22 with the v1.18.79 Lite on a profile the new build had migrated: `/health` healthy,
only its migration check "degraded" (`at_head: false`); it read the courses and students,
made a course (the new column empty) and edited one; its startup log says "Can't locate
revision identified by 'f4c2a8d6e1b3'" and nothing else changes).

- **Before the tag:** `RELEASE_READY` (no `-TagRelease`, release commit `c2f4672ab`, 66 min
  under the memory watchdog, never under 3.8 GB free, with Docker Desktop stopped): exit 0,
  backend 2,120 passed, 49 skipped, 0 failed, the frontend suite passed; the local test
  installer built (90,279,224 bytes, never uploaded). The hand-written notes commit `ce5d07cc1`
  passed `COMMIT_READY -Quick`; `DOCKER_BUILD_CHECK.ps1 -Version 1.18.80` on it: the image
  builds for amd64 and arm64 (4.3 min; the release commit's own run passed too); CI/CD
  (backend 2,111 passed and 58 skipped) and E2E (77 passed) green on the same commit.
- **Smoke test before the release** (on `0fdee9560`, the final code): SMS Lite v1.18.79 →
  the new build on one profile, 15 of 15 checks (the data kept, the migration on SQLite, the
  schedule preview 42 → 35, a save from week 8 giving 35 periods with 10 absences allowed, the
  audit entry naming the teacher, a correction clearing the total, week 15 refused with 422,
  `job_not_found`, the page-id heartbeat); PostgreSQL 14 from `e2b7c9d4a1f6` to
  `f4c2a8d6e1b3`, down and up again, Greek text intact; a browser walk of 8 pages as a teacher
  and as an administrator, no failed request and no console error. Live, a page in the
  background kept Lite up 111 s and Logout stopped it with a page open; "closed → 30 s" is
  covered by the unit tests only (Edge tabs the smoke opened by mistake kept beating).
- **The tag's release, installer and APK workflows succeeded. Verified on the published
  assets:** `SMS_Installer_1.18.80.exe` 87,495,040 bytes, SHA-256 `d5a2fe5f…dade6` = GitHub's
  digest, Authenticode Valid, CN=AUT MIEEK, thumbprint `2693C1B1…075D`, timestamped, file
  version v1.18.80, not the local build (90,279,224 bytes); `SMS_Android_1.18.80.apk`
  4,644,761 bytes, SHA-256 `c929da7d…8984` = GitHub's digest, `versionCode 118080`, signer
  `686fb6ed…d2ea` as before. The release has the hand-written text (identical to
  `.github/RELEASE_NOTES_v1.18.80.md`) and those two files only, and is the latest release.
- **The cloud VM runs v1.18.80** (2026-11-22, 06:30 to 06:33 UTC, over SSH; the owner: "update
  the VM to v1.18.80"): `git checkout v1.18.80` (`ce5d07cc1`), `docker compose up -d --build`
  (107 s), healthy 137 s after the build began. Its first start made the backup before
  migrating, `pre_migration_20261122_063245.enc` (520,402 bytes, encrypted), then ran
  `e2b7c9d4a1f6 -> f4c2a8d6e1b3` on the shared database. `/health` v1.18.80, the database
  connected, the migrations at head; the student list answers 401 without a sign-in; the
  Privacy page answers `configured: true`; no ERROR line, no traceback (one WARNING, the
  standing CSRF notice). The off-site copy's next run (06:34 UTC) sent that backup to Object
  Storage (1 copied, 0 failed). No backup was forced: the daily one counts only the
  `auto_backup_*` files, so it stays at about 15:26 UTC.
- Found while releasing, not this release's doing: the CI load tests fail every request
  without failing the job (todo 73).
- **The releases before it are archived** (2026-11-22, from 11:48 UTC; the owner: "set all
  previous releases before v1.18.80 to prereleases and remove their assets, there is no need of
  them"). The 22 releases v1.18.58 to v1.18.79 (the ones still on GitHub; older tags had no
  release any more) are prereleases, and their 44 files (an installer and an APK each, about
  1.9 GB) are deleted; their text and their tags stay. Done with `gh release delete-asset` and
  `gh release edit --prerelease`, not with `scripts/ops/archive-releases.ps1` (it prepends a
  v1.6.3 note and deletes nothing). v1.18.80 is untouched: the latest release, its two files
  with the same SHA-256. The Updates panel and the update banner read `/releases/latest` (the
  preview channel the newest non-draft release), so nothing changes for an installation; the
  Release Asset Sanitizer ran on each edit and had nothing to remove; no build workflow listens
  to release events. **v1.18.80 stays as the reference release, with its files** (the owner:
  "not yet, let's let v1.18.80 as reference"). Files deleted from a release cannot be put back
  as they were (an old tag's workflow is never run again).
- **The owner's Docker test install on the dev PC runs v1.18.80** (seen 2026-11-22 at about
  17:00 local: `C:\Program Files\SMS` at v1.18.80, its image `sms-fullstack:v1.18.80` built at
  09:52 local, the `sms-app` container created at 12:51 and stopped cleanly; how the update
  was run is not recorded).
- **Todo 50 has nothing left** (2026-11-22, the owner's choices from a list of names, sizes
  and dates, nothing opened): the older installations' copies in `D:\SMS\AUT` and three loose
  `.db` files went to the Recycle Bin; an old v1.18.15 "Unicode Trial" install,
  `C:\Program Files (x86)\SMS-UT`, with 881 backups made before the health text was deleted,
  was removed with its own uninstaller; `D:\SMS\CONFIDENTIAL\sms-content` stays; the Privacy
  settings are not needed on a home install. Todo 50 is in part 5 of the archive.

**Before that: v1.18.79 released 2026-11-21** (tag on `0d3554c3b`, run by the assistant; the
owner: "release v1.18.79 and update the VM"). It carries PRs 456 to 463, under "In v1.18.79"
below: SMS Lite's Update saves its download in the user's profile and starts SMS Lite again with
the user's own rights, the uninstall entry in Settings → Apps works and No keeps the settings,
the Updates panel says what failed in the page's language, the Control Panel reads in both
themes, the release notes keep Greek text intact, and the dependency review checks an allow
list of licences. **No database change** (the shared database stays at `e2b7c9d4a1f6`). **SMS
Lite up to v1.18.78 cannot install this version by itself:** it takes the installer once, run
by hand (the release text says so).

- **Before the tag:** `RELEASE_READY` (no `-TagRelease`, release commit `ff70a5352`, 69 min
  under the memory watchdog, never under 7.0 GB free): exit 0, backend 2,086 passed, 43
  skipped, 0 failed, the frontend suite passed; the local test installer built (never
  uploaded). The hand-written notes commit `0d3554c3b` passed `COMMIT_READY -Quick`;
  `DOCKER_BUILD_CHECK.ps1 -Version 1.18.79` on it: the image builds for amd64 and arm64 (5 min;
  the release commit's own run passed too); CI/CD (backend 2,073 passed and 56 skipped,
  frontend 2,100) and E2E (77 passed) green on the same commit; the tag's release, installer
  and APK workflows succeeded.
- **Verified on the published assets:** `SMS_Installer_1.18.79.exe` 87,434,424 bytes, SHA-256
  `82ee4de9…290f` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped, file version v1.18.79, not the local build (90,222,784 bytes);
  `SMS_Android_1.18.79.apk` 4,637,277 bytes, SHA-256 `36874ca9…f2fc` = GitHub's digest,
  `versionCode 118079`, signer `686fb6ed…d2ea` as before. The release has the hand-written text
  (identical to `.github/RELEASE_NOTES_v1.18.79.md`) and those two files only.
- **The cloud VM runs v1.18.79** (2026-11-21, 20:57 to 20:59 UTC, over SSH, on the same word):
  `git checkout v1.18.79`, `docker compose up -d --build` (107 s), healthy 128 s after the
  build began. `/health` v1.18.79 with the database connected and the migrations at head, on
  the VM and through the tailnet; the student list answers 401 without a sign-in; the Privacy
  page answers `configured: true`; no ERROR line, no traceback (one WARNING, the standing CSRF
  notice). No backup was forced (no database change); the daily one stays at about 15:36 UTC.
- **The owner's Docker test install on the dev PC runs v1.18.79** (the owner, 23:02 local
  time, with Update in the Control Panel: todo 40's Docker half). The host task installed the
  release, then its rebuild failed with exit code 64; the owner started SMS from SMS Manager.
  The fix is under "In v1.18.80".
- **The cloud VM's backups are also copied off the VM since 2026-11-21**, to a bucket in
  Oracle Object Storage every 6 hours, watched by a second healthchecks.io check (todo 55; the
  owner: "set up the backup copies to Object Storage"). Under "In v1.18.80".

**Before that: v1.18.78 released 2026-11-21** (tag on `1ea198829`, run by the assistant; the
owner's go-ahead of 2026-11-20, after going through every open todo: "Release + update VM").
It carries PRs 448 to 455, under "In v1.18.78" below: backups, restore and the other
dangerous Control Panel actions need a signed-in administrator also on the PC itself (448 to
450), a backup right before a migration (451), no log files written into the checkout by a
test run (452), readable leftovers beside encrypted backups removed (453), the Database
panel's backups encrypted (454), readable Present/Late buttons, footer and Dashboard text
(455). **No database change** (the shared database stays at `e2b7c9d4a1f6`; the test data
erased on 2026-11-20 was a data change by hand, under "In v1.18.78").

- **Before the tag:** `RELEASE_READY` (no `-TagRelease`, release commit `41aa010ff`, 93 min
  under a memory watchdog, never under 4.4 GB free): exit 0, backend 2,075 passed, 43 skipped,
  0 failed, the frontend suite passed; the local test installer built and its checks passed
  (never uploaded). The hand-written notes commit `1ea198829` passed `COMMIT_READY -Quick`;
  `DOCKER_BUILD_CHECK.ps1 -Version 1.18.78` on it: the image builds for amd64 and arm64 (4.7
  min; the release commit's own run passed too); CI/CD and E2E green on the same commit; the
  tag's release, installer and APK workflows succeeded.
- **Verified on the published assets:** `SMS_Installer_1.18.78.exe` 87,426,656 bytes, SHA-256
  `e94ccc4d…ffdb` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped, file version v1.18.78, not the local build (90,215,520 bytes);
  `SMS_Android_1.18.78.apk` 4,636,637 bytes, SHA-256 `a94dfa37…2d2e` = GitHub's digest,
  `versionCode 118078`, signer `686fb6ed…d2ea` as before. The release has the hand-written text
  (identical to `.github/RELEASE_NOTES_v1.18.78.md`) and those two files only.
- **The cloud VM runs v1.18.78** (2026-11-21, 07:22 to 07:25 UTC, over SSH, on the same
  go-ahead): `.env` copied to `~/env.cloud.backup.20261121`, the privacy controller's name and
  contact added to it (the owner's values, typed in the session; not recorded here, todo 50),
  `git checkout v1.18.78`, `docker compose up -d --build` (106 s), healthy 19 s later. `/health`
  v1.18.78 with the database connected, on the VM and through the tailnet; the student list
  answers 401 without a sign-in; `/api/v1/privacy/info` answers `configured: true` with the
  owner's values; no ERROR line, no traceback (one WARNING, the standing CSRF notice). **The
  plain panel backup of 16 November was encrypted at the first automatic check** (07:26:00
  UTC, "Encrypted 1 old plain backup(s)…"): `/data/backups/postgres` is empty and
  `primary_student_management_20261116_184624.enc` is in `/data/backups/database`. No
  backup was forced (no database change); the daily one stays at about 15:36 UTC.
- **The owner's Docker test install on the dev PC runs v1.18.78** (2026-11-21, the installer
  run by hand through UAC; todo 40 says why not from the page, and what is still untested).
  Replaced from 15:10 to 17:01 the same day by todo 40's SMS Lite test (the owner's word), then
  put back: v1.18.78, Docker edition, the same `.env` and the same SQLite data (todo 40).

**Before that: v1.18.77 released 2026-11-20** (tag on `09c7c0d3a`, run by the assistant; the
owner: "review current state and if all todos are covered, prepare a new release so to include
all the changes accordingly"; every open todo waits for the owner, so it carries what `main`
had). It carries PR 447 only, under "In v1.18.77" below: **`/health` no longer holds the event
loop** (todo 52 stage 3) and the dead import validator is gone (todo 56). **No database
change** (the shared database stays at `e2b7c9d4a1f6`).

- **Before the tag:** `RELEASE_READY` (no `-TagRelease`, release commit `da95ba89e`): exit 0,
  backend 1,997 passed, 43 skipped, 0 failed, the frontend suite passed; the local test
  installer built and its smoke and frozen-Lite checks passed (never uploaded). The hand-written
  notes commit `09c7c0d3a` passed `COMMIT_READY -Quick`; `DOCKER_BUILD_CHECK.ps1 -Version
  1.18.77` on it: the image builds for amd64 and arm64 (0.7 min, from the cache of the run on
  `da95ba89e` 15 minutes earlier, 5.6 min; only docs differ); CI/CD and E2E green on the same
  commit; the tag's release, installer and APK workflows succeeded.
- **Verified on the published assets:** `SMS_Installer_1.18.77.exe` 87,421,360 bytes, SHA-256
  `89b11646…f337` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped, file version v1.18.77, not the local build (90,217,600 bytes);
  `SMS_Android_1.18.77.apk` 4,636,109 bytes, SHA-256 `58bd79f5…a214` = GitHub's digest,
  `versionCode 118077`, signer `686fb6ed…d2ea` as before. The release has the hand-written text
  (identical to `.github/RELEASE_NOTES_v1.18.77.md`) and those two files only.
- **The cloud VM was not moved onto the tag.** It runs `main` at `4c4694367` since 07:54 UTC
  (the same code, still reporting v1.18.76); moving it to `v1.18.77` changes only the version
  number and needs the owner's word.

**Before that: v1.18.76 released 2026-11-20** (tag on `46dbfa7ee`, run by the assistant; the
owner: "do all three ... They would then ship in the next release. A v1.18.76 release with PRs
442 to 445. and also Update the cloud VM, which still runs v1.18.74"). It carries PRs 442 to 446,
under "In v1.18.76" below: **the Android app keeps its sign-in** (it lost it on every restart and
every 30 minutes) **and signs in from the phone's password manager**, 230 endpoints that never
wait are plain `def` (todo 52 stage 2), failures answered with their real status instead of 200,
rate limits on 51 write endpoints that had none, SQLite foreign keys where the data allows. **No
database change** (the shared database stays at `e2b7c9d4a1f6`).

- **Before the tag:** `RELEASE_READY` (no `-TagRelease`): exit 0, backend 1,991 passed, 43
  skipped, 0 failed, the frontend suite passed. `DOCKER_BUILD_CHECK.ps1 -Version 1.18.76` on
  `46dbfa7ee` (the commit with the hand-written notes): the image builds for amd64 and arm64
  (5.7 min); CI/CD and E2E green on the same commit; the tag's release, installer and APK
  workflows succeeded.
- **Verified on the published assets:** `SMS_Installer_1.18.76.exe` 87,450,992 bytes, SHA-256
  `e29a5aef…36e3` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped, file version v1.18.76, not the local build (90,216,592 bytes);
  `SMS_Android_1.18.76.apk` 4,636,097 bytes, SHA-256 `a9708c40…97ad` = GitHub's digest,
  `versionCode 118076`, signer `686fb6ed…d2ea` as before; its web bundle carries the app's
  session header and its code the `SavedLoginPlugin`. The release has the hand-written text and
  those two files only.
- **The cloud VM runs v1.18.76** (2026-11-20, 03:20 to 03:23 UTC, over SSH, on the same word):
  `git checkout v1.18.76`, `docker compose up -d --build` (106 s), healthy after 127 s;
  `/health` v1.18.76 with the database connected, on the VM and through the tailnet; no ERROR
  line, no traceback (one WARNING, the standing CSRF notice); the five backups and the key on
  the volume; the student list answers 401 without a sign-in; a preflight from
  `https://localhost` with the app's header is allowed, a renewal without a token answers 401.
  No backup was forced first (no database change; a forced one moves the daily hour, which is
  15:19 UTC again). **Since 07:54 UTC the same day the VM runs `main` at `4c4694367`** (PR 447,
  the `/health` fix, unreleased; it still reports v1.18.76): numbers under "On `main` since
  v1.18.76".
- **On the owner's phone** (Galaxy A55, the published APK installed over Wi-Fi debugging with
  `adb install -r`, updated in place, owner's go-ahead): signed in once, then the app closed
  and reopened from the PC: **still on the Dashboard**, and the cloud server's log shows
  `POST /auth/refresh` 200 at that moment (v1.18.75 never sent one). The sign-in itself went
  through the new sheet: the phone's log shows Android's `CredentialSelectorActivity` for
  `cy.mieek.sms`, Samsung Pass's Credential Manager service answering, the owner's fingerprint,
  the entry selected. The owner's words: "It was already saved since an older try, so I just tap
  fingerprint". **Not seen:** the offer to save a password not yet saved (the owner's was saved
  already). The phone also has a Samsung "Dual App" copy of SMS (Android user 95) that was never
  set up; it shares the code, not the settings.

**Before that: v1.18.75 released 2026-11-19** (tag on `92201ca8e`, run by the assistant; the
owner, after the list of what waited: "create a suitable plan order to accomplish all pending
tasks and suggested, and continue"; step 2 of the order of work in "Next todos"). It carries
PRs 437 to 441 only, under "In v1.18.75" below: a message names its sender and "Specific
users" is a list of names, the in-app setting of an account is honoured, search finds a letter
typed with a separate accent mark, two search endpoints that could never answer are gone, the
installer's pages for both editions and languages, the Docker cleanup no longer leaves SMS
down, and the Updates tab of the Control Panel works in the Docker edition. **No database
change.** The cloud VM was not updated (it runs v1.18.74; that needs the owner's word).

- **Before the tag:** the smoke test of what the release changes (23 checks through the API on
  scratch servers from source): v1.18.74 failed 7, exactly those changes (one: a sender name
  written into the body of a message was kept, so a message could be signed by anyone); the
  candidate passed 23 of 23. `RELEASE_READY` (no `-TagRelease`): exit 0, 1,964 passed and 0
  failed. `DOCKER_BUILD_CHECK.ps1 -Version 1.18.75` on `92201ca8e` (the commit with the
  hand-written notes): success, amd64 and arm64; CI/CD and E2E green on the same commit; the
  tag's release, installer and APK workflows succeeded.
- **Verified on the published assets:** `SMS_Installer_1.18.75.exe` 87,449,640 bytes, SHA-256
  `bbdc1deb…a3bf` = GitHub's digest, Authenticode Valid, CN=AUT MIEEK, thumbprint
  `2693C1B1…075D`, timestamped, file version v1.18.75, not the local build (90,225,888 bytes);
  `SMS_Android_1.18.75.apk` 4,201,246 bytes, SHA-256 `ff560944…d22e`, `versionCode 118075`,
  signer `686fb6ed…d2ea` as before (phones upgrade in place). The release carries the
  hand-written text and those two files only. **Not done:** the installer was not installed,
  the APK not run on a device.

**Before that: v1.18.74 released 2026-11-19** (tag on `fdaa0233a`, run by the assistant; the
owner, after the list of what waited: "after getting finished with the tasks pending, you
should proceed without stop until finish all suggested actions as of these you listed", a
list that begins with "Release v1.18.74 and the cloud VM update"). It carries PRs 419 to 436
and ships what is under "In v1.18.74" below: two roles (Administrator, Teacher) and "No role"
for every other account, four repairs of access an account kept or got, attendance marks that
are no longer lost on a slow connection and a *Clear* that clears, the Weight of a grade, the
session file and the imports for teachers, the audit log with its authors, the Import/Export
panel, the installer's database choice, and the documents read against the application.
**Three database changes, made by the first start** (`5189ab647b5a`, `9c41f7e2a6d3`,
`e2b7c9d4a1f6`): rows of roles and permissions only; the records of students, courses, grades
and attendance are not touched. The open work is listed at the start of "Next todos".

**The Docker build check.** `RELEASE_READY` started a build-only run for the release commit
`b8dd61be8` (run 44451488890: amd64 and arm64, passed, nothing published). The tag was to go
on the commit with the hand-written notes, so `DOCKER_BUILD_CHECK.ps1 -Version 1.18.74` was
run on that commit, `fdaa0233a`: it dispatched run 44453971966, waited 6.8 minutes and ended
with exit code 0. The tag was made after that, and after CI/CD (the backend job 1,928 passed
with 55 skipped, the frontend job 2,135, its E2E job 77) and E2E (77 passed, none flaky, none
skipped) were green on the same commit.

**Before the tag:** the smoke test and the `RELEASE_READY` run are the first entry under "In
v1.18.74". In short: the released v1.18.73 was run first as the "before" (eleven of the
checks fail there, the things this release changes); then the server from source on
PostgreSQL 14.25 upgraded from the database v1.18.73 had made, a first start on SQLite, and
the packaged SMS Lite upgraded with its data, each as an administrator and as a teacher (45 to
48 checks through the API, the packaged-edition check, ten pages in a browser). `RELEASE_READY`
(no `-TagRelease`): 66.8 minutes, exit 0, every gate passed, 62/62 batches with 1,940 passed,
43 gated skips and 0 failed. **Not done: the Docker image was not built or run on this PC**
(its build took the PC's free memory down to 722 MB and the memory watch stopped it; CI builds
it, and the cloud VM built and runs it, below). The installer was not installed, and the
Android app was not run on a device.

**Verified on the published assets:** `SMS_Installer_1.18.74.exe` 87,443,520 bytes, SHA-256
`668215e6…57b320` = GitHub's digest, Authenticode Valid, signer CN=AUT MIEEK, thumbprint
`2693C1B1…075D`, timestamped, file version v1.18.74, and not the file that was built on this
PC (that one has 90,207,816 bytes); `SMS_Android_1.18.74.apk` 4,200,886 bytes, SHA-256
`68525d36…c33c3a` = GitHub's digest, `versionName 1.18.74` / `versionCode 118074`, target SDK
36, signed with the same certificate as v1.18.73 (SHA-256 `686fb6ed…d2ea`, so phones upgrade
in place); three of the new texts are in its bundle (the question of *Clear*, "Εκκαθάριση",
the import wizard's "Nothing is stored yet"). The release on GitHub carries the hand-written
text and those two files only. The release, installer and APK workflows on the tag succeeded.

**The cloud VM runs v1.18.74** (updated 2026-11-19, 04:11 to 04:14 UTC, by the assistant over
SSH, on the same go-ahead). Before: `main` at `38d1111b3` (v1.18.72 with #409), healthy. In
order:

- a read-only record of the shared database's roles, grants and permission list and of the
  counts of its records (taken inside the container; ids, role words and keys only);
- a fresh backup, made on the VM by the application's own function
  (`auto_backup_20261119_041110.enc`, 575,786 bytes): it stays on the VM beside those of 16 to
  18 November, and it was not copied or opened;
- `git checkout v1.18.74` and `docker compose up -d --build`: the image was built in 109
  seconds, and the container was healthy 134 seconds after the build began;
- the container's first start ran the three migrations on the shared database (PostgreSQL
  14.18), in order, from `a7d4e9c2b5f8` to `e2b7c9d4a1f6`.

After: `/health` reports v1.18.74 with the database connected, on the VM and through the
tailnet address; the list of students and the audit log answer 401 without a sign-in; the
log has no ERROR line, no traceback and no skipped router (one WARNING, the standing notice
that CSRF protection is off); the four backups and the key are on the volume. **On the shared
database:** the roles are admin and teacher (viewer and guest are gone with their 18 grants;
no account held either); 44 permissions (eight removed, thirteen added); 51 grants (admin
25, teacher 26, with `sessions:manage` and the import permissions); **both accounts are
administrators and neither was changed**; the counts of accounts, students, courses,
enrolments, grades, attendance rows and audit entries are what they were (2, 81, 55, 84, 34,
1,042, 555). The record of before and after, with the way back, is
`backups\pre_v1.18.74_migration_rows_2026-11-19.json` in the main tree (ignored by git).

Two things the update brought to light, neither changed:

- **The hour of the daily backup moved.** The backup made before the update counts as the
  day's, and the next automatic one comes 24 hours after the newest: at about 04:11 UTC
  (06:11 in Cyprus) from now on, instead of 15:19 UTC (17:19). What is entered during a day
  is in a backup the next morning instead of the same afternoon. An automatic backup forced
  at the wanted hour moves it back (one command on the VM, on the owner's word).
- **On the shared database the role admin holds two rows fewer than on a new database**
  (`reports:export` and `reports:generate`; it held neither before the update). Its wildcard
  opens both, so nothing is refused: only the list of what the role holds, in the Permissions
  Catalog, is two lines shorter than on a new installation.

The status records of v1.18.73 back to v1.18.67, and the release record of v1.18.66, are in part 4 of [`UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md`](./UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md), word for
word (moved 2026-11-20, todo 57).

### In v1.18.92

- **Dependency updates of 30 December** (merged by themselves): `tar` 8.2.1 → 8.2.3 in the web
  interface (#617), `minimatch` 11.0.10 → 11.0.31 in the web interface (#619) and at the root
  (#618). The Android build check of #619's branch failed because Maven Central answered "429 Too
  Many Requests"; it passed on `main` (`bdd22c658`) 16 minutes later.
- **The second copy of `minimatch`** (30 December): `glob` kept its own at 11.0.23, below the
  fixed 11.0.25 of GHSA-p9q2-3w37-w9wr (Dependabot alert 351; a build tool, nothing shipped).
  `npm update` leaves such a copy, so its entry was taken out of the web interface's lock file:
  `glob` now uses the 11.0.31 above it. `npm ci`, `npm ls` and `npm audit` (no findings) and a
  production build (88 files for offline use, as before) on the new lock file.

### In v1.18.91

- **Todo 97: the analytics PDF's categories table stays on the page** (29 December). The student
  column took 2.2 inches and each category at least 0.6, with 10 inches between the margins: 14
  categories passed them, 16 left the page, and a 0.6-inch column broke a heading such as
  "Homework" in the middle of the word. Each column now holds the longest word of its heading,
  and the columns that do not fit go into further tables that start with the students again. New
  tests in `test_pdf_export_layout.py` (3 to 40 categories, English and Greek), which fail on
  the old code from 13 categories on; a Greek page with 16 categories was looked at.
- **Todo 98: the Android app's heartbeat follows the server address** (29 December). The hook
  worked out its address once, and the app saves or changes its server's address without
  reloading, so the beats stayed on the old one. Seen on the emulator (Android 16) against the
  packaged SMS Lite: after first setup the app of v1.18.90 sent its 13 beats in 130 s to its own
  `https://localhost`, and Lite stopped with the app still on its sign-in page; with the fix all
  13 went to the server and Lite stayed up. The address is now worked out at every beat, and a
  404 stops the beats to that address only.

### In v1.18.90

**2026-12-28: the PDF exports put everything on the page** (the owner: "fix the PDF faults and
include them in v1.18.90"). The v1.18.90 smoke test's PDFs were opened and looked at, and the
faults below are in v1.18.89 too; no earlier smoke test had looked at a page. Backend only, no
database change.

- **Grades and daily performance** were wider than the page: the outer columns were cut off and
  words broke. A table now takes the first layout that holds every word: portrait, landscape,
  landscape in 8 pt. Column widths never add up to more than the page.
- **Analytics report:** three summary labels were white on white, and Greek "Μαθήματα" and
  "Αργοπορίες" broke in the students table's headings.
- **A count of 0** was drawn as an empty cell.
- **Typed text was read as markup.** `a<b` in a note or a course name failed the whole export
  (HTTP 500), `<late>` vanished and `R&D` printed as `R&D;`. Escaped in the table exports, the
  student report, course analytics, the analytics report, the generated student report and the
  custom report's name.
- **A long note failed the export** (`LayoutError`; a daily performance note of 600 characters was
  enough, and notes have no length limit): a table row cannot break between pages. ReportLab's
  `splitInRow` draws pages of repeated headings when the table repeats its heading row (seen on the
  rendered pages; the first tests passed on it), so `services/pdf_tables.py` cuts a tall row into
  several rows. Used by the table exports, the generated student report (whose course notes also
  ran off the page as one line), the custom report and the background export.
- **Custom report:** one long value squeezed the other columns to a letter's width.

`test_pdf_export_layout.py` reads the drawn PDF (positions, colours, text per page). **Not
changed, read in the code and not tried:** the analytics report's categories table would pass the
page's edge with more than 13 categories.

**2026-12-28: a running `ruff server` no longer stops the dependency step** (todo 96; release
tooling and tests only, nothing ships; the owner: "fix the locked ruff.exe todo"). Reproduced
first with real `pip` on a scratch venv: `WinError 5` when the venv is on D: and `%TEMP%` on C:,
because pip then copies and deletes the old `ruff.exe`, and Windows does not delete a running
program. `Install-BackendDependencies` now renames the file aside before the install when the
installed `ruff` is not the pinned one, puts it back if `pip` wrote no new one, repairs a run
that was killed in between, and removes old copies once nothing runs them; the editor's server
is left running. `test_gate_replaces_running_ruff.py` (5 tests; three fail on the old script,
and each of the other two fails when the part it guards is broken) runs the script's own
functions against a really running `ruff.exe`, with a stand-in `pip`. With real `pip` on the
same scratch venv: the old script failed, the new one installed the new version and the old
one went on running.

**2026-12-28: the week's Dependabot updates, all merged** (dependencies only; no database
change, and none of the packages changes its major version; the owner: "yes, do all of that",
to the proposal to merge the two open pull requests and record them).

- **#604 to #607** (Babel patches in the web interface's lock file, `b59972975`, `94eb1af49`,
  `6f2fbd364`, `aff0d3b44`) merged by themselves in the morning.
- **#602** (pip, `882f59e6f`): FastAPI 0.168.4, Starlette 1.11.2, psycopg 3.3.11, reportlab
  5.2.0, APScheduler 3.11.4. All checks passed, the dependency audit among them, and so did
  `test_audit_ignores.py`: reportlab 5.2.0 does not call `ImageMath` (todo 95).
- **#603** (npm, 57 updates, `84e6e1e64`): Capacitor 9.2.1, axios 1.23.0, Vite 8.4.6,
  typescript-eslint 8.77.0 among them. Its one red check, `Security Scan (Backend)`, was not the
  update's doing: the TLS handshake with the audit service timed out and left an empty JSON
  file, which the next step could not read. A re-run of that job passed.
- With #604 to #607, the web interface's lock file has 64 package versions changed since
  v1.18.89.
- `main`'s CI/CD, E2E and Android build passed on `84e6e1e64`.

### In v1.18.89

Released 2026-12-22 (the top of this plan). Everything below came in after v1.18.88's tag; the
entries are newest first.

**2026-12-22 (#600): the weekly dependency audit ignores one advisory, on purpose** (todo 95;
CI and tests only, nothing ships; the owner: "continue", to the proposal to ignore it; merged
as `769967351`, its tree equal to the gated one).
GHSA-rr9w-vmjp-9cg9 (CVE-2026-137940: Pillow's `ImageMath` divide or modulo of `INT32_MIN` by
`-1` raises a hardware exception; medium) was published on 22 December at 00:26 UTC against
Pillow `<= 13.0.0`, the latest release, so **no fixed version exists**. It turned `Backend Dependency Audit` red: on
#591 (which touches `requirements-dev.txt`, one of its triggers; merged over it, because the same
audit fails on `main` with no change of mine, run 51021047365), and on Dependabot's pip pull
requests #593 and #594. GitHub raised no Dependabot alert. Pillow comes only through `reportlab`
5.1.3 (the PDF reports), so unlike orjson (#558) it cannot be dropped, and it cannot be reached
either: no Python file of ours touches `ImageMath`, `reportlab` uses only `PIL.Image` and
`ImageChops`, and no other installed package calls it. `backend-deps.yml` now runs `pip-audit
… --ignore-vuln GHSA-rr9w-vmjp-9cg9` (tried with pip-audit 2.10.1 on Pillow 13.0.0: one finding
becomes none, and the venv's other findings are still reported). `test_audit_ignores.py` (4
tests; two fail on the old workflow, and a planted `ImageMath` use fails a third) pins the ignore
list to this one id and fails if our code or `reportlab` ever calls `ImageMath`: a `reportlab`
update that does comes as Dependabot's own pull request, red, and reopens the question.

- **#591 merged** (`64c037d74`; its tree equals the gated one). `main`'s workflows on it all
  passed, Dependabot's update jobs too, so GitHub accepts the new `exclude-patterns` key.
- **The Dependabot batch of 22 December** (#592 to #599), all merged: the Babel patches #596 to
  #599, #592 (`create-github-app-token` 3.5.0, `57991c63f`), #595 (npm, 23 updates,
  `2e55ef048`), #593 (pip: `starlette` 1.11.1, `python-multipart` 0.0.37, `protobuf` 7.37.1,
  `2917e27df`) and #594 (`pypdf` 7.4.2, `66adde89c`). #593 and #594 were red on the Pillow audit
  alone; once #600 was in, a re-run kept the old merge ref and stayed red, so each got
  `PUT /pulls/N/update-branch` and went green. No `mypy` pull request came: 2.5.0 is current.
  `main`'s workflows on `66adde89c` all passed.

**2026-12-22 (#591): mypy's configuration says what it does, and `mypy` is pinned** (todo 94;
tests, CI and configuration only, nothing ships). `config/mypy.ini` lost its eight per-module
sections: mypy names every checked file `src.backend.…`, so none of the `backend.…` sections
applied. Shown by planting an `assignment` error and a `list-item` error in each of `main`,
`error_handlers`, `admin_routes`, `routers_exports` and `report_exporters` (whose section had
`disable_error_code = list-item`): with the sections in place mypy reported all ten, with them
gone the same ten (line for line), and the clean tree passes both ways (216 files). Migrations
and tests stay out by `exclude`, as before. `requirements-dev.txt` now has `mypy==2.5.0` (it was
`>=2.5.0`; `ruff` is exact too). `commit-ready-smoke.yml` installs an unpinned `mypy` first and
`requirements-dev.txt` after, so pip puts it back to the pin there as well. `dependabot.yml`
takes `mypy` out of the `pip-minor-patch` group (`exclude-patterns`, a key of Dependabot's
published schema, which says it then raises single pull requests for it): a new release comes as
a pull request of its own and fails by itself, instead of holding back the week's other
updates. `test_mypy_config.py` (4 tests, three of them fail on the old files) refuses a
per-module section not written `src.backend.…`, checks that `exclude` still keeps migrations and
tests out, and checks the pin and the exclusion.

- **#590 merged** (`ee1a1529e`; its tree equals the gated one; no check failed).

**2026-12-22 (#590): the Android app's offline cache installs** (todo 93; no decision needed).
Capacitor's local server answers `/favicon.ico` with an empty response on purpose, so the service
worker's precache list, which named the file, failed its install in the app
("bad-precaching-response") and the app never had its offline cache. `vite.config.ts` now takes
its two lists from the new `src/frontend/pwaPrecache.ts`, which leaves `favicon.ico` out of the
named assets and, through `globIgnores`, out of the glob; `favicon.svg` and the other icons stay.
It is the same for every build, because **the Android release is built with a plain
`npm run build`** (`release-android-apk.yml`, `android-build.yml`), not `--mode android`: a
fix keyed on that mode would never have reached the APK. The browser still fetches the `.ico` for
its tab icon. `pwaPrecache.test.ts` (4 tests; the one reading `vite.config.ts` fails on the old
config) also fails if either workflow moves to an Android mode, whose base path (`./`) has not
been tried on a device.

- **Checked on the emulator** (`sms_smoke_36`, API 36; debug builds of the release workflow's own
  steps, `npm run build` then `cap sync`, with WebView debugging switched on in the local copy
  only; the page asked through the DevTools protocol over `adb forward`): the old config leaves
  no service worker registered, none controlling the page and 13 orphaned cache entries; with the
  fix the worker is `activated`, controls the page, and 82 entries are precached. The APK's
  `sw.js` no longer names `favicon.ico`; the file itself stays in the APK. **Then on the owner's
  phone** (Galaxy A55, Android 17, over Wi-Fi debugging, the same two builds): the same result,
  no worker and 13 stray entries before, an activated worker controlling the page and 82
  entries after; the debug copy was uninstalled again. It reaches users with the next APK,
  since the web bundle is inside it.
- **#589 merged** (`7e31fecd0`; its tree equals the gated one): the plan caught up to 22
  December and todo 94 was opened.

**2026-12-21 (#588): the Android app moves to Capacitor 9** (todo 92; the owner: "start Todo 92:
installing Node 24 and SDK 37 on this PC, plus a phone test"). **Phones on Android 7 (API 24 and
25) can no longer install the app** (minimum API 26); target and compile SDK 37 (Android 17).

- **Development PC:** Node 24.24.0 is the default (`nvm use 24.24.0`; 22.23.4 stays installed,
  `nvm use 22.23.4` goes back). Android SDK platform `android-37.0` and build-tools 37.0.0
  installed with the new `android sdk` command (`sdkmanager` is deprecated).
- **Packages:** the eight `@capacitor/*` packages to 9 (core, android, cli 9.2.0; app, network,
  preferences, share 9.0.3; filesystem 9.0.0). Replaces Dependabot's #579 (core alone).
  `@capacitor/cli` moves to `devDependencies`, as Capacitor's docs install it: it is a build
  tool, and through `native-run` and `xcode` (iOS only) it pulls `plist` 3.1.1, which has a
  high advisory (GHSA-rwwr-mcmf-whxp, fixed only in 5.0.1, which the CLI's `^3.1.0` does not
  allow). The CI scan audits production dependencies only, with npm 11 since Node 24, and
  failed on it. Every install that builds the app (CI, Dockerfiles, installer workflow)
  installs development dependencies too.
- **Android project** (by hand: `npx cap migrate` refuses a monorepo): `variables.gradle` to the
  guide's values (`androidxCredentialsVersion` 1.5.0 kept for `SavedLoginPlugin`); the Cordova
  module out of `settings.gradle`, `app/build.gradle` and the generated
  `capacitor.build.gradle` (no Cordova plugin is used); `targetSdkVersion` out of
  `app/build.gradle` (AGP 9 takes it from compileSdk); `variables.gradle` values read with
  `def`, properties set with `=` (both deprecated in Gradle 9, errors in 10; `versionCode` and
  `versionName` keep their old form because `VERIFY_VERSION.ps1` rewrites them by pattern);
  the last three AGP 8 flags out of `gradle.properties`; Gradle wrapper 9.8.2 (the jar matches
  Gradle's published SHA-256 for 9.8.2). New: the debug build is `cy.mieek.sms.debug`, so a
  test build installs next to the released app.
- **System bars:** Capacitor 9's default `insetsHandling` is `native` instead of `css`. Read in
  its source: without `viewport-fit=cover` both modes pad the window the same way and differ
  only in the `--safe-area-inset-*` CSS variables, which no page uses. No setting needed.
- **CI:** Node 24 in `ci-cd-pipeline.yml`, `release-android-apk.yml` and
  `release-installer-with-sha.yml` (the Dockerfiles stay on Node 22: they only build the web
  bundle, and `engine-strict` is not set). New `android-build.yml` builds the debug APK on
  every pull request and push to `main` that touches the Android project, the frontend's
  packages or `capacitor.config.ts` (it is not a required check). `release-android-apk.yml`
  installs platform and build-tools 37 explicitly.
- **Checked:** `assembleDebug` and `assembleRelease` (R8, now with strict keep rules) from a
  clean build; the APKs say min SDK 26, target 37. Emulator (API 36): start, connection page,
  bar colours, a field with the keyboard open (the Login button stays above it). The owner's
  phone (Galaxy A55, Android 17, over Wi-Fi ADB): the debug copy next to the real app, signed
  in to the cloud VM, pages opened, light and dark appearance (both bar strips follow the page,
  with matching icons; no content under the bars), no crash and no app error in the log. Found
  there: todo 93
  (the offline cache, the same with Capacitor 8).

**2026-12-21 (#584): the week's Dependabot batch could not pass CI, and `main` was red** (tests
and build only, plus the OpenTelemetry pins). Every pip and npm pull request of the batch (#571
to #576, #579) failed, and so did `main`'s CI/CD on `8078b4dea` (Backend Linting): the floor
`mypy>=2.4.1` already installs 2.5.0 in CI. mypy 2.5.0 finds one error: `rows_data` in
`export_attendance_analytics_pdf` was inferred as `list[object]`, so it is now annotated
`list[list[Any]]`. OpenTelemetry was split over three pull requests again (#571, #572, #575):
1.46.2 next to 0.67b1 is "ResolutionImpossible", so all five packages move together here (API,
SDK and exporter 1.46.2; instrumentation and semantic conventions 0.67b2). `dependabot.yml`
now groups `opentelemetry-*` (pip) and the `@capacitor/*` major updates (npm; #579 moved
`@capacitor/core` to 9 alone, which the other Capacitor packages' peer ranges refuse).
`config/mypy.ini` is unchanged: the first version of this PR renamed `[mypy-backend.routers.*]`
to `src.backend.routers.*`, which would have stopped type-checking every router, and added
an `arg-type` ignore for `grade_sheet_export`. mypy 2.5.0 passed on `src/backend` without
either. The `backend.*` sections there match nothing, because mypy runs on `src/backend`
from the repository root; that predates this PR and is left as it is.

- **The batch after #584** (`@dependabot rebase` on each): #572 and #575 closed as up to date;
  #571 and #576 were replaced by #585 (the pip group without OpenTelemetry: `fastapi` 0.168.3,
  `uvicorn` 0.58.0, `python-multipart` 0.0.36, `prometheus-client` 0.27.0, `redis` 8.2.1,
  `ruff` 0.17.8, `virtualenv` 21.19.0) and #586 (the npm group, 112 minor and patch updates).
  Merged, all checks green: #573 (`pypdf` 7.4.1, tests only), #586, #585 and #574 (`mypy`
  2.5.0). `main`'s CI/CD green again on `b6d5eccb7`.
- **Merged earlier that morning, before #584** (Dependabot's npm patch updates, build only):
  #577, #578, #580, #581 and #582 (`@babel/plugin-transform-*`: sticky-regex 7.29.17,
  async-generator-functions 7.29.18, private-methods 7.29.17, explicit-resource-management
  7.29.17, for-of 7.29.17) and #583 (`semver` 7.8.6).
- **#579 (`@capacitor/core` 9) stayed open for todo 92:** it was closed that evening and
  replaced by #588 (the entry above).

**2026-12-14 (#570): the cloud VM keeps itself above Oracle's idle threshold** (nothing ships;
the VM only). The free trial ended on 13 December. A read-only check found the VM at about
1 % CPU and 18 % memory, under the 20 % at which Oracle can reclaim an idle Always Free
instance. On the owner's word, `sms-keepalive.service` (in `infra/docker/cloud/keepalive/`,
installed by hand) now holds the CPU at 30 % in the idle scheduling class. The VM's app
answered `/health/live` in 5 ms with it running. The how-to is in
`docs/deployment/CLOUD_HOST_ORACLE.md`, under "Standing chore: idle reclamation". Merged as
`17c6ba7dc`; CI green (both COMMIT_READY jobs, backend and frontend tests, CodeQL).

**2026-12-14 (#569): `test_lite_port.py` no longer fails on a port Windows has just refused**
(todo 91; tests only, nothing ships). The tests that start other programs on a port now take it
through `_holders`: when a holder ends before it prints its PID (its bind was refused), all of
them move to another number, up to 5 tries. `_child` no longer asks psutil about a child that
has already ended. `test_the_holders_move_to_another_port_when_windows_refuses_one` offers the
holders a port this test holds, then a free one; the old helper, given the same port, failed
with `NoSuchProcess`, as in `RELEASE_READY`.

**2026-12-14: the week's dependency updates** (#561, #562, #564 to #568).

- **Server** (`requirements.txt`): `fastapi` 0.167.0, `uvicorn` 0.56.0, `psycopg` 3.3.10,
  `protobuf` 7.37.0 and `virtualenv` 21.17.3 (#561).
- **Pages:** patches of the Radix, TanStack, `react-hook-form` and `lucide-react` packages in
  the frontend's npm group (#568, 108 updates; it replaced #563), and `framer-motion` 15.0.2
  (#567, a major version, read before the merge: the pages animate only `motion.div` and
  `motion.li` with `AnimatePresence`, no layout, drag or SVG animation).
- **Tests and build only:** `ruff`, `pypdf` 7.3.1 (#562), `vite` 8.4.2, `@playwright/test`
  1.66.0 and three Babel patches that merged by themselves (#564 to #566).
- **Checked after the merges:** on the development PC, after `npm install` and the pip
  requirements, the type check, 341 tests in the 20 frontend test files of the animated views
  and their neighbours, and `test_lite_port.py` passed; `main`'s CI/CD and E2E are green on
  `2fa15f6bb`.

### In v1.18.88

**2026-12-14 (#560): `POST /control/api/operations/exit-all` removed** (todo 90; the owner: "remove
exit-all, then release v1.18.88"). It failed in every edition: it imported `control_stop_all`
from `main`, which has none (the function is in `routers/control/frontend_dev.py` and takes a
`request` the call never passed), so it answered 200 with `success: false`. No page called it
and no test covered it. Gone with it: two imports nothing else in `housekeeping.py` used, and
its row in `docs/admin/PERMISSION_MATRIX.md`. `test_exit_all_endpoint_is_gone` asks for it as an
administrator and expects 404; on the old code it got 200.

**2026-12-14 (#559): SMS Lite comes back after its own Update, and Setup starts it without
administrator rights** (found by the guided test of todos 65 and 68 that night; the owner: "go
for todos 58, 65 and 68", then "Local test build, now"). Both are installer-side changes for an
installed SMS Lite; nothing changes for Docker or the cloud VM.

- **The restart helper never ran.** PR 460 (todo 68) starts SMS Lite again after its Update
  through a hidden Windows PowerShell, a child of SMS Lite. `_run_hidden_powershell` started it
  with `DETACHED_PROCESS`, and Windows PowerShell started without any console exits at once
  with code 0 and runs nothing: the published v1.18.86, updated from its page to v1.18.87, wrote
  no `lite-restart.log` and stayed closed. Reproduced outside SMS Lite: with `DETACHED_PROCESS`
  nothing ran, with or without `-WindowStyle Hidden`; with `CREATE_NO_WINDOW` the script ran,
  also after its parent ended with `os._exit` as SMS Lite does. Now `CREATE_NO_WINDOW`.
  `test_lite_restart_helper_runs_on_windows` ran the script its own way; it now starts it
  through `_run_hidden_powershell`, and fails on the old code (no log written).
- **Setup's "launch" ran SMS Lite as administrator.** The `[Run]` entry behind the last page's
  "launch" box had `runascurrentuser` (Setup's own rights): the v1.18.86 SMS Lite it started was
  elevated and created `_internal\backend\exports` under Program Files within seconds. Now
  `runasoriginaluser`, as the Update's restart entry already had. The Docker edition's entry
  (SMS Manager, which needs administrator rights to run `DOCKER.ps1`) is unchanged.
- **Seen working in a packaged SMS Lite:** an installer built from this branch on the
  development PC (test only: labelled v1.18.86 so that the published v1.18.87 is offered,
  deleted afterwards). The SMS Lite that Setup started ran without administrator rights. Its
  Update to the published v1.18.87: the helper logged "waiting for SMS Lite", "waiting for the
  installer" and "starting", 10 seconds after the installer began, and the SMS Lite it started
  ran without administrator rights, `/health` v1.18.87. Releases up to v1.18.87 keep the old
  behaviour: after their Update the user starts SMS Lite again.
- **Also found, not changed:** `POST /control/api/operations/exit-all` fails in every edition
  (todo 90, the owner's call).

**2026-12-13 (#558): the unused `orjson` pin is gone from `requirements-dev.txt`** (found by the
pre-flight of 13 December; the owner: "do all recommended"). The scheduled "Backend Dependency
Audit" on `main` failed at 00:19 UTC on four advisories of 8 to 10 December against `orjson`
3.13.0 (GHSA-x24x-6cph-g679, GHSA-8w9h-qcf8-jg86, GHSA-xx49-6mph-j9xm, GHSA-gxwc-9pfr-x84p:
memory faults in the compact serializer and in `orjson.loads()`). No release fixes them: 3.13.0
of 7 October is still the newest, so Dependabot raised no alert and no update can clear it.

- **Nothing uses `orjson`:** no import under `src/`; no installed package requires it (only
  mypy's optional `faster-cache` extra, which is not installed); the Docker image and the
  installer never install `requirements-dev.txt`. So the line goes, instead of ignoring the
  four IDs in the audit. If something needs `orjson` later, take a release that fixes them.
- **Checked:** the gate venv (`D:\tmp\sms-gate-venv`) without `orjson`: `pip check` finds no
  broken requirement, and `pip-audit -r requirements.txt -r requirements-dev.txt` reports no
  known vulnerability. The gate below ran on that venv.

**2026-12-09 (#556, `eaf135316`): `filelock` 4.3.3 and the five OpenTelemetry pins moved together** (found by a
review of what is on `main` since v1.18.87; no decision needed). Two faults kept every pip pull
request of 7 December red (#543 to #547), none of them caused by its own change:

- **`pip-audit` fails on `main` itself since 6 December:** 30 advisories published that day
  against `filelock` 4.2.4 (GHSA-v72p-9mx4-gh3c and 29 others; one fixed in 4.2.12, all in 4.3.0).
  The scheduled "Backend Dependency Audit" of 6 December on `main` failed on it, and so did
  the `audit` job of every pip pull request. `requirements.txt` pins `filelock==4.3.3` (out
  since 4 December; 4.4.0 and 4.4.1 came out on 9 December, hours before) and
  `requirements-dev.txt` raises its floor to `>=4.3.0`.
- **The OpenTelemetry packages came in three pull requests that cannot install alone:** the
  group #543 moves `opentelemetry-api`, `-sdk` and `-exporter-otlp` to 1.45.3, #545 moves
  `opentelemetry-instrumentation-fastapi` and #547 `opentelemetry-semantic-conventions` to
  0.66b3. `opentelemetry-sdk` 1.45.3 requires `opentelemetry-semantic-conventions==0.66b3`,
  which requires `opentelemetry-api==1.45.3`, so pip refused each of the three ("ResolutionImpossible")
  in the lint, security and gate jobs. All five move here at once. Dependabot then closes #545
  and #547 as done, and recreates #543 without them.
- **Checked:** a fresh Python 3.13 venv installs `requirements.txt` + `requirements-dev.txt`,
  `pip check` finds no broken requirement, and `pip-audit -r requirements.txt` reports no
  known vulnerability.
- **Gate and CI:** `COMMIT_READY -Quick` in a clone, run on that fresh venv (the gate's
  `-PythonRepo` pointed at a folder whose `.venv` is a junction to it, so the tests ran on the
  new versions, not the main tree's): whole backend suite, 46 of 46 batches; 2,619 frontend
  tests; 11 of 11 lint checks. On the pull request every check passed, `audit` and `pip-audit`
  included (the Windows gate job 28 min 47 s). Merged 2026-12-09; `main`'s tree is the gated
  one. CI on `eaf135316`: backend 2,606 passed and 59 skipped (9 min 12 s), frontend 2,440
  tests in 184 files, E2E 77 passed.
- **Afterwards:** `@dependabot rebase` on #543 to #547. Dependabot closed #545 and #547 and
  replaced the group #543 with #557 (13 updates), which now carries the whole OpenTelemetry
  set itself (1.46.1 and 0.67b1); #544 and #546 were rebased. All three were green (42
  checks each) and merged by hand the same evening: #557 (`90d917b1b`), #544 (`2d0c461e5`,
  `cryptography` 51.0.1, a major: its changelog was read first; the app uses only AES-GCM,
  PBKDF2, HKDF and Fernet, which no 51.x change touches, and 51.0.1 fixes the two Fernet
  regressions of 51.0.0) and #546 (`02277feac`, `keras>=3.16.0`, dev only).
- **The npm group #555 (`6bab6280b`, 74 updates), merged by hand the same evening** (19:36
  local): `package.json` and `package-lock.json` of the frontend, nothing else (429 lines
  added, 440 removed). 15 of the 74 are direct: `@hookform/resolvers`, `@tanstack/react-virtual`,
  `axios` 1.22.0, `lucide-react`, `recharts` and `tailwind-merge` at run time; `vite` 8.4.1,
  `@playwright/test`, `@vitejs/plugin-react`, `postcss`, `sharp` and four more in development;
  the rest are in the lockfile only. All 46 checks that ran passed (13 skipped). E2E runs on a
  pull request only with `[full-test]` in its title or the `requires:e2e` label, and a
  Dependabot branch has neither, so the suite was dispatched by hand on the branch first
  (`gh workflow run e2e-tests.yml --ref <branch>`: 77 passed). **CI on `6bab6280b` (`main`):**
  CI/CD green in 19 min 21 s (22 jobs passed, 3 skipped); backend 2,606 passed and 59 skipped
  (10 min 36 s), frontend 2,440 tests in 184 files, E2E 77 passed (the job 5 min 7 s).
- **#542 is proven by the same batch:** on 7 December "Auto-approve Dependabot" ran on
  `pull_request` for every Dependabot pull request, with no "startup failure"; the six npm patch
  updates #549 to #554 were approved and merged by themselves (06:01 to 06:20 local), and
  "Require operator approval" ran on each.

**2026-12-04 (#542, `b6c2bd620`): the two workflows that GitHub stopped start again, on `pull_request`**
(found by the pre-flight; no decision needed). Since 2 December 2026 GitHub blocks the
`pull_request_target` event in public repositories unless an Actions policy allows it. The
repository's two workflows with that trigger ended as "startup failure", with no job at all,
on both pull requests opened since: #540 (3 December, 07:14 UTC) and #541 (22:09 UTC). On #539
(2 December, 13:14 UTC) both still ran; neither file had changed since November. **Evidence:**
the run page names the reason, "GitHub restricts `pull_request_target` on public repositories
by default. To allow the event trigger, configure an Actions policy." No check noticed: a run
without a job reports nothing to the pull request. **What stood still:** "Auto-approve
Dependabot" (`dependabot-auto.yml`: it approves Dependabot's minor and patch updates and lets
the patch ones merge by themselves once CI passes) and "Require operator approval for operator
scripts" (`operator-approval.yml`: it fails a pull request that changes `scripts/operator/`
until the pull request carries the `operator-approved` label). Dependabot opened no pull
request in those two days, so nothing was missed. **Fix:** both use `pull_request` now, as the
examples in GitHub's own Dependabot guide do. A run that Dependabot triggers on `pull_request`
gets a read-only token, which the job's `permissions` raise, and the Dependabot secrets
instead of the Actions ones; the merge App's two secrets have been in both stores since
October. **One difference, and what closes it:** with `pull_request` the workflow file is read
from the pull request and not from `main`. A Dependabot bump of an action that this workflow
uses would therefore start the new version with the merge App's key in reach before anyone
has merged it. The job now leaves out pull requests whose branch starts with
`dependabot/github_actions/`: a bump of GitHub Actions no longer gets the automatic approval
(it was merged by hand before and still is; the administrator's merge needs no approval). For
the operator check the same difference means that a pull request which changes
`operator-approval.yml` itself runs its own version; it was never a required check. From a
fork its comment is skipped (read-only token) and the check still fails. **Not taken:** an
Actions policy that allows `pull_request_target` again (Settings → Actions → Policies). It
switches off a protection that GitHub now sets by default: the owner's call. Tests
(`test_workflows_avoid_pull_request_target.py`, 13; four fail on the old files): no workflow
asks for the event, and a comment that names it does not count; the two workflows run on
`pull_request`; the Dependabot job raises its token, runs only for Dependabot's own pull
requests, not for a bump of GitHub Actions, and never fetches the pull request's code.
**Proven only at the next Dependabot pull request** (the weekly ones come on Mondays, the next
on 7 December): the approval, and for a patch update the merge by itself.

- **Merged 2026-12-04, 10:02 local** (squash; `main`'s tree is the gated one). `COMMIT_READY
  -Quick` on the commit, 09:17 to 09:35: 46 batches, 2,619 passed of 2,665, 0 failed; the
  frontend suite passed; free memory never under 12.9 GB. CI: 40 checks passed, 11 skipped;
  backend 2,606 passed and 59 skipped, the 13 new tests among them; E2E on the branch, started
  by hand: 77 passed.
- **Seen on #542 itself:** its `pull_request` run of "Require operator approval" ran and
  passed (nothing under `scripts/operator/` changed), and that of "Auto-approve Dependabot"
  was skipped, as on every pull request that is not Dependabot's. `main` still held the old
  files at that moment, so both also ended as "startup failure" once more, for the last time:
  the next pull request shows that no such run starts.

**2026-12-03 (#541, `bdbf9fc3f`): the backend tests start an ordinary `pwsh`, not the Microsoft Store edition**
(the owner: "fix issues with gates"). Six commit gates in a row were stopped as hung on the
development PC between 16:30 and 23:03; the plan record of the two v1.18.87 updates waited for
them. **Cause:** 19 test files start `pwsh`. In a shell that was started from the Store edition
of PowerShell (7.7.0, an alias in a `WindowsApps` folder) that edition's folder is first on
PATH, and every start of it goes through Windows' package activation. That activation blocked
for 4 to more than 25 minutes at a time, inside `CreateProcess`, where the timeout of
`subprocess.run` does not reach: a batch stood still with no CPU use and no child process.
**Evidence:** Windows logged AppModel-Runtime event 208 ("cannot create the process for package
Microsoft.PowerShell_7.7.0.0 ... [FinishPackageActivation]") at the second each of four gates
was stopped (18:15:26, 21:41:51, 22:16:44, 23:03:35); every batch that stood still holds tests
that start `pwsh`; other new Store `pwsh` processes hung in the same minutes, while a process
that was already running kept writing to the disk every 20 s. **Not the cause:** the tests (each
batch passes alone in seconds), memory, the disk; a restart of the PC changed nothing. **Fix:**
`conftest.py` puts the folder of a `pwsh` installed the ordinary way (the MSI,
`C:\Program Files\PowerShell\7`) first on PATH for the test run, when the Store's would
otherwise be found and the PC has an ordinary one (`tests/ordinary_pwsh.py`). Nothing changes
where only one edition exists, or in CI. The gate started through the MSI `pwsh` ran through at
once (46 batches, 2,599 passed of 2,645; the plan record `716d5940d`). Tests
(`test_ordinary_pwsh.py`, 7): the choice on a PATH built from stand-in folders (the Store's
found first gives way to an ordinary one; an ordinary one found first, the Store's as the only
one and no `pwsh` at all leave PATH alone; the other folders keep their order), and this test
run itself starts an ordinary `pwsh` (failed on the old `conftest.py` in a shell started from
the Store edition: "the tests would start the Store's pwsh"). Outside the repository, the
assistant's gate watchdog (`D:\tmp\sms-tools\gate-guarded.ps1`) starts the MSI `pwsh` as well.
**Left as it is:** the Store edition on the PC (the owner's choice), and the two `pwsh` starts
of the pre-commit hook.

- **Measured after the entry was written** (two probes side by side, 23:19 to 00:09, each
  starting one `pwsh` again and again; `D:\tmp\sms-tools\launch_probe.ps1`): the Store alias,
  1,952 starts, three of them blocked before `CreateProcess` returned (222.7 s from 23:48:27,
  14.4 s, and 861.5 s from 23:54:37); the MSI `pwsh`, 2,771 starts, the slowest 0.6 s. The
  stalls come in periods: none in the first 29 minutes after the PC's restart.
- **Merged 2026-12-04, 00:40 local** (squash; `main`'s tree is the gated one). `COMMIT_READY
  -Quick` on the commit, started through the MSI `pwsh`, ran from 23:46 to 00:08, through the
  two long stalls above: 46 batches, 2,606 passed of 2,652, the longest batch 125 s. CI: 37
  checks passed, 9 skipped; backend 2,593 passed and 59 skipped, the 7 new tests among them
  (on Linux too).
- **A second reason for stopped gates, not fixed: the development PC is short of memory.** The
  watchdog stopped two gates at its floor of 2,500 MB free (18:15 on 3 December, and 01:04 on
  4 December in backend batch 38, a gate that had started with 4.3 GB free). Measured at
  01:05, two hours after a restart and with no gate running: 29 of 32 GB in use; all programs'
  private memory 7.1 GB; kernel pools 4.7 GB; **the Claude desktop app's Cowork VM
  (`cowork-vm`, service `CoworkVMService`) holds 4,096 MB of physical memory** since 23:24:35
  (Hyper-V's own counter; Task Manager shows about 0.6 GB of it, under `vmmem`). The rest is
  shared and locked memory that no program accounts for. What to close before a gate is the
  owner's choice; the floor stays.
  **By 08:09 the idle PC had 1.6 GB available** (a seven-hour wait for 5.5 GB gave up).
  Measured then: about 12.5 GB in use that no program, kernel pool, file cache or VM accounts
  for. The hypervisor runs two partitions only (Windows and the Cowork VM); the VM's guest
  reports 3.5 GB of its 4 GB as unused; graphics memory is not it (35 MB shared). 600 starts
  of a short Python program moved the memory outside programs by 160 MB (an idle 45 s: 18 MB
  the other way): not proven to stay, and at that rate too little to explain it. Naming the
  holder needs an administrator's tool (RAMMap). A restart frees it (11 GB free after the last).
  **So does the owner's MSI clean-up** (4 December, 08:22: 6.6 GB came back at once, and the
  gate that started a minute later ran through, never under 4.2 GB free). The two gates of
  #542 the same morning started with 13.7 and 14.7 GB available and never went under 12.7 GB.
  A gate wants about 5.5 GB available at its start.

### In v1.18.87

**2026-12-03 (#540, `b2e6fee6d`): the Updates timeline on Docker no longer shows SMS Lite's installer lines** (found
by the owner during the test install's update to v1.18.86: "if download == 0, what is
installing?"; the owner: "hide them on Docker"). The timeline said "Installer: Pending" and
"Downloaded: 0" while it was installing. On Docker the host task downloads, checks and runs
the installer; the server's job keeps the starting values of those fields (and of the process
ID), which only SMS Lite fills, since it downloads and starts the installer itself. The three
lines are now left out on Docker; SMS Lite shows them as before. Tests
(`UpdatesPanel.modes.test.tsx`): a Docker update at 55 % shows the progress and none of the
three lines (failed on the old code: "Installer" was shown); an SMS Lite update still shows
all three.

### In v1.18.86

**2026-12-02: the Updates page asks again after a Docker update** (found by the owner's
screenshot of the test install's update to v1.18.85; the owner: "Fix it now"; #539,
`17b1786d9`). The page said
"Updated to 1.18.85" above a card that still showed Current Version v1.18.83 and the green Update
button: the check made before the update was never repeated, so it stayed until "Check for
Updates" was pressed (the "update available" mark in the browser too). When a Docker update is
done the page now runs the check again against the new server. SMS Lite is left as it was: it is
closing for its installer at that point. Test (`UpdatesPanel.modes.test.tsx`): a finished Docker
update shows the new version and turns the Update button off; it failed on the old code (the old
version stayed on the card). Gate: backend 2,599 passed; CI on `17b1786d9`: backend 2,586
passed / 59 skipped, frontend 184 files / 2,438 tests; E2E green (77 on the branch).

### In v1.18.85

**2026-12-02: `passlib` removed** (the owner, asked the same day: "Drop passlib"; it had been
kept at 1.7.4 since 2026-11-30 because 1.9.5 came from a new maintainer). The app used it only to
check old PBKDF2-SHA256 password hashes; new hashes have been bcrypt for a long time and an old
one is replaced at the next sign-in. `security/password_hash.py` now checks those hashes with
`hashlib` (passlib's format: `$pbkdf2-sha256$<rounds>$<salt>$<checksum>`, its "ab64" base64),
comparing in constant time. **`bcrypt` is now pinned in `requirements.txt` (5.0.0, the version
installed):** the module imports it, and until now it came only as passlib's `[bcrypt]` extra,
so dropping passlib alone would have left new installs without it. Both Lite specs list
`bcrypt` instead of passlib's modules. Tests: five hashes made by passlib 1.7.4 on 2026-12-02
(default and other rounds and salt sizes, a Greek password, the old `CryptContext` call) verify,
wrong ones and eight broken hashes do not; a check loads the module with passlib blocked (fails
on the old code: "No module named 'passlib.context'"); a check that `requirements.txt` pins
`bcrypt` and not passlib. A scratch server from the branch with passlib unimportable: an admin
whose row held a passlib hash signed in (200; a wrong password 400), the row became bcrypt, and
signed in again (`D:\tmp\sms-tools\smoke_passlib.ps1`). Old documents that named passlib now
name bcrypt (two presentations, the FAQ, the security checklist; the v1.12.8 report left as it
was). The Dependabot ignore for passlib no longer matters.

**2026-12-02: the change-password form says why the server refuses** (todo 89, #537,
`f99609eec`; the owner's bare "continue"; no decision needed). Control Panel → Maintenance → User Accounts → "Change Your
Password" showed "Request failed with status code 400" for every refusal: it read `detail` or
`message` of the answer, and the server puts its reason in `error.message`. Since this change:
- a wrong current password says so in the page's language ("The current password is wrong" /
  "Ο τρέχων κωδικός είναι λάθος"), found by the error code `AUTH_INVALID_CREDENTIALS`, not by
  the English text; any other refusal shows the server's own reason (`getErrorMessage`);
- a publicly known default password (`AdminPassword123!` and the rest of
  `security/default_passwords.py`, any letter case), which meets all six requirements, is named
  under the form and the button stays off; nothing is sent;
- the current password typed again as the new one is named the same way.
The form's copy of the list is in `utils/passwordPolicy.ts`;
`test_published_default_passwords_frontend.py` fails when the two lists differ, and
`test_password_change_enforcement.py` now pins the shape of the wrong-password answer that the
form reads. The new tests failed on the old code (14, among them the bare status-code toast).
Admin create and reset do not refuse the published passwords on the server, so their forms were
left as they are. Checked in a browser on a scratch server from the branch, in Greek and
English: 20 checks, all passed (`D:\tmp\sms-tools\smoke89_form.mjs`). Gate: backend 2,582
passed; CI on `f99609eec`: backend 2,569 passed / 59 skipped, frontend 184 files / 2,437 tests,
E2E green (77 on the branch).

### In v1.18.84

**2026-12-01: `tar` 8.0.4 for GHSA-25mm-r35j-6hgm** (#536, `84314b54d`; Dependabot alert 314; the owner opened the
security page; no decision needed). Published 19:27 UTC, high: `node-tar` from 7.5.22 up to, not
including, 8.0.0 never finishes a synchronous stream extraction (`UnpackSync` without the `file`
option) after one failing entry, so a hostile or damaged archive hangs whoever waits for it.
Patched only in 8.0.0.
The path: `@capacitor/cli` (`tar ^7.5.3`; Capacitor 9.0.0 still asks for 7), the Android build
tooling, not the app that ships. It uses only the asynchronous `extract({ file, cwd })`, for its
own templates, so the flaw is not reachable there. Dependabot tried twice (20:38 and 20:41 UTC)
and failed: the advisory lists no patched version it can use, so no pull request would ever
come. The existing `overrides.tar` floor went from `^7.5.24` to `^8.0.0`. The lockfile moves
only that package (`tar` 8.0.4, which has no dependencies and wants Node 22 or later; CI uses 22
and 24) and drops the four it no longer needs (`@isaacs/fs-minipass`, `chownr`, `minizlib`, the
nested `yallist`); `npm audit` of the new lockfile finds nothing. tar 8.0.4 creates and extracts
an archive with exactly the calls the CLI makes. Made before the release run on purpose: npm's
audit lagged GitHub's by about two hours on the earlier advisory, so a red CI in the middle of
the release was likely. Two `minimatch` bumps (Dependabot #535 and #534, to 11.0.10) merged the
same evening at 22:38 and 22:41 local, one and four minutes after the release run started: its
gate then saw "remote branch is ahead or diverged" and sat there until it was stopped by hand
and restarted. Nothing had been bumped or committed by then.

**2026-12-01: Add Course did nothing until the year box was edited** (#533, `e1e4b0f00`; found
by the browser check of the v1.18.84 release smoke test; no decision needed). A valid new course, with its code
and name typed, sent no request and showed no message, in v1.18.83 and the build before it.
`courseSchema` requires a `year`, which has no field of its own on the form; the form gave it no
default, so the check failed on a value nobody could see. Only typing in the year box (which sets
it) made the course save, and a custom semester has no year box at all. The Edit form had the
same fault and got its default in September (`35be9ae13`); the Add form never did. The E2E test
"should create a new course" did not notice: it accepts a missing request and only checks that
the course list has entries. Now the form starts with the current year. 2 tests in
`AddCourseModal.test.tsx` (a default course, a custom semester) fail on the old form: no
`onAdd`. In a packaged build the same walk, a new course with nothing but code and name, sent
the request.

**2026-12-01: SMS Lite started a second time opens the running one, and stops only a hung SMS
Lite** (#532, `eaf81fc02`; todo 58's last open note, "SMS Lite's last resort was never seen
working in a packaged build"; no decision needed to look, two to fix). Run with a packaged
build of v1.18.83's code on a throwaway profile, three things showed:
- *A program that holds port 8000 and never answers* was stopped, and Lite started.
- *A program that answers with an error* survived and Lite did not start. The search took every
  connection with that local port for a holder. Windows lists a closed connection (TIME_WAIT)
  under PID 0, which cannot be stopped, and that one refusal ended the search before it reached
  the program.
- *Starting Lite while it was running left no copy at all* after 36 seconds, also under someone
  working in it. The new copy asked the old one to stop, waited 8 s and failed on the busy
  port; the old one exited at 30 s. So since the day the check was written (`198a6ce03`,
  2026-06-18): the stop took 30 s then too.

**The owner's choices** (two questions, the same day): a second start "Open the running one";
the last resort may stop "Only a hung SMS Lite". The rules now, in the new
`backend/lite_port.py`: the same version running gets its page opened, a pending Logout stop
called off, and the second start ends; another version is asked to stop and waited for (45 s);
an `SMS_Lite.exe` that does not answer within 10 s, or did not stop, is stopped; any other
program is left running and named in a Retry/Cancel box (English and Greek). Lite looks before
any database work, so a second start touches neither the database nor the QNAP boxes, and once
more before serving; the idle-shutdown timer starts after that, or it would end Lite under an
open box. Only listening TCP sockets count as holders.

Tests: `test_lite_port.py` (against Lite's real heartbeat and shutdown endpoints and real
processes; before the new rules, 7 of its first 10 failed on the old logic moved into the new
module, and the entry point's 4 failed) and the three updated last-resort tests of
`test_psutil_attribute_names.py`. In a packaged build of the branch, each as expected: a
second start (also right after a Logout), a suspended Lite replaced in 17 s, another program
named and left running (Retry twice, Cancel), a UDP program with the same number ignored,
a copy that reports v1.18.82 replaced by the new one in 39 s, and the Control Panel's restart.
The guide (`LITE_EDITION_GUIDE.md`) says it. Local gate: backend 2,580; CI: backend 2,567
passed / 59 skipped, frontend 184 files / 2,422 tests, E2E 77 passed (started by hand). Not
covered: with two Windows users on one PC, the second one's start opens the first one's copy at
its sign-in page (before: neither ran). An installed PC gets this with the next release.

**2026-12-01: the rebuild after an update runs hidden and unattended** (#531, `b238df289`; todo
88; no decision needed). The update from the page ran `DOCKER.ps1 -Update` in a console window
on the desktop of whoever was signed in, where it could also still ask a question. The update
task now starts it hidden with `-Silent`. For that, `DOCKER.ps1` keeps an existing PostgreSQL
configuration during an update (the unattended default, local SQLite for placeholder-looking
PostgreSQL settings with no profile line, is now a first installation's only: run with
`-Silent`, the old script would have switched such an install), opens no browser tab when
`-Silent`, and writes a failed build and any unexpected error of an update to
`DOCKER_INSTALL.log`, which the task's failure message names. Tests:
`test_docker_ps1_unattended_update.py` (7, 4 failing on the old script) and
`test_update_watcher_ps1.py` (3 failing on the old task); the rebuild tests also run under
Windows PowerShell 5.1, which the task uses. Local gate (stacked on #530): backend 2,561; CI:
backend 2,548 passed / 59 skipped, frontend 184 files / 2,422 tests. The update that installs
this still runs the old task; the one after it runs hidden.

**2026-12-01: the Control Panel says that the password has to be changed first** (#530,
`72006cc93`; todo 88; no decision needed). While an administrator's password change was
pending, the Control Panel showed only "Request failed with status code 403", and the server logged a "non-loopback
request without token" although the page had sent one. Access is unchanged. The Control API now
refuses such an administrator with the app's own `AUTH_PASSWORD_CHANGE_REQUIRED` and logs that
reason (its other refusal now logs "without an administrator's token"); anyone else gets the
same plain refusal as before. The panel shows a notice with a "Change password" button that
opens the form in Maintenance → User Accounts, and Updates says the same instead of the bare
error (EN and EL). Tests: `test_control_password_change_message.py` (8, the 4 about a pending
change failing on the old code), `ControlPanel.passwordChange.test.tsx` (3, two failing on the
old panel) and one more in `UpdatesPanel.auth.test.tsx` (failing on the old panel). Local
gate: backend 2,552; CI: backend 2,541 passed / 57 skipped, frontend 184 files / 2,422 tests,
E2E 77 passed (started by hand).

**2026-12-01: the page follows an update from the page to its end** (#529, `261c11c0f`; found
by todo 40's last step; no decision needed). During the Docker test install's update from v1.18.80 to
v1.18.83 the page said "5 %, handed to the host task" while the host task downloaded, installed
and rebuilt. Once the app was back it said "Automatic update failed. Please run the installer
manually", although the update had worked. The host task runs under Windows PowerShell 5.1,
whose `Set-Content -Encoding UTF8` writes a byte-order mark before the status file's JSON; the
server read the file as plain UTF-8, `json.loads` refused it, and the error was swallowed. So
the job held in memory never took the file's phase, and after the restart, with only the file
left, the job was "not found". The server now reads the file as `utf-8-sig`, with or without
the mark. 2 tests write the file exactly as the host task did (the mark, CRLF, its spacing); on
the old code they failed with "not found" and with "queued" at 0 %, what the page showed. The
heartbeat file has the same mark, but only its age is read. Local gate (stacked on #528):
backend 2,544; CI: backend 2,533 passed / 57 skipped, frontend 183 files / 2,418 tests, E2E 77
passed (started by hand). Proven only by updates from the page: the server that answers during
an update is the version being updated from, so the first update to a release that carries this
shows only its end ("Updated to …"); the timeline follows the host task from the update after
that one.

**2026-12-01: a silent update installs without asking first** (#528, `cd6a8661e`; found by
todo 40's last step; no decision needed). The Docker test install's update from the page, v1.18.80 to v1.18.83,
stopped in the installer at "Version v1.18.80 is already installed … press YES to update to
v1.18.83 or NO to cancel" and waited there until the owner clicked Yes. The host task starts the
installer with `/VERYSILENT /SUPPRESSMSGBOXES`, and so does SMS Lite's Update, but
`/SUPPRESSMSGBOXES` silences only Inno Setup's own boxes and `SuppressibleMsgBox`, never a
`MsgBox` of the script's `[Code]`. `InitializeSetup` has asked with a plain `MsgBox` since
February (`a46e7c46d`), so every silent upgrade so far stopped there for a click: the setup
logs of the host task's three updates on the test install (2026-11-21, 2026-11-22, 2026-12-01)
each show the question and then "User chose Yes", 52, 5 and 59 seconds later. Now a silent run
answers Yes itself and logs it;
an installer started by hand still asks, and No still cancels. 4 tests in
`test_installer_silent_upgrade.py`, two failing on the old script first; the script compiles
with ISCC (`/O-`, the Docker and the Lite variant). Local gate: backend 2,542; CI: backend 2,531
passed / 57 skipped, frontend 183 files / 2,418 tests. Proven only by the next update from the
page to a release that carries it.

**2026-12-01: workflow runs kept 7 days instead of 30** (#527, `580666484`; the owner's
choice). After the purge the owner still saw "2500+ workflow runs": GitHub had 4,383, all but
89 (the newest 10 of each workflow) inside the 30-day window, after a busy November: 1,900 runs
in the week of 16 November, eight helper workflows that run once per pull request event (about
209 runs each), and the 591 "Release Asset Sanitizer" runs that #523 stopped. Dry runs with
other windows: 14 days would delete 1,651 runs and leave about 2,730; 7 days deletes 3,454 and
leaves about 930. The owner chose "7 days" and "Purge now from this PC". `--run-days` now
defaults to 7 (the workflow passes none); artifacts keep their 14-day rule, but deleting a run
deletes its artifacts, so in practice they go after 7 days too, except those of the runs that
are kept. A test pins the defaults (40 tests). Local gate: backend 2,538; CI: backend 2,527
passed / 57 skipped, frontend 183 files / 2,418 tests; its own dry run on GitHub counted "runs
older than 7 days". **The purge** from this PC (the merged script with `--run-days 7`, 08:45
to 10:34 local) deleted 3,454 runs (created 2 to 24 November) and 2 caches of closed pull
requests; none failed. One connection dropped and was tried again 10 seconds later, and the
run went on (#524 at work). Afterwards GitHub had 943 runs, 902 artifacts and 89 caches.

**2026-12-01: `cross-spawn` 7.1.2 for GHSA-ghv9-86vm-4v8m** (Dependabot #526, `0d56bcf88`; no
decision needed). A critical advisory (command injection on Windows when `cross-spawn` before
7.1.0 runs a batch file through `cmd.exe`), published at 02:58 UTC, reached `npm audit` about
05:10 UTC and failed the production audit of `main`'s CI on `52c589af4`. Production path:
`@ionic/utils-subprocess` (Capacitor's tooling) → `cross-spawn ^7.0.3`; it is also a direct
dev dependency (`^7.0.6`, a floor from an older advisory). Dependabot's security update moved
both to 7.1.2. The published 7.1.2 code equals the maintainer's `v7.1.2` tag file for file (no
provenance on npm); 7.1.1 and 7.1.2 harden the 7.1.0 fix. Its `frontend-dist` equals `main`'s
(85 of 85 files); 42 checks passed, none failed.

**2026-12-01: `glob` 14.0.7 for GHSA-qxr8-q827-836c** (#525, `3b3f7a434`; no decision
needed). An advisory published at 01:39 UTC that night (`glob` 13.0.5 to 14.0.5 does not apply
its `braceExpandMax` limit to `ignore` patterns; patched in 14.0.6) failed the production
`npm audit` of every CI run, first seen on #524, which changes no frontend file. The path:
`@capacitor/cli` → `rimraf` 6.1.4 → `glob ^14.0.3`, locked at 14.0.3; `workbox-build` (build
time) used the same copy. `npm update glob` leaves a package that an override covers where it
is, so the floor went into `overrides` beside the earlier `glob` ones: `glob@^14.0.0`, and the
`glob@^13` and `workbox-build` floors, all at `^14.0.6`. The lockfile changed only there:
`glob` 14.0.7 (SLSA provenance from `isaacs/node-glob`) with `minimatch` 11.0.10 under
`rimraf` and under `workbox-build`, and `path-scurry` 3.0.3 (`npm dedupe` would have moved ten
unrelated packages too). The `frontend-dist` of its CI run equals the one of #524's run, built
from the old lockfile: 85 of 85 files the same, `sw.js` included. Local gate: backend 2,538;
CI: backend 2,527 passed / 57 skipped, frontend 183 files / 2,418 tests.

**2026-12-01: housekeeping carries on after a dropped connection** (#524, `c46fc7b6f`; no
decision needed). The purge from this PC stopped at 01:56 local after 1,821 deleted runs:
GitHub closed one connection without an answer (`RemoteDisconnected`), and that one error ended
the whole run. Its table then said "Left for the next run: 0" for runs, with 1,707 left. Now a
request that gets no answer (a dropped or reset connection, a timeout) or a 502/503/504 is tried
again up to three times, 10, 30 and 90 seconds later. Only then does the run stop and fail; the
table counts the item it stopped on and the rest as left, and says that the run stopped there.
12 new tests (39 in all), each failing on the old script first. Local gate: backend 2,538; CI
(after #525): backend 2,527 passed / 57 skipped, frontend 183 files / 2,418 tests; its own dry
run on GitHub found 1 run, 10 caches and 1 deployment left to delete. Meanwhile the first
nightly run (02:03 UTC, 500 at most) deleted 500 runs and left 1,210 runs, 1,681 artifacts, 44
caches and 25 deployments, as designed. **The purge** started again at 05:11 local with the
script on `main` and ended at 06:43: 1,210 runs, 1,535 artifacts, 42 caches and 26
deployments, and one run whose DELETE answered HTTP 502 although it had gone through (404
minutes later: the case the retries now count right). In all: 3,532 runs, 1,535 artifacts, 42
caches and 26 deployments deleted. Left: 4,344 runs (89 from before November, the kept ones),
3,019 artifacts, 3 staging deployments. The caches stay near GitHub's 10 GB limit: they belong
to `main` and to open pull requests, and only closed pull requests' caches are deleted (GitHub
evicts the rest above 10 GB).

**2026-11-30: one cleanup workflow that deletes, `repo-housekeeping.yml`** (the owner: "a
workflow ... to do a comprehensive cleanup of all the github useless log files, old workflows,
residues ... instead, now are various workflows that running without a tidy up logic"; scope,
retention and "dry run first, then purge" chosen by the owner the same day). Found: 7,832 runs
on record, 4,896 artifacts (3.2 GB), caches at 10.9 GB, yet `orchestrated-maintenance.yml`
reported success every night. Its `gh run list` had no `--limit`, so it saw only the newest 20
runs and deleted 0 (last night's log: "Deleted 0 old artifacts"). The real cleanup,
`maintenance-consolidated.yml` and `cleanup-workflow-runs.yml`, had gone in an unrelated
security commit (`10c55b328`, 2026-09-15). The new workflow, daily at 02:00 UTC, rules in
`scripts/ci/repo_housekeeping.py` (27 tests in `scripts/tests/test_repo_housekeeping.py`; not in
`.github/scripts/`, which the installer and the backend image pack): runs older than 30 days
(kept: the newest 10 of each existing workflow, release runs, an open pull request's runs,
unfinished runs), artifacts older than 14 days, caches of closed pull requests, deployments
beyond 3 per environment (every environment, not just staging: about 25 staging deployments
appear a day), and the stale job of `stale.yml` unchanged. It counts what it deleted on the run
page, deletes about a second apart (GitHub's advice; it backs off on the secondary rate limit),
stops at 500 deletions or a low allowance (`GITHUB_TOKEN`: 1,000 requests an hour for the whole
repository) and continues next run, and fails on a failed deletion. It deletes only on its
schedule or a manual run with `dry_run` unticked; a manual run is a dry run by default, and a
pull request that changes it runs the 27 tests (nothing else in CI runs `scripts/tests`) and a
dry run on GitHub. Removed: `orchestrated-maintenance.yml`,
`cleanup-deployments.yml`, `stale.yml`, and as noise `codebase-cleanup.yml`,
`docs-organization.yml` (weekly reports nobody read) and `reset-workflows.yml` (the owner kept
it on 2026-11-16, todo 54; removed now by the owner's choice; `scripts/ops/reset-workflows.ps1`
stays). `release-asset-sanitizer.yml` no longer runs after every CI run (114 of the last 1,000
runs): CI has no release-event runs any more; its release events and daily run stay. A local
dry run against the repository (read-only, the owner's `gh` login): 3,512 runs (created
2026-09-11 to 10-31), 1,503 more artifacts (11-01 to 11-16), 47 caches and 25 deployments to
delete. The pull request's own dry run on GitHub (run 46526094431): 3,512 runs, 1,517
artifacts, 42 caches and 25 deployments. **Merged as #523 (`0bb5325c4`) on the owner's go**
(2026-12-01 about 00:50 local, "Go: merge and delete", with "Purge now from this PC": the same
script and rules once with the owner's `gh` login, which allows 5,000 requests an hour). Local
gate: backend 2,538; CI on the pull request's head: backend 2,527 passed / 57 skipped, frontend
183 files / 2,418 tests. Repository setting left alone: artifact and log retention stays at 90
days (lowering it also shortens logs).

**2026-11-30: `pypdf` 7.2 for the tests** (Dependabot #514; no decision needed). 7.2 prints a
table row of the report PDFs on one line, its cells apart by spaces, where 7.1 put each cell
(and each line a cell wraps onto) on a line of its own. The three tests held back on
2026-11-28 now compare the text with every run of whitespace made one space: the six test files
that read a PDF pass with 7.1.1 and with 7.2.0 (94 each), and a word split in a header cell still
shows ("Αργοπ ορίες" with the Greek Late column cut to 11 mm: the test fails, as it should).
Test dependency only, not in the app.

**2026-11-30: `passlib` kept at 1.7.4** (Dependabot's pip group, #513 → #520 without it). The
PyPI name's first release in six years, 1.9.5 (2026-11-23), comes from another repository
(`notypecheck/passlib`). The app keeps `passlib` only to check old PBKDF2 password hashes, so a
week-old change of hands is not taken unasked: `@dependabot ignore passlib` on #513. Undo:
`@dependabot unignore passlib` (owner's call). The owner, the same day: "keep passlib at 1.7.4
and later we decide". **Decided 2026-12-02: passlib removed** (under "In v1.18.85").

**2026-11-30: seven transitive `@babel/*` packages to 7.29.16** (found by the pre-flight; no
decision needed). Dependabot's npm run of that morning failed on each of them (`unknown_error`):
the Babel 7.29 packages require one another at matching versions, so one at a time cannot
resolve. All seven moved together in `package-lock.json` (`npm update --package-lock-only`),
three siblings with them. Used only at build time (`workbox-build`, the service worker). A real
`npm ci` of the old and of the new lockfile build byte-identical `dist` folders (0 of 85 files
differ).

### In v1.18.83

**2026-11-28: `pypdf` held below 7.2** (found by a commit gate; no decision needed). The gate
and CI install `requirements-dev.txt` with `--upgrade`, which took `pypdf` 7.2.0 that day. It
reads the text of the report PDFs differently, and three tests of `test_late_is_attended.py`
failed (the lines they look for in a student report and in the course grade sheets). With
7.1.1 all 13 pass. `pypdf` is a test dependency only, not in the app. A later move to 7.2 has to
adapt those tests.

**2026-11-28: the Attendance page lists only the courses taught on the day** (the owner: "when I
select course, should show only the [courses] available at the day selected / current day"; asked
two questions, the owner chose "any weekday clickable" and "a Show all courses tick box").
- The course list holds the courses with enrolments whose weekly schedule has the selected day,
  today until a day is picked. A course without a schedule is always listed (it has no day to go
  by). The selected course always stays listed, so a date with records outside the schedule
  (todo 72) keeps its course.
- Every school day opens in the calendar, also one the selected course does not teach on (dashed,
  "Not in this course's schedule"). Picking such a day clears the course, and the list shows that
  day's courses. Weekends stay closed.
- "Show all courses" (off by default, not remembered) lists every course and keeps the selected
  course on any day, for a make-up lesson. With no course on the day, the list says so.
- One rule for "the course teaches on this date" (`features/attendance/utils/courseSchedule.ts`)
  serves the calendar and the list; it also reads "Mon" and "0" as Monday, as the period count did.
- Tests: `courseSchedule.test.ts` and `AttendanceCoursesOfTheDay.test.tsx` (5 tests, all 5 fail
  on the old code); a browser walk on a scratch server (SQLite, three courses: Mondays, Tuesdays,
  none), English and Greek, 10 checks each, no failed request.

### In v1.18.82

**2026-11-24: the dead code of the analytics and reports rework removed** (todo 75 stage 6; the
owner, offered it: "do all suggested"). Nothing called any of it; each was checked against the
pages, the E2E tests, the scripts and workflows, and the backend itself:
- `src/frontend/src/features/analytics/` (12 files, an older Analytics page no route used, with its
  3 tests); `src/backend/ops/seed_report_templates.py` and `templates/report_templates.json` (13
  old templates each; the templates come from `CustomReportService.import_default_templates`).
- 16 endpoints: `/analytics/student/{id}/summary`, `/performance`, `/trends`, `/attendance`,
  `/analytics/course/{id}/grade-distribution`, `/analytics/lookups`, `/analytics/cache/student/{id}`
  and `/cache/course/{id}`; `/reports/formats`, `/periods`, `/bulk/student-performance`,
  `/reports/cache` and `/cache/{student_id}`; `/custom-reports/statistics`, the PATCH of a
  generated report and `/custom-reports/bulk-generate`; with the service methods and schemas only
  they used (`AnalyticsService.get_student_summary` and four more, `invalidate_cache_for_course`,
  `AnalyticsExportService.export_student_performance_to_excel`, the custom reports' statistics
  and generated-report update, `schemas/analytics.py`, the bulk schemas), their tests, the
  frontend wrappers no page called (`analyticsAPI.getStudentSummary`, `getStatistics` and
  `useReportStatistics`), the local-mode mock's handlers for them, and 18 labels the Reports tab
  no longer reads (both languages). `docs/admin/PERMISSION_MATRIX.md` regenerated.
- **Kept on purpose:** `DELETE /analytics/cache/clear` (the only endpoint that asks for
  `admin:manage`; without it the permission would have to go, by a migration that removes rows),
  and `/analytics/reports/custom` (the only one asking for `reports:create`, for the same reason).
- A test of the Late rule read two of the removed endpoints: it checks the others, as before.

**2026-11-24: the Grading page keeps what is typed for the next grade while it reads the list again** (found
by main's CI failing after PR 507; no decision needed). After a grade was saved, the form waited for
the final grade and the grade list to be read again and only then cleared itself: whatever the teacher
had begun to type for the next grade in that time (a category chosen, a score) was wiped, and on a
slow server (the cloud VM) a quick hand meets it. A test of todo 80 that saved two grades in a row
met the same race and failed on main once (`GradingView.retakeMark.test.tsx`, `clears the mark after a
save`). Now the form is cleared as soon as the grade is saved, before the reading; the tests wait for
the form to clear after each save. New test: a score typed while the list is still being read stays
(fails on the old code).

**2026-11-24: Utils → Reports shows each report page once** (todo 75 stage 6, the tidy; no decision
needed). The tab had fifteen links to three pages: the three cards (my reports, the builder, the
templates), then twelve more under them, each opening the template browser with a kind of data
(students, courses, grades, attendance, enrolments), a file format, the analytics tab or a search
already chosen, though the browser has a search, a kind and a format filter and the tabs itself.
Now the grade sheets and the three cards; the templates card says what the browser filters by, and
carries the student or course the tab was opened for (they prefill a template). The dead code of
the stage (`features/analytics/`, `ops/seed_report_templates.py`, endpoints with no caller, the
tab's now unused labels) waits for the owner, as the stage says. Test:
`OperationsReportsTab.test.tsx` (2; both fail on the old tab).

**2026-11-24: the Analytics export follows the filters on screen** (todo 75 stage 4; no decision
needed, the owner's answer (3) of 2026-11-23). The PDF and Excel export took no filter and covered
every active student ("Exports cover all active students"), whatever the page showed, with only
the summary, the class and the course averages. Now it takes the page's class, division and
course, and in the student view the student on screen (the one chosen, else the selection's
first, as the page shows), says which on top ("Selection: Class: A · Division: A2"), and carries
the selection's students (one row each: the averages, attendance, Lates, the absence limit,
the courses under the pass mark, at risk) and its strengths and difficulties by category (each
student's average against the class's, ▲/▼ as on the page, the class average row); Excel has
one sheet each, the figures as numbers (they were text like "53.00%"), the marks by number
format and colour. The student view exports that student's courses and categories, narrowed to
the chosen course as the page narrows them. The PDF is landscape for the wider tables. Smaller
fixes on the way: the Excel export now gets the export language (a student without a class was
"Unknown Class" in Greek too), a student that does not exist is a 404 instead of a failed export,
names in the PDF's new tables are escaped. The tooltip and both user guides say so. Tests:
`test_analytics_export_follows_filters.py` (11: the builder with each filter, the categories in
both languages, the student view narrowed to a course, both endpoints read back with openpyxl
and pypdf in Greek, the 404; all 11 fail on the old code), `useAnalyticsExport.test.tsx` (2) and
two in `AnalyticsDashboard.test.tsx` (the student view and the class view send their filters):
all 4 fail on the old code. The existing analytics and export tests pass unchanged.

**2026-11-24: a student who fails a course takes it again from the beginning** (todo 87; the owner:
"if the student fail, should retake the course from the beginning, nothing remains from that
course. He/She has to repeat fresh", then, asked: at the archive run, and for all three fails). The
semester archive run now records a failed course in the student's history as failed, with the
reason (below the pass threshold, over the ΜΙΕΕΚ absence limit, a final exam retake under 50), and
removes that enrolment and its grades, daily ratings and attendance after the semester backup it
already makes, as it does for a passed course; the student is then enrolled again with a clean
record. Todo 85 had kept such students out of the archive, so the next year they were still
enrolled in the same course (a course code exists once) with last year's absences counting, and
could not even be enrolled again. The two hard fails are recorded even while some grades are
missing; grading still in progress otherwise, or a course without rules, is left as it was. The
page lists them under "Will be recorded as failed", with the reason and a note that they take the
course again; a run with failed students alone is allowed; the results and the past runs count
them. The Profile's Academic History shows a failed course in red with the reason. **Migration
`d8b3f1a6c2e9`**, additive: `student_course_performance.fail_reason` (empty for every stored
record, all passed), `semester_archive_exports.enrollments_failed` (server default 0, so an older
version's runs still insert), and the unique index on (student, course code, semester label)
limited to passed records, so a failed attempt neither blocks nor clashes with the repeat's passed
record in the same course row under the same label; the "already archived" check counts passed
records only, for the same reason. Its downgrade keeps the passed-only index (the whole-table one
could not hold a failed attempt beside the repeat's record) and deletes nothing. An older version
on the new schema writes passed records only; it shows a failed record as a course taken, and
counts it as already archived. Help texts (both languages) say so. Tests:
`test_semester_archive_failed_recorded.py` (the preview, one pair alone, the run, the repeat under
the same label, the endpoints, the migration up, down and up; 6 of its 7 fail on the old code,
the seventh, a passed record still counting as archived, passes on both), the updated
`test_semester_archive_service.py` (2 tests: a student below the pass mark is now recorded as
failed) and `test_semester_archive_preview_failed_reasons.py` (the two reasons now under `failed`);
`SemesterArchivePage.test.tsx` (the failed list and a run with failed students alone; fails on
the old page) and `StudentProfile.test.tsx` (a failed course in red with the reason; fails on the
old Profile).

**2026-11-24: the Semester Archive preview answers for a student who failed on the absence limit or a
final retake** (found while designing todo 87; no decision needed). Todo 85 (v1.18.81) gave the
archive two reasons to keep a student out, `failed_absence_limit` and `failed_final_retake`, and the
page has their labels, but the preview's response model (`ArchiveExcludedPair.reason`,
`schemas/semester_archive.py`) still allowed only the four older reasons: `POST
/api/v1/semester-archive/preview` answered 500 (`ResponseValidationError`) for any semester with such
a student, so the page could neither preview nor archive that semester. **In v1.18.81, which the
cloud VM runs.** The service's tests never went through the endpoint. Now the model takes every reason
the service gives. Test: `test_semester_archive_preview_failed_reasons.py` (through the endpoint;
fails on the old model with the 500).

**2026-11-24: a custom report's saved sort applies, several filters on one field work, its CSV opens
in Excel with Greek intact, and the GPA templates use the percent scale** (todo 75 stage 5, the
server side; no decision needed). The builder saved the sort as `{"<field>": "asc"}`, which the
generator never read (it knew `{"field", "direction"}` or a list of `{"field", "order"}`): every
saved sort was ignored. A report's filters could only be a dict, one per field; the query knew some
operators by one name only (the templates' `gte` and `lt` were left to the rows' check), took
"between" only as `{"from", "to"}` and "in" only as a list, though the builder types both as text;
a value typed as text met a number column as text, and an empty value against a number raised
`TypeError`. Now one reading of the filters and of the sort serves the query and the rows: every
saved shape, the operators by any name, "between" and "in" from text, values typed for the column
(numbers, dates), no `ILIKE` on a number (PostgreSQL has none), empty values no match and sorted
last. The report schemas take lists of filters and sort rules (several filters on one field). The
CSV has a byte-order mark (`utf-8-sig`), as the other CSV exports, and downloads as
`text/csv; charset=utf-8`. The three GPA templates filtered a 0–100 average on a four-point scale
("Honor Roll" and "Top Performers" 3.5 or more: nearly every graded student; "At-Risk" under 2.0:
nobody, though its description says under 60): now 85 or more (the strength level of Analytics)
and under 60, sorted by GPA; **data migration `e5c1a7d9b3f2`** repairs the stored copies that are
still as imported (an edited one is left), and the template import does the same; reports already
made from them are the users' own and stay. Tests: `test_custom_report_sort_filters_csv.py` (16;
10 fail on the old code, the other 6 guard what already worked: list sorts and filters, the older
sort shape, the short operators on GPA, an empty value), and the old CSV tests read the file with
`utf-8-sig`.

**2026-11-24: the custom report builder keeps every filter and its sort, offers the courses and the
categories, and saves and downloads in one click** (todo 75 stage 5, the builder; no decision
needed). The builder saved its filters as a dict keyed by field, so of two filters on one field
only the last was kept, and its sort as `{"<field>": "asc"}`; it now saves both as lists, which
the server takes since the server side of this stage. A course filter's value was the course's
number typed by hand: it is chosen from the courses by code and name (a list of courses, "in",
stays typed); a category filter suggests the standard categories as stored and in the page's
language (any other can still be typed); "between" and "in" say how to type them ("60, 90", values
separated by commas). A template's short operators (`gte`, `lt`) had no option in the step and
showed as "equals": they are read as their full names; a sort saved as `{"field", "direction"}`
came back as two rules named "field" and "direction": it is read as one. The last step has "Save
and download": the report is saved, its file made (the server makes it in the background; the
builder waits for it, up to two minutes) and downloaded, then the builder closes as on Save; the
report stays saved if the file fails or takes longer, and a message says where to get it. Until
now the file came from the Reports list, by generating it there and opening its generated files.
The validation message is translated. Help texts (both languages) say so. Tests:
`ReportBuilder.filtersSort.test.tsx` (6: two filters on one field and two sort rules saved as
lists, an older report's dict filters and `{field, direction}` sort, nothing saved when empty,
"Save and download", the shape readers), `FilterBuilder.test.tsx` (3: the course picker, the
category suggestions and the range hint, a list of courses typed), `generateAndDownload.test.ts`
(3: made, waited for and downloaded; a failure with its reason; the time allowed). On the old
code 11 of the 12 fail (the last file's module did not exist); "nothing saved when empty" passes
on both.

### In v1.18.81

**2026-11-24: the student report and Analytics' "top by exams" read a course as the final grade does**
(todo 83, the second PR; the first did the Students page and the Profile). The student report (the
page, PDF and CSV; it has no Excel) gave each course and the student the plain mean of the period's
grades: now a course whose Final Exam is graded (`final_grade_ready`) is given its final grade, named
"Final grade" on the page and in the PDF, with a last CSV column "Grade from" (final grade / average
so far), and the student's figure counts each course once by its figure. Analytics' exam average
("top by exams") took every sitting of an exam, and any name with "final" or «τελικ» in it ("Final
Quiz", «Τελική Εργασία») as an exam: it reads the exams as the final grade does now (one sitting each,
the retake when marked, by kind). **Figures change** in the report and the exam ranking. Tests:
`test_report_and_exams_final_grade.py` (both fail on the old code: the course 65 instead of its final
grade 60, the exam average 37.5 instead of the retake's 80), `test_late_is_attended.py` (the CSV's 7
columns), `StudentPerformanceReport.finalGrade.test.tsx` (English and Greek).

**2026-11-24: the Students page and the Student Profile show a course's final grade once its Final
Exam is graded, its average before** (todo 83, the first of two PRs; the owner that day: "should
show averages if not exams grades published yet. otherwise, the real grades should populate", then,
asked which exam decides: the Final Exam). The figures labelled "Average" there took the plain mean
of every grade (every exam sitting, no Weight), so a course whose final grade was settled showed
another figure on these pages. The server now says for each course whether its final grade is ready
(`AnalyticsService.final_grade_ready`, in the final grade's answer and in each course of
`/analytics/student/{id}/all-courses-summary`, with the course's id): the student's Final Exam is
graded (the sitting that counts, any spelling), or the course's rules name no Final Exam (nothing to
wait for); a course without rules waits for a Final Exam grade. On the Students page's card the
course breakdown says "Final grade" with that figure for such a course and "Average" (the plain mean,
as before) for another, and the card's Average, Greek-scale and letter tiles and its statistics take
each course once by its figure; the Student Profile, which fetched no final grades, now fetches them
and its GPA and Average tiles do the same. The breakdown's "Average" is the common word now (a bare
"average" found the Dashboard's "AVERAGE" in capitals). **Figures change**: where a final grade is
ready, and because each course now counts once (a course with many grades weighed more before).
Next, the second PR: the student report's average (PDF, CSV, the page) and Analytics' "top by
exams", which counts every sitting of an exam. Tests: `test_final_grade_ready.py` (10 cases of the
rule, both answers), `courseFigures.test.ts`, `CourseGradeBreakdown.test.tsx` (a ready course and an
older server), `StudentCard.test.tsx`, `StudentProfile.test.tsx` (both tiles); with the old rule put
back, 4 of the new page tests fail.

**2026-11-24: the semester archive keeps out a student who failed whatever the grade** (todo 85; the
owner that day: "such students should be kept out of the archive, with the reason shown in its
preview. however, they still have the opportunity to retake the course next available year").
Archiving records a course as passed and replaces its raw grades and attendance, and it cannot be
undone; it looked at the final grade alone, so a student over the ΜΙΕΕΚ absence limit, or (since
todo 80) with a final exam retake under 50, was archived as passed when the grade was enough. Now
`SemesterArchiveService._evaluate_pair` keeps both out, before the grading checks, with the reasons
"Failed: over the absence limit (the course is taken again)" and "Failed: final exam retake under 50
(the course is taken again)" in the preview (and the archive run, which takes the preview's list).
Their enrolment, grades and attendance stay as they are. **Found while checking "retake the course
next year"** (for the owner): an enrolment is one per student and course, and a course code exists
once, so a student kept out stays enrolled in the same course: next year the teacher enters the new
grades there (a final exam taken again as a retake, todo 80), but the old year's absences and grades
stay with it and keep counting (the absence limit above all). A course made anew each year under its
own code has no such carry-over. Tests: `test_semester_archive_failed_kept_out.py` (both reasons, in
the preview and for one pair alone, and a run that leaves them enrolled with every record; all 3
failed on the old service, which archived all three students as passed).

**2026-11-24: an Excused day closes Rate as an Absent one does, and its saved ratings are cleared**
(todo 78 point 2; the owner that day: "an Excused day should close Rate the way Absent does, and
clear ratings already saved for that day"). Excused is an absence (todo 77 point 1), but the
Attendance page closed Rate and the participation ticks, and cleared the day's ratings, only for a
student marked Absent: a rating or a tick on an Excused day made it an attended day, so it took its
slice of Class Participation. Now a day is an absence when every period recorded is Absent or
Excused, mixed or not (`isAbsenceDay` in `utils/attendanceRate.ts`, the day's summary in
`features/attendance/utils/dayStatus.ts`): Rate is closed, the rating dialog says "Student is
marked Absent or Excused this day", and marking the day so (one student, or "mark all") clears its
ratings, which the autosave deletes on the server. A day with one attended period keeps Rate open.
The help ("How do I rate a student for the day?") and both user guides (section 6) say so. Tests:
`AttendanceExcusedCloseRate.test.tsx` (8: Excused all day, Absent and Excused, the dialog; 3 of them
failed on the old page, the other 5 pin what does not change), `attendanceRate.test.ts`. Tried in
Edge on a scratch server: a present student with a rating saved for the day, Excused clicked: Rate
closed, the autosave saved both periods Excused and the rating was gone from the server.

**2026-11-24: a retake is a Midterm or Final Exam grade the teacher marks as one, and it replaces
the earlier sitting** (todo 80, PR 497; the owner that morning, after the "by date" build misread old
grades: "teacher shall have the option to select the date exam was taken and also to select a
retake exam as an overwrite of the first final exam. After retake exam the first final exam should
not count in grading and the retake exam replaces it at the final grading. The same should happen
with a midterm retake"; kept from 2026-11-23: a retake of the final exam under 50 fails the course,
the grade still worked out and shown). **One database change:** migration `c7d4e2a9f1b6`, additive,
`grades.is_retake` (false for every grade stored, with a server default, so an older version keeps
working on a database that has it: its grades are no retakes). The by-date build (a course's final
exam date, migration `b8e3d5f7a2c4`) is dropped, never merged; its diff is kept in
`D:\tmp\todo80-held`.

- **The rule** (`AnalyticsService.counted_grades`): of a Midterm and of a Final, under any spelling,
  one grade counts: the retake when one is marked, whatever the dates, else the latest sitting, as
  since todo 77 point 2 (existing grades count as they did). `final_exam_retake` reports a counted
  Final that is a retake (`{date, percentage, failed}`); under 50 the course is failed, as with the
  ΜΙΕΕΚ absence limit: on the Grading page (a red warning and a badge, the final grade shown), the
  grade sheets (§ on screen and in the PDF, a column "Final exam retake" in Excel, the summary's
  count), Analytics (pass rate, failing courses, "needs attention"). A midterm retake only replaces.
- **The Grading page**: for a grade of either exam (by the rule's words, so a course's own
  «Τελική Εξέταση» too) "Date the exam was taken" (today unless changed; it stays for the next
  student's grade) and "Retake (replaces the earlier sitting)", cleared after each grade and on
  another student or course. An edit shows the grade's own day and mark; an undated grade stays
  undated (the held build's review: an edit dated it today). Grade History marks "Retake" and
  "Replaced by the retake: not counted".
- **The server**: only an exam's grade can be a retake (422 on any other, on create, bulk create and
  edit); a retake moved to another category loses the mark; the audit entry names it. The semester
  file carries the mark and an import keeps a retake beside the sitting it replaced (the mark is part
  of what identifies a grade: a retake usually has the same name and category); the grades file
  (Control Panel) reads `date_submitted` and `is_retake` (yes/true/1/«ναι»), refused on any other
  category or a wrong date, and its help names both.
- **Texts**: "an exam by its latest grade" became "by its retake, else its latest grade" in the
  grade sheets' notes (screen, PDF, Excel), the Weight hint, the no-rules note, both help answers
  (with how to enter a retake) and both user guides (sections 5, 7, 8).

Tests: `test_exam_retake_mark.py` (35: which sitting counts, the final grade with and without rules,
50 and 49.5, a midterm retake, the API's mark and its refusals, the audit entry, the grade sheets in
both languages and Excel, Analytics, a semester file both ways, the grades file, the migration up,
down and an older version's insert), `test_grade_sheets.py` (the summary's new count),
`GradingView.retakeMark.test.tsx` (10: the fields for both exams and a course's own name, the
payload, the mark cleared, an edit, an undated edit, the history marks, the failed retake), and the
held build's page tests that carry over (grade sheets page, Analytics, breakdown).

**2026-11-24: a semester file's attendance statuses are stored as the pages write them, and every
file names them in the Attendance page's words** (todo 78, points 1 and 3, PR 496, `b77b10a1b`; found by todo 77 point
1's review; no decision needed). Every page and the API take only "Present", "Absent", "Late",
"Excused", but the semester import (`routers_sessions._import_attendance`) stored the file's word
as written: a "late" counted as a Late in the server's figures and as nothing on the Attendance
page, which compares the word (no status button lit, unrecorded in its insights; an "absent" day
left Rate open), "Tardy" counted nowhere, an empty status was stored as one, and a null one failed
the whole import when it was written (`NOT NULL constraint failed: attendances.status`). Now the
import stores one of the four forms whatever the case and spacing
(`absence_limit_service.status_form`) and lists any other word among its errors ("Attendance #N:
status 'Tardy' is not one of Present, Absent, Late, Excused"), the row not stored and a stored row
kept as it was; a row with no status field is still a Present. The rows already stored are not
rewritten: the Attendance page reads a status whatever its case (`statusForm` in
`utils/attendanceRate.ts`, where the sheet is loaded), so a stored "late" lights Late, and as the
saved copy holds the same word the autosave sends nothing for it (with it, `countStatuses` no
longer takes a stored word that names an object's member, "constructor", for a column).
**Point 3:** the Export Center's files (the headers and every status cell) said «Παρόν»,
«Καθυστέρηση», «Δικαιολογημένη», the custom reports «Καθυστέρηση» for a Late or a Tardy, Analytics
«Δικαιολογημένη»; all say the Attendance page's «Παρών», «Απών», «Αργοπορία», «Δικαιολογημένος»
now. Tests: `test_attendance_import_status_forms.py` (16; 13 fail on the old import, the null
status among them), `test_attendance_status_words.py` (the server's words against the page's own
translation file; 5 fail on the old words), `useAttendanceSaveSync.test.ts` (a stored "late",
"Late ", "absent", "Tardy"; failed on the old page), `attendanceRate.test.ts` (the "constructor"
count failed on the old code), `attendanceStatusWords.test.ts` (Analytics and the reports against
the page; failed on the old Analytics word).

**2026-11-24: the page says which language it is in** (todo 76, PR 495, `d9ca22640`; found by todo 75 stage 3's review; no
decision needed). `index.html` says `lang="en"` and nothing changed it, so on a Greek page the
browser kept the accents of words written in capitals by CSS (`uppercase`, 48 places in 26 files:
"ΚΑΤΗΓΟΡΊΑ", "ΣΥΜΜΕΤΟΧΉ ΣΤΟ ΜΆΘΗΜΑ") and a screen reader read Greek with an English voice (WCAG
3.1.1). `LanguageProvider` now sets `<html lang>` to the language chosen, before the first paint
and at every switch (the supported code: a stored "el-GR" gives "el"). Nothing else needed
changing: the Greek texts hold no capitals typed with accents, and the code's `toUpperCase()` calls
are on English codes (statuses, file formats, the academic year's A/B). Tried in Edge 158: under
`lang="en"` CSS writes «Κατηγορία» as «ΚΑΤΗΓΟΡΊΑ», under `lang="el"` as «ΚΑΤΗΓΟΡΙΑ»; on the
sign-in page of the running frontend the switch sets "en" and "el" and the app's `uppercase`
class follows, a reload with Greek stored starts as "el", no page error.
`LanguageContext.test.tsx`: the stored language from the first render, the supported code, every
switch (3, all failed on the old code).

**2026-11-24: Monday's Dependabot batch merged** (the owner's word of 2026-11-22: wait for it).
#476 (`actions/create-github-app-token` 3.4.0), #477 (the pip group: FastAPI 0.165.0, SQLAlchemy
2.1.9, pydantic 2.14.4, ruff 0.17.6 and four more), #478 (pypdf `>=7.1.1`, tests only), #479 (the
npm group, 66 updates: TanStack Query 5.108, Vitest 5.1.1, Playwright 1.65.1, typescript-eslint
8.73, recharts 3.11 and others), each green on its own. On `fdb8c797b`, the last merge, CI passed
(backend 2,446 passed and 60 skipped, frontend 2,381 in 174 files) and E2E too (77 passed).
**#483 (TypeScript 6.0.3 -> 7.0.2) cannot merge:** `npm ci` fails, as every
typescript-eslint release (8.74.0, and the v8 alpha) wants `typescript <6.1.0`. **TypeScript 7.x is
ignored since 2026-11-24, 08:32 UTC**: the owner commented `@dependabot ignore this major version` on
#483, and Dependabot closed it ("I won't notify you about version 7.x.x again"). When
typescript-eslint takes TypeScript 7, comment `@dependabot unignore typescript` on an open Dependabot
pull request (or reopen #483) to have the updates offered again.
Locally `node_modules`, the root `.venv` and `src\backend\.venv` were brought up to the new
versions (`tsc` clean, the grading Vitest folder and a backend file pass). Playwright 1.65.1 wants
a newer bundled Chromium than the one downloaded here; Edge (`channel: 'msedge'`) runs meanwhile.

**2026-11-24: a final quiz or a final presentation is coursework, not the final exam** (todo 86, PR
494; found by todo 80's review; the owner's answer to todo 77 point 2's third review: only a name
that is just the exam counts the exam's one grade). The final grade's matching checked the exam
words before a quiz, participation and a presentation, so "Final Quiz", «Τελικό Τεστ», «Ενδιάμεσο
Τεστ», "Final Presentation" and «Τελική Παρουσίαση» were read as the exam: a rule of that name
took the exam's one grade, the exam's rule took the quiz's or the presentation's grade when it was
the later one, and with todo 80 such a grade could have been taken for a final exam retake. Now
the order is the observations, continuous assessment, a project, a lab, homework, a quiz,
participation, a presentation, the midterm, the final, attendance (`_RULE_STEMS`, the course
editor's `RULE_KEYWORDS`, and `grade_categories` for Analytics' grouping, where «διαγώνισμα» and
"test", which only it reads as a quiz, keep their place: «Τελικό Διαγώνισμα» stays a final).
**Final grades change** for courses with such rule names. `test_rule_category_matching.py` (the
names, and a "Final Quiz" rule beside the Final Exam: 64, was 40), `test_grade_categories.py`,
the shared table (66 names) on both sides; both user guides say the new order.

**2026-11-24: Analytics shows an inactive student's courses instead of failing** (todo 84, PR 493;
found by todo 77 point 3's review; no decision needed). A student who is no longer active has
their own course rows, but the class figures beside them count active students only, and the
rank looked their final grade up among those: `ValueError: 100.0 is not in list`, and the whole
student view answered 500. The rank is given now only to a student who is among the class figures;
an inactive one gets no rank, with the class average and the number ranked beside them.
`test_analytics_overview.py`: an inactive student's overview (500 on the old code).

**2026-11-24: a course import keeps the rule names and every rule** (todo 81, PR 492; found by
todo 77 point 2's third review; the owner: "Yes, keep names"). The course import
(`routers_imports._map_category` and `_translate_rules`, and a second copy of both inside the
templates import) renamed every rule by the first word it held and cut a closing bracket: the lab
templates' «Συνεχής Αξιολόγηση (Εκπόνηση εργασιών στο σπίτι και Ενδιάμεση Εξέταση)» became plain
"Continuous Assessment" (its midterm lost; point 2 counts the midterm of a course without a Midterm
rule there anyway), «Τελική Εργασία» "Assignments", «Ασκήσεις» "Exercises", «Θεωρητική Εξέταση»
"Exam"; and two rules that turned into one label were merged, the last weight kept («Θεωρητική
Εξέταση» 40 + «Πρακτική Εξέταση» 30 -> one "Exam" 30). Now a standard category is saved under the
course editor's name (`grade_categories.standard_key`: «Συμμετοχή στο Μάθημα» -> "Class
Participation"), any other name as written, its spaces tidied, and every rule is kept in its
order. Future imports only: courses already imported keep their rules. One copy of the helpers
serves both imports. `test_imports_upload.py`: a template course keeps its names and its four
rules (failed on the old import); the other import tests pass unchanged.

**2026-11-24: an edit moves a grade to another category or renames it** (todo 82, PR 491; found by
todo 77 point 2's third review; no decision needed). The Grading page's Edit sends the grade's
category and the assignment's name, and the server's `GradeUpdate` (schemas/grades.py) had neither,
so it dropped both without a word: a grade filed under the wrong category could not be moved to the
rule it belongs to, nor an assignment renamed. Both are taken now, the category stored as a new
grade's is (trimmed and title-cased, an empty one as none); an edit can rename an assignment but
never leave it without a name (422). `test_grades_router.py`: an edit moves a grade and renames it,
and an empty name is refused; both failed on the old schema.

**2026-11-23: a final grade no rule makes counts the Weight, an exam's latest sitting and the
absence penalty, and every page shows that one** (todo 77, point 3, PR 490; the owner that day:
"The final grade should use the Weight too", and, asked, both recommended answers: the course's
absence penalty comes off it, as the guide says it comes off every final grade; an exam counts its
latest grade only, with or without rules). Where no evaluation rule takes a student's grades (a
course without rules, or grades that match none of its rules) the pages disagreed: the Grading page
had no final grade ("No evaluation rules defined for this course") or 0, the results the Students
page fetches left the course out, and Analytics and the grade sheets showed the plain mean of the
grades (every grade once whatever its Weight, both sittings of an exam, no absence penalty). Now
the final-grade calculation itself (`AnalyticsService._calculate_final_grade_from_records`) gives
the mean there, of `AnalyticsService.counted_grades` (point 2's: a Midterm or Final by its latest
sitting alone, one midterm and one final per course whatever the grades are called): each grade as
often as its Weight says (none or 0 counts once); then the absence penalty, as under rules. It says
so (`grade_basis: "average"`); without rules and without a grade there is still none. Every page
takes that figure: the Grading page and the breakdown (a note where the empty category list was),
the results the Students page fetches (the course listed, its credits in the overall GPA),
Analytics, the grade sheets (the deductions column shows the penalty). A course without rules has
its category figures from the same grades: the grade sheet's Final Exam column and the Analytics
category show the sitting that counts, not the mean of both. The semester archive still records
only a final grade from rules that cover the whole course. **Final grades change** where no rule
takes the grades: a grade whose Weight is not 1, an exam with a retake, a course with an absence
penalty; the Grading page now has a grade there (none or 0 before). The help ("What does the Weight
of a grade do?", "How is the final grade calculated?"), both user guides, the grade sheets' notes
(screen, PDF, Excel) and Analytics' row notes say how.

Tests: `test_final_grade_without_rules.py` (19: the Weight, an exam's latest grade under two
spellings and as "Midterm 1" / "Midterm 2", an exam counted once whatever its stored weight, an
undated sitting, the penalty and its floor, rules that take none of the grades (beside an
Attendance rule, a rating, a forfeited share) and rules that take one, the same final grade on
five pages, the category figures and sheet, no share lost without a participation rule, no final
grade without a grade, the archive), the tests that pinned the plain
mean or the course left out (`test_grade_sheets.py`, `test_analytics_router.py`),
`GradingView.finalFromMean.test.tsx` (4, the note in English and Greek), `GradeBreakdownModal.test.tsx`
(2 more). 17 of the 19 new backend tests fail on point 2's code (the other two pin what does
not change); 16 of 16 mutants caught. Two reviews (the code and the texts) found: the mean
applied only when no rule counted anything, so an Attendance rule's records, a rating or a
forfeited Class Participation share made the grade instead of the student's grades (one Present
record turned a homework of 40 into 100); the categories sheet showed a midterm's first sitting
filed under another name; the Grading page said a share was lost where there is none; an exam's
stored Weight counted; texts that said otherwise than the code. All fixed; todo 84 found.

**2026-11-23: a rule finds its grades whatever the spelling, a lab is no homework, an exam
counts one grade, and continuous assessment takes the lesson's tasks** (todo 77, point 2, PR 489, merged as `bac28cb2d`, its checks green; the
owner on 2026-11-23: a rule named "Εργαστήρια" or "Εργαστηριακή Εργασία" "is wrongly matched as
homework by the final grade. The lab always happens in class, the matching should be reordered or
corrected properly", and, asked: compare Greek names without accents; a rule typed «Παρουσία» or
«Παρουσίες» is the Attendance rule; an Attendance rule under any spelling counts the attendance
records; Midterm and Final under any spelling take the latest grade. Asked again that evening,
after the second review: "There is only one official midterm per semester for each course. The second
midterm is only if the student missed the first one"; "there should no averaging any exam per
course"; "midterm exam and final exam are always unique single weights. homework, any other
exercise or any other assessment and task during the lesson's period, belongs to «Συνεχής
Αξιολόγηση»"; of the course editor, "Rename only standard names"; after the third review:
«Τελική Εργασία» and "Final Project" are coursework, not the final exam; "there is no course
without a midterm exam and a final exam in MIEEK"; a grade without a category counts nowhere; the
course importer keeps names too, todo 81). The final grade's
matching (`analytics_service.normalize_rule_category`) took the first stem it found anywhere in a
name, in a fixed order: "εργασ" (homework) before "εργαστηρ" (lab), so a lab rule took the
homework grades; "παρουσ" (attendance) caught "Παρουσίαση" (a presentation); accents counted
("Ασκήσεις" was no homework, "Θεωρητική Εξέταση" not "ΘΕΩΡΗΤΙΚΗ ΕΞΕΤΑΣΗ"); the Attendance rule
had to be spelled "attendance" or "παρουσία", and an exam one of eight spellings ("ΤΕΛΙΚΗ
ΕΞΕΤΑΣΗ" averaged a retake with the first sitting). Now names compare without case, accents or
punctuation; a stem counts at the start of a word only, as in stage 1's standard category list;
the order is the observations (their Greek labels too, read as Class Participation until now),
continuous assessment, a project, a lab (also "Εργαστ."), homework, the exams (coursework
first: «Τελική Εργασία» is homework, "Final Project" and "Mid-Term Project" projects), a quiz,
participation, a presentation (by stems past the "σ", so the genitive «Ποσοστό Παρουσίας» stays
attendance), attendance; "Mid-Term" is a midterm. **An exam counts one grade, its latest
sitting** (`AnalyticsService.counted_grades`), whatever its rules are called, plural ones
(«Ενδιάμεσες Εξετάσεις») and two rules of one kind («1η» and «2η Ενδιάμεση») included.
**Continuous assessment** (any rule named «Συνεχής Αξιολόγηση» or "Continuous Assessment", the
templates' «… (Εκπόνηση εργασιών στο σπίτι)» and «… και Ενδιάμεση Εξέταση)» too, which read as
homework and as a midterm) takes every graded task no other rule of the course takes (homework,
quizzes, projects, presentations, a course's own names, the grades filed under the Grading page's
«Συνεχής Αξιολόγηση» option), never Class Participation, attendance or a grade without a
category; a Midterm or Final goes there as its one grade only where the course has no rule of its
own for it (the lab templates AUT0201/0203/0204 hold the midterm in that rule, which the course
importer saves as plain "Continuous Assessment"). `grade_categories` (Analytics' grouping) reads
coursework before the exams too.
**Final grades change** for courses whose rule names were matched wrongly (a lab rule, a
presentation rule, an Attendance rule or an exam spelled otherwise, «Ασκήσεις», a name that held a
stem inside a word: "Συνεργασία", "Επεξεργασία Δεδομένων", a course's own name with other
accents), for an exam with two sittings under two rule names or a plural one, for a rule like
«Τελική Εργασία» or "Final Project" (now coursework, no longer the exam), and for every course with
a continuous rule where a grade no rule named was recorded, an imported lab course's midterm
among them (it now counts there). The grade sheets and Analytics follow, as they count what the final grade counts. **The
course editor (`categoryLabels.ts`) saves a name as a standard category only when it is one**, in
either language, as the app names it or in a common spelling, whatever the page's language («Εργαστήρια», «Παρουσίες»,
«Τελική Εξέταση»); any other name is kept as typed, so saving a course never changes what its
rules count (`getCanonicalCategory`; until then it saved a name as the category a keyword in it
named: both template rules «Συνεχής Αξιολόγηση (…)» became "Homework/Assignments", and its
Greek midterm keyword never matched, as it kept an accent the folded name has not). It tells a rule's kind (Class
Participation, Attendance, an observation) by the final grade's own keywords in the same order
(`getRuleKind`; one table of 60 names, `utils/__tests__/ruleNameCases.json`, is tested on both
sides, with the folding of the final grade). It saves «Παρουσία» and «Παρουσίες» as Attendance
(it saved them as Class Participation, which never counts attendance) and offers Attendance among
its suggestions. The Grading page lists a course's own rules under their own names (a standard
name in the page's language; "Exam" and "Exercises" no longer show as «Τελική Εξέταση» and
«Εργασία»), no longer offers the Attendance rule to file grades under (it has none of its own;
such a grade was averaged with the attended share), and keeps an edited grade's own category in
the box; the breakdown names Presentation and Quizzes in Greek too. **For the release notes:** a
«Παρουσία» rule saved before this was stored as Class Participation and shows as «Συμμετοχή στο
Μάθημα»; typing «Παρουσία» again makes it the Attendance rule. And a template course saved in the
editor before this has "Homework/Assignments" where the template had «Συνεχής Αξιολόγηση (…)»:
typing the name again makes it continuous assessment (both user guides say both, how a rule finds
its grades, the one counted sitting and continuous assessment).

Tests: `test_rule_category_matching.py` (128: the names, the shared table, and the final grade of
each case through the API); `test_grade_categories.py` (the same
genitive and abbreviation); `categoryLabels.test.ts` (the shared table, on the Greek and the
English page); `CoursesView.attendanceRule.test.tsx` (a save keeps the course's own names);
`GradingView.categoryList.test.tsx`; the Grading page's summary in Greek; the breakdown.
Three adversarial reviews that day: the first (four reviewers, a skeptic per finding) found the
editor ordering its keywords otherwise than the final grade; the second (three of four reviewers
before a PC restart) found that a save could still change grades and that the template rules lost
their meaning, which took the owner's answers above; the third (the code and the texts) found
«Τελική Εργασία» read as the exam, uncategorised grades in continuous assessment, the importer's
renaming (todo 81), grade edits that never reach the server (todo 82) and texts that
contradicted the code. Every held finding is fixed or decided by the owner. 69 of the new backend
tests fail on v1.18.80's matching; 20 of 20 mutants caught (the Attendance page's one-line call,
the same as the Grading page's, is accepted untested).

**2026-11-23: the gate's checkpoint reads a Greek file name in any console** (todo 79, PR 488, merged as `346256aa4`, its checks green; found that
day committing todo 77 point 1; no decision needed). COMMIT_READY ends by recording a fingerprint
of the tree it validated (`scripts/ENFORCE_COMMIT_READY_GUARD.ps1`), and the pre-commit hook
refuses a commit whose tree has another. `Get-TreeFingerprint` read git's paths in the console's
code page: in a new console on this PC (code page 737; a detached gate gets one)
"docs/user/ΟΔΗΓΟΣ_ΧΡΗΣΗΣ.md" came back garbled, was not found, and was recorded as deleted, its
content never hashed. A gate run there wrote a checkpoint that a commit from a UTF-8 console never
matched ("COMMIT BLOCKED: the code changed after it was validated", with nothing changed), and an
edit of the Greek guide after a gate in such a console would not have voided its checkpoint. It
now reads git's output in UTF-8 and gives the console its code page back, as COMMIT_READY's
`Get-MarkdownState` does since #395. `test_commit_ready_checkpoint_greek_names.py` (3, each
failed on the old guard) runs the guard in a console of its own: the same fingerprint whatever
the code page, a Greek-named file fingerprinted by its content, and named readably in the
checkpoint. The assistant's detached gate had set UTF-8 first since that day
(`D:\tmp\sms-tools\gate-guarded.ps1`, outside the repository).

**2026-11-23: a Late is attended on every page, and its number is shown where the teacher
evaluates** (todo 77, point 1, PR 487, merged as `e0ab34612`, its checks green; the owner that
day: "Late should not count as absent, but should
be referenced in a students attendance results in order to be considered in the teacher's final
evaluation", and Present + Late as the one meaning of attended). Until then the app had five
meanings of attended: the final grade's Attendance rule, the student summary, the dashboard, the
attendance statistics, the student report (whose per-course absences counted every period not
Present, a Late included) and the attendance exports counted Present alone; the Students page
and the Student Profile's outlook counted Present and Excused; the Profile's tile Present alone;
the admin metrics compared with a lower-case "present" that the stored "Present" never matched.
Now every rate counts Present and Late as attended, Absent and Excused as absences:
`absence_limit_service.ATTENDED_STATUSES` / `ABSENCE_STATUSES` / `is_attended` on the server (a
few counts add Present and Late themselves: the statistics, the exports, the per-course rates of
a student's attendance), `utils/attendanceRate.ts` in the browser. **Final grades change only where a course has
an "Attendance" rule and a student has a Late**: the rule counts it as attended. The number of
Lates is shown: a "Late" column on the grade sheets (course matrix and categories; screen, PDF
and Excel; once anyone has one, with a note), the periods by status in the Grading page's
final-grade summary and in the Profile's breakdown (also for a course without rules), under the
attendance rate in Analytics (each course of a student, each student at risk, each course of the
class view), and in the absence limits of the Attendance page. The student performance report
lists the Lates and the Excused beside its rate (screen, PDF and CSV; per course too), and on
screen puts the periods attended beside the rate; it says periods, not days, as the rest of the
app (a record is one teaching period, and a day can have several): "75% (3/4 periods
attended)", "Periods recorded". The Students page card's "Absences" are Absent and Excused, as
the rate under them, and its counts and the Profile's take a status whatever its case. The help
("Does attendance change the final grade?") and both user guides say so. Also fixed on the grade
sheets page: a category zeroed for absences, a failing final grade and a failing percentage
printed grey, not red (the colour race stage 3 found on Analytics).

Tests: `test_late_is_attended.py` (13; 11 failed on the old code, the other two guard that a
sheet without a Late has no such column and that the Late column takes no room English headers
need); `test_attendance_router`'s statistics now 80 % (4 of 5; it was 60 %); frontend: the rate
helper, the Students page (its rate, its absences tile with the real card) and the Profile, the
sheets' column, averages row and red, the Grading page's summary and the breakdown, the report,
the limits panel and Analytics, in English and Greek where the words matter, with the zeros a
student without a Late gets as well as an older server's missing fields. Each of 7 mutations of
the page changes and 39 of the reviews' fixes is caught. CI's whole-suite run then found that
the report's and the admin metrics' caches carried one test's answers to the next (each test's
database starts its ids at 1 again): `conftest.py` empties them around every test now.

Review: two adversarial passes before the PR, each with four reviewers (first on completeness,
the figures, the pages and a ΜΙΕΕΚ teacher's eye; then on the fixes, the pages, the teacher's
eye again and the tests and documents) and a skeptic per finding.
- **First pass:** 14 findings, none refuted. Fixed: the four held (the Grading page's own
  summary did not name the Lates, one of the four places the owner named, only the Profile's
  breakdown did; the report read "75 % (1/4 days)", its rate counting the Lates and the days
  beside it not, and its PDF and CSV listed neither the Lates nor the Excused; the Students page
  card counted Absent alone as "Absences" over a rate that counts Excused as an absence; the
  Greek PDF printed "Αργοπορί" / "ες" in a 14 mm column, with a test that every word of a fixed
  column's header fits) and six of the rest: the counts for a course without rules, the counts
  whatever the case, "Δικαιολογημένος" and "αργοπορίες" as the Attendance page says them, one
  Late in the singular, the one-assessment sheet's red, and the tests that did not pin the
  zeroed cell's red and the averages row.
- **Second pass, on the fixes:** 13 findings, one refuted. Fixed: the five held (the report
  called periods "days", "(5/8 days)" for four lesson days; the Late column is 16 mm in Greek
  only, since at 16 in English its 2 mm split long value headers for nothing, "Late" fits 14;
  in Excel it is 12 wide, as at 10 Excel too broke "Αργοπορίες"; the zeros this server sends
  for a student without a Late were never tested, only an older server's missing fields; and a
  sentence of todo 78, now in part 5 of the archive, was false) and five more: the Grading test waited on a percentage
  the rules card shows too, the Greek late count of Analytics and the limits help word had no
  test, the metrics fields still said "Present records", and the plan quoted the help and the
  metrics fix wrongly. Not fixed: a newer phone app on an older server shows the old server's
  rate beside the new count of periods attended (the owner updates both the same day, and the
  other way round is as contradictory and cannot be fixed here); the Greek words of an
  attendance export no page offers (todo 78).
- Left for todo 78: a status a semester file brings in another case or with spaces, Excused
  days the Attendance page still lets a teacher rate (the owner's call), the exports' Greek
  status words; and for todo 77 point 2: the Greek help names a «Παρουσία» rule, which the
  course editor saves as Class Participation until then.

**2026-11-23: Analytics by category, whatever the course** (todo 75 stage 3, PR 486, merged as
`c4d44e030`, its checks green). The Analytics page
(Dashboard → Analytics) now diagnoses by grading category across courses. A course's own
category names fold into the standard list of stage 1 (`grade_categories.group_key`), so
"Εργαστήριο" in one course and "Lab Work" in another are one category.
- **Student view, "Strengths and difficulties by category":** the student's average in each
  category over all their courses against the class's average in the same courses, the
  difference, a bar, each course's own figure with its mark, and the strengths and difficulties
  named in a line above. A course chosen narrows it to that course's figures and marks. A student
  whose only graded category was lost to absences is told so, not "nothing graded", and so is
  one whose grades are all outside a course's rules (that course's row now says "grades outside
  the evaluation rules", not "no evaluation rules"); a server older than this shows no such
  section (the phone app can be newer than its server).
- **Class view, "Students by category":** each student's average per category over their
  courses in the selection, marked against the average of the same courses among the selection's
  students (a student in a hard course is not held to an easy one's average), the students with
  the most difficulties first; under each figure its difference from that average, on screen and
  not only on hover; a bottom row with the students' own average. A name opens the student (in
  the chosen course, if one is chosen; the focus goes to the student picker). A line says how
  many of the selection's students have nothing counted yet (they have no row). Then "Courses
  by category", each course's class average per category. On a phone the names, categories and
  courses stay in view while the tables scroll.
- **The figures are what the final grade counts.** A course with weighted rules counts its rules,
  for every student (as its category sheet): the averages of the final grade's breakdown, an
  exam by its latest grade, daily ratings in their rule, two rules of one kind by their weights.
  Class Participation is the share kept after the observations ticked in Attendance, worked out
  from the ticks themselves, with one scale per course (the owner, 2026-11-23): where anyone is
  rated, only the rated have a figure, the rating less the ticks, exactly what the final grade
  counts; where nobody is rated but ticks are used, every student present counts from the whole
  share less the ticks (the 2026-10-13 rule: the rest is credit for presence), a figure that can
  be a difficulty, never a strength, and is never compared with a rating. A category lost to
  absences is left out; a grade outside the rules does not count. Without rules: each
  category's weighted mean of its grades, as percentages of their maximum. A grade without a
  category is "Χωρίς κατηγορία" / "Uncategorized"; another course's own name is shown as most of
  its grades spell it. Every figure is sent and judged as shown, to one decimal with a half up.
- **The marks:** under 50 a difficulty and 85 or more a strength, whatever the class; in
  between, 10 points under or over the class decide. Attendance, and participation from presence
  alone, can be a difficulty, never a strength (85 to 90 % attendance is already past the 10 %
  participation limit). A mark is never colour alone: a badge with
  its word, or ▼ / ▲ with the word for screen readers; the strengths read at 9:1 in ΜΙΕΕΚ Dark
  too (they were dark green on black, 2.6:1).
- **Server:** `categories` in `GET /analytics/overview` and `GET /analytics/student/{id}/overview`,
  whose course rows gain `has_rules`; the final-grade calculation's result gains
  `participation_share` (no grade changes).
- Also fixed on that page: colours written as a second class on a cell never showed, since
  Tailwind emits colours alphabetically and the grey won (a failing final grade printed grey).

**Adversarial review before the PR, two passes.** The first: six reviewers (the figures, the
categories, the page, integration, the tests, a teacher's eye), then two skeptics per finding
(is it real, is it worth fixing now): 33 findings, none shown false, 15 held by both skeptics, 18
real but judged not worth fixing by one. Fixed: the 15, and of the 18 the one-course titles, the
selection named in the help, two rules of one kind by their weights, the levels first, a name
keeping the chosen course, the row headers and focus, the spelling of a name, the Greek wording.
The worst: participation ignored the observation ticks, so a student ticked "No participation"
day after day could show 90 % and a Strength (or no row, unrated); a type error that fails the
gate and CI; marks judged at two decimals beside figures shown at one, so "80.0 % | 70.0 % |
+10.0" stood unmarked under a legend that says 10 points; the reference a mark was judged
against only in a tooltip, never on a phone. Kept as they are, with reasons: two rules of one
kind stay one category within a course (no ΜΙΕΕΚ course in `templates/courses` folds two rules);
the tie order by first name (the at-risk list above does the same); the cost at 300 students
(about 6 ms per Dashboard at the real size). Three questions that change final grades went to the
owner and are todo 77; the page's language is todo 76. The second pass, on the fixes: four
reviewers (the figures, integration, the page, a teacher's eye) and a skeptic per finding: 9
findings, none refuted, 6 held and 3 real but not urgent, all fixed but the one todo 77 settles
(without rules a category weighs the grades by their Weight, the final grade not yet). The worst:
an unrated share inherited the final grade's floor, so a student ticked "No participation" with
nothing graded yet showed 100 and a Strength; unrated 100s for presence raised the class average
a rated student was judged against (the owner chose one scale per course); Attendance at 88 %,
already past the participation limit, a Strength; a tenth lost to float noise (16.99/20 shown
84.9); the score bar gone in ΜΙΕΕΚ Dark (its "bg-slate-50" rule also catches bg-slate-500).

Tests: `test_analytics_categories.py` (50; on the reviewed code 21 failed after the first pass
and 12 after the second, and each of 20 mutations of the fixes is caught),
`AnalyticsCategories.test.tsx` (13), `AnalyticsDashboard.test.tsx` (14, its fixtures now carry
categories, so the English and Greek check covers them), the i18n key scan now covers the
Analytics components; each of 20 mutations of the page's fixes is caught. Checked in a browser
against a backend on a throwaway SQLite (never the shared database), as a teacher, in Greek and
English, light and ΜΙΕΕΚ Dark, desktop and 390 px: three ticks took a student's participation in
a course from 80.0 to 35.0 (a difficulty), what the calculation's breakdown gives; 25 of 25
checks, no failed request and no console error.

**2026-11-23: grade sheets, the page** (todo 75 stage 2, PR 485, merged as `d6d5230d6`, its
checks green). `#/operations/reports/grade-sheets`:
a course, the kind of sheet (one assessment, every assessment, by category) and, for one
assessment, which (the newest unless the address names one the course has; each listed with
its dates, first to last), then the sheet on screen with the printed sheet's columns, marks and
notes, the course named on it, and "PDF to print" / "Excel" in the page's language. The course,
kind and assessment live in the address, so a link opens a sheet and a reload keeps it. Only the
sheet the controls name is ever shown or downloaded: while the next loads, the previous one
(perhaps another course's) is not on screen, and an answer or a list of assessments for a choice
no longer made is ignored. A failure says so with "Try again". Dates follow the date format of
Utils → Settings. The way in is one click from three places: a card first in Utils → Reports, a
"Grade sheet" link beside "Print/Export Report" on the Grading page (the selected course), and
under each course of the Analytics class view (its category sheet). The page has no background
of its own and its controls and sheet are white cards, as Analytics, so it reads in the dark
theme; on a wide sheet the surname stays in view while the columns scroll; on a phone the
pickers fit. The advanced report builder is linked from the page. One server change: a raw
score is rounded in the JSON as every other figure, so a score like 8.125 reads 8.12 on the page
and in the PDF alike.

**Adversarial review before the PR:** four reviewers (state, fidelity to the PDF, integration,
tests) and two skeptics per finding: 19 findings, 17 held (11 once merged), all fixed. The
worst: the previous sheet stayed on screen, downloadable as the next, while the next loaded; a
course change could open the old course's assessment key in the new course; a failed list of
assessments hid the two sheets that do not need it. Tests: `GradeSheetsPage.test.tsx` (20),
`gradeSheetsAPI.test.ts` (3), `test_grade_sheets.py` (31); each test aimed at a fix fails when
the fix is undone (9 mutations). Checked in a browser against a backend on a throwaway SQLite
(never the shared database) as a teacher, in Greek and English: the three kinds on a course with
two exam rules, a re-sit, a score out of 100, a student over the absence limit and one who lost
participation, a course without rules and one with 18 assessments, the PDF download, the three
ways in, a 360 px screen and the dark theme; no failed request and no console error.

**2026-11-23: grade sheets, the server side** (todo 75 stage 1, PR 484, merged as `7672ecb05`,
its checks green). Three sheets of one
course list every student of it A to Z by surname (Greek accents ignored), with the registration
number: the students the Analytics page counts, live enrollments of active students.
- **One assessment:** score, out of, percentage. A student not graded has an empty score. With
  several grades the latest counts (the latest date handed in, then the latest entry: the final
  grade's order for an exam), and the remarks column says how many. A score out of another
  maximum than the assessment's is printed as "75 / 100". Class figures under the table.
- **Every assessment:** one column each (percentages), then the final grade. Two assessments of
  one name under different categories print the category beside the name.
- **By category:** one column per evaluation rule, under the rule's own name and the weight the
  final grade gives it, holding the average the final grade counts. A cell the final grade
  zeroed for absences is marked (the calculation's own flag, so never an Attendance rule or a
  course without rules), and the points it subtracts after weighting (participation
  observations, the penalty per absence, never more than the grade had) get a Deductions column.
  A course without rules: one column per category of its grades.

The final grade is the Analytics page's. A student over the absence limit is marked and counted
as failed, whatever the grade, and the notes under the table say where each final grade came
from (the rules, or the mean of the grades). The routes are
`GET /api/v1/grade-sheets/course/{id}/assessments`, `GET /api/v1/grade-sheets/course/{id}?kind=...`
and `.../export/pdf|excel`, all `reports:generate`. The PDF is in Greek or English, A4, landscape
when the columns would be narrow, and a sheet wider than the page prints in column groups that
each repeat the students and the final grade. It carries the signed-in teacher's name and a line
to sign; a double name too long for its column breaks at its hyphen. Excel says in columns what
the PDF says with marks (a category zeroed for absences is the number 0 shown as "0 (absences)"),
and the file name names the assessment in Latin letters. An assessment is the grades with the
same name and category. Names are compared without case, accents or extra spaces, but "C++
Project" is not "C Project"; categories by their exact standard name, so "Lab Work" and
"Εργαστήριο" are one while a "Τελική" under "Θεωρητική Εξέταση" and one under "Πρακτική
Εξέταση" are two, as for the final grade. The new `services/grade_categories.py` folds category
names (English or Greek, any accents) into one list of eleven (a generic Exam and Attendance
beside the grading form's names; "Mid-Term" is a midterm) for comparing across courses
(`group_key`); within a course the sheets use `exact_key`. It never calculates a final grade,
and a name is translated on a sheet only when it is exactly a standard name.

Changes outside the sheets, all found by the reviews below:
- **The final grade's exam rule:** a grade without date_submitted now counts as the oldest
  (`date.min`). The stand-in was the text "1970-01-01", so an exam with one dated and one undated
  grade raised TypeError and answered 500 on the Analytics page too. No grade that computed
  before changes. The calculation's category matching moved to module level as it was
  (`normalize_rule_category`), for the sheets to use, and its result gains
  `absence_deduction_applied`, what the penalty took from a grade that stops at 0.
- **The Analytics page's pass/fail** is judged on the final grade as shown (2 decimals): a plain
  mean of 33.33 % and 66.67 % is a hair under 50 in floating point and was shown as 50 but
  counted as failing.
- **`optional_signed_in_user`, `may_see_health_data` and `health_data_access`** are plain
  functions now, so FastAPI runs their account read in a worker thread instead of on the event
  loop (the lesson log, student notes and the health-data checks use them too).

**Review before the PR, two adversarial passes.** The first: six reviewers, one angle each (the
figures against the final grade, the categories, the routes, the PDF and Excel, unusual data,
the tests and docs), then two or three skeptics per finding trying to refute it: 44 findings, 43
held, 16 once merged, all fixed. The tests that prove them failed on the reviewed code (18 of
`test_grade_sheets.py`, 16 of `test_grade_categories.py`); the two regression guards
(accent-insensitive order, the latest by date) failed on the reviewer's mutations. The second
pass, on the fixes: 11 findings, 9 held by both skeptics, all fixed (the two exam rules above,
the 50 counted as failed, "nothing graded" printed over final grades from daily ratings, the
floor, Excel notes naming marks no cell carries, file names, a note that claimed every exam
column held its latest grade, the Excel zero as text, the names cut mid-word); each new test
fails when its fix is undone. Tests: `test_grade_categories.py` (55), `test_grade_sheets.py`
(30). The page is stage 2.

**2026-11-22: the gate and CI lint `scripts/` as well** (PR 475, merged as `c0e494abc`, its
checks green; the owner, offered it after todo 73: "do both options"). `scripts/` holds tools that CI and the releases run (the load
test, the SARIF merge, the backup checks), and neither `COMMIT_READY.ps1` nor CI's "Backend
Linting (Python)" job looked there: the load test of todo 73 asked for nothing but `POST /GET`
from 2026-06-04 (`03f5d3bd1`) until that day, unnoticed. Now the gate has a step "Scripts: Ruff Linting" after the backend's, with
the same `config/ruff.toml` (and `--fix` under `-AutoFix`; skipped when `-Target` names what to
check), and the CI job a step "Run Ruff on scripts/". With the backend's rules the 31 files had
7 findings, all fixed here: an unused import in `consolidate-sarif.py`, five f-strings without a
placeholder and an unused variable (the two files). Ruff's default rules find more (blind
`except Exception`, `utcnow()`); the repository's rules leave those out for the backend too.
Tests: `test_scripts_folder_is_linted.py` (2; both fail on the old gate and workflow).

**2026-11-22: the gate runs the markdownlint version the lockfile pins, and never waits at a
prompt** (PR 474, merged as `526112f83`, CI and E2E green on `main`; found that day, no
decision needed). `COMMIT_READY.ps1` ran a bare
`npx markdownlint-cli`. On a PC without the root `node_modules` (this one: `npm install` is not
run in the root) npx then asks the registry for the newest release, and when that one is not
in its cache it asks "Need to install ... Ok to proceed?" on a console nobody sees. On
2026-11-22, the day 0.50.1 came out, the gate stood still there until its watchdog stopped it,
and every gate of that day needed a junction to a cached copy. Now the gate reads the version
from `package-lock.json` (0.49.1, the one `package.json` asks for; Dependabot's updates of it
are followed) and runs `npx --yes markdownlint-cli@<version>`: fetched once without a question,
then taken from the cache. A lockfile without the entry gives the plain name, still with
`--yes`. The two passes share one list of arguments instead of eight spelled-out calls. 0.49.1
finds this tree clean, as 0.50.0 did. Tests: `test_gate_markdownlint_pinned.py` (3; all fail on
the old gate), and the gate of this PR itself ran without the junction.

**2026-11-22: CI's load test sends real requests, and its failure shows** (PR 473, merged as
`44865b2cf`, CI green; its first run on `main`: 2,396 requests, none failed; todo 73, which
needed no decision). `scripts/run_load_tests.py`, run by the job "Load & Performance
Tests" on every push to `main`, unpacked its (method, path) pairs the wrong way round
(`endpoint, method = ...`), so every request was a POST to `/GET`: all 2,406 failed in about
3 ms each. Several paths were not routes either (`/api/v1/students/search`,
`/api/v1/reports/grades`, `/api/v1/users`, `/api/v1/audit`, a `POST /api/v1/grades` with an
empty body, and a "student" user whose `/students/me/...` pages never existed), and it signed in
with a password the seed does not set. The step ended in `|| echo`, so the job stayed green.
Now the pairs are read in the right order from one list per kind of user, three teachers to
one administrator (the application has no other role): only routes the application has, all
reads; the sign-in uses the account `seed_e2e_data.py` creates; the report gives each failing
request's HTTP status; the step fails when more than 2 % of the requests fail (on a pull
request the job's `continue-on-error` still lets the pipeline go on, on `main` it shows); the
unused `pip install locust` is gone. The job runs only on `main`, so it was run here the way
CI runs it (a SQLite file, the migrations, the E2E seed, the same settings, 50 users for 60 s):
the old script 2,406 requests, all failed, exit 1, exactly as in CI; the new one 2,239
requests, none failed, `/health` the slowest (95th percentile 676 ms). Tests:
`test_load_test_script.py` (4: every request a route of the application, for both kinds of
user; a user signs in with the seeded account and sends GETs to its own paths; the CI step
keeps the exit code); all four fail on the old script and workflow.

**2026-11-22: the startup display shows every stage, also on a busy PC** (PR 472, merged as
`5edb4059f`, CI green; todo 74, which needed no decision). `STARTUP_STATUS.ps1`, which `NATIVE.ps1` runs while the backend
starts, looks at the log every 400 ms and showed only the newest stage it found. When one look
took longer than a stage (a busy PC), the stage in between was never shown, and those logged
just before `/health` answered were never shown at all; a gate failed on that on 2026-11-22.
Now each stage begun since the last look is shown, in order, when there is evidence of it (its
line in the log, or the reload worker seen), and each takes its start from its log line, so
the times are those of the backend's own log; the stages logged since the last look come
before "Backend ready". The first look still starts at the stage it finds (what came before
was not watched). Tests: `test_stages_begun_between_two_looks_are_all_shown`, twice: the
stand-in backend writes its four startup lines in one write, then answers `/health` 2 s later
or at once; both fail on the old script every time (it showed only "Checking database
migrations", or no stage). The file passed three runs in a row.

### In v1.18.80

**2026-11-22: the Updates panel says what went wrong in the page's language** (PR 471, merged
as `0fdee9560`, CI green and E2E 77 passed; the rest of todo 66, which needed no decision). The body of a failure was the server's English text
(the job's failures had no message keys), and the Docker host task's texts were shown as they
came. Now every failure of the update job carries a reason (`failure_reason`, one of twelve in
`maintenance.FAILURE_REASONS`: the release unreadable or invalid, nothing newer, no installer,
no SHA-256, a SHA-256 that differs, cancelled at UAC, an installer that would not start, the
host task's trigger or the host task itself failing, a job the server no longer knows, and an
unexpected error), and the panel says it in English or Greek with the server's text below as
"Technical detail". A start the server refuses is named by the `message_key` it already sent
(Docker without the host task, a developer copy, not Windows, the trigger not written). A
finished Docker update says "Updated to 1.18.80: SMS has started again with the new version",
one that found nothing newer says so, and the phases in the panel and its timeline are named
("Rebuilding the container", "Failed on the host"); the timeline's lines keep the server's own
words. A test reads `maintenance.py` and `update-watcher.ps1` and fails when a reason, a
refusal or a phase has no sentence in either language. Tests: four maintenance tests
(`failure_reason` of a declined UAC, a missing SHA-256, an unknown job and a failed host task,
and the closed list) and `UpdatesPanel.failures.test.tsx` (6; the five about the page fail on
the old panel).

**2026-11-22: SMS Lite counts a page in the background as open, for up to 5 hours** (PR 470,
merged as `3f001354a`, CI green and E2E 77 passed, run by hand: the label at creation left it
skipped; todo 67, the owner's choice of that day: "set 5 hours open"). Every page beat every 10 s and Lite
exited 90 s after the last beat; a browser can slow down or freeze a page in the background
(Edge does both), and a frozen page sends nothing, so Lite stopped under a page that was still
open (2026-11-21, 15:25:35). Now each beat carries the page's own id and its state: the page
beats "hidden" at once as it goes into the background (with `keepalive`, so it arrives even if
the browser freezes the page right after; also on the browser's `freeze` event), and "closed"
when the tab or the browser is closed (not when it is kept for Back). Lite keeps a deadline per
page: 90 s for a visible one, 5 hours for one in the background; a known page that closes ends
there, and Lite exits 30 s later unless another page beats (a reload beats in time). A page of
an older version (no id) keeps the 90 s rule, a "closed" for an id Lite does not know changes
nothing (the endpoint answers the LAN without a sign-in), and Logout's 30 s exit is untouched.
When Lite stops answering all the same, the connection banner says "SMS Lite is not answering.
If it was closed, start it again from its icon; this page reconnects by itself." The endpoints
and the middleware moved out of `main()` into `_add_lite_lifecycle(app)` so tests can mount
them. Not reproduced: an Edge driven by Playwright keeps every page visible and never freezes
it, even minimized; there, the "closed" beat of a closing page arrived. Tests:
`test_lite_background_pages.py` (7), `useLiteHeartbeat.test.ts` (4 new) and
`BackendStatusBanner.test.tsx` (2); they fail on the old code.

**2026-11-22: attendance recorded where the schedule no longer has a lesson is shown** (PR
469, merged as `caa63437e`, CI green and E2E 77 passed; todo 72, which needed no decision beyond
the wording). The Attendance sheet showed only the
periods today's schedule gives a date, so when a day lost a period, the absences already
recorded in it vanished from the sheet while still counting in the absence limits; and a past
date on a weekday the course no longer has was greyed out in the calendar, although its records
were there. Now the sheet shows every period that holds a record on the date, those outside the
schedule labelled "Period 3 (outside the schedule)", with a note above the list that they still
count; and the calendar opens a date with records on such a weekday, in amber, with its own line
in the legend. A day without lessons and without records stays closed. The logic is in
`features/attendance/utils/outsideSchedule.ts`. Tests: `outsideSchedule.test.ts` (3) and
`AttendanceOutsideSchedule.test.tsx` (3; the two about the calendar date and the period label
fail on the old components).

**2026-11-22: a schedule changed in the middle of a semester keeps the weeks already taught**
(PR 468, merged as `604fbc12c`, CI green and E2E 77 passed; todo 71, the owner's choice of that
day: "go with your recommendation for 71";
**migration `f4c2a8d6e1b3`**, additive: one nullable column). A course's absence total was always
its periods per week × 14, so going from 2 to 3 periods in week 8 made it 42 for the whole
semester. A course now keeps its own total, `courses.semester_periods`, empty for every course
(empty: periods per week × 14, as before). When the periods per week change in a course that
has attendance, todo 69's dialog asks from when: "From week N" (N is the week today is in,
counted from the week of the first recorded lesson; it can be changed), so the weeks before
N keep the count they were taught with (2 → 3 from week 8: 7 × 2 + 7 × 3 = 35; a later 3 → 1 from
week 11 gives 27, each change counting the remaining weeks again), or "It was wrong from the
start" (a correction: the whole semester at the new number, the kept total cleared). Each
answer asks the server again, so the totals and the students shown are those the save gives;
`PUT /courses/{id}` takes `schedule_change_from_week` (a week outside the semester is refused).
A change of the periods without a week (an API call, a course import) is a correction. Edit
Course has a "Periods in the semester" box for a total the curriculum fixes (empty: none).
The total goes into the audit entry, the session export and its import; every page that shows
absence limits takes them from the server, so all follow. Tests: `test_semester_periods.py`
(14), three new dialog tests and three for Edit Course (the six fail on the code before);
`test_unmapped_legacy_columns.py` now inserts its v1.18.56 course by the columns given (today's
model maps the new column, which that revision does not have).

**2026-11-22: a save that changes a course's absence limits shows what it does first** (PR
467, merged as `f06d436b7`; todo 69, which needed no decision beyond the wording; CI green, E2E
77 passed). A course's absence total is its
periods per week times 14, for the whole semester, past weeks included, and nothing showed
what a new period count (or a new fail or participation limit) did before it was saved. Now
the Courses page asks the server first (`POST /courses/{id}/schedule-change-preview`,
read-only: the totals before and after, and the enrolled students whose status or
Class Participation share would change, by name), whenever a save changes the periods or a
limit. When the limits change and the course has students, a dialog shows periods per week,
periods in the semester, absences allowed before failing and before the participation share is
lost, before → after, and each student whose status changes ("Sufficient → Insufficient
(failed)", "Participation counts → Participation lost"); it saves only after "Save the new
schedule". A check that cannot be made saves nothing and says so. The Edit Course dialog has
no schedule fields (it sends the stored values back), so it cannot change the periods. A
course import that changes the periods of a course with attendance now says so in its result
("warning: AUD101: periods per week 3 -> 2; ..."). Tests: `test_schedule_change_preview.py`
(5) and `CoursesView.scheduleChange.test.tsx` (5; the 3 about the dialog fail on the old page).

**2026-11-22: a change to a course is in the audit log, with what was there before** (PR 466,
merged as `39db1ff94`; todo 70, which needed no decision; CI green, E2E 77 passed). `PUT /courses/{id}` and `PUT /courses/{id}/evaluation-rules`
wrote no entry, so a teacher's new schedule (which sets every student's absence limits) left no
trace of the old one or of who saved it. Each change now writes one entry (`update`, resource
`course`, operation `update_course`) with the changed fields and their old and new values; the
Edit Course dialog sends the whole course back, so the fields whose value did not change are
left out, and a save that changes nothing writes no entry. A failure to write the entry never
fails the save. The Audit Log page shows such an entry as "Changed the course AUD101" with one
line per field, before → after: a schedule by day, time and periods ("Monday 08:00 ×2,
Thursday 10:00 ×1"), rules by category and weight, in both languages. Tests:
`test_course_change_audit.py` (4; all fail on the old router: no entry is written), a new test
in `AuditLogPanel.test.tsx` (fails on the old page), and the page's check that every operation
the server writes has its sentence now reads `routers_courses.py` too.

**2026-11-21: every backup of the cloud VM is also copied to Oracle Object Storage** (PR 465,
merged as `94f2b9cfc`; todo 55, now in part 5 of the archive; the owner: "set up the backup
copies to Object Storage"; CI green, the six tests of the script passed on Ubuntu). In the console the owner
made a private bucket `sms-backups` (Always Free, 20 GB), a write-only pre-authenticated
request for it (it can add files, not read, list or delete them; it expires on 31 December
2027), a retention rule `keep-one-year` (365 days, not locked) and a healthchecks.io check
"sms offsite backup" (period 1 day, grace 12 hours). The new
`infra/docker/cloud/offsite-backup/sms-offsite-backup.sh`, run every 6 hours by a systemd timer,
sends each `*.enc` backup it has not sent before with a `Content-MD5` header, lists what it
sent in `/var/lib/sms-offsite-backup/uploaded.txt`, and pings the check, or its `/fail`
address after a failed upload (that file is tried again next time). The backup key is never
sent. The request's address and the ping address are only in `/etc/sms-offsite-backup.env` on
the VM (root, 600), never in the repository. Installed by hand on the VM the same night (its
checkout follows the release tags): the first run copied the 8 backups there, none failed,
and the check went green. Sent again once after the retention rule existed, a copied backup
got HTTP 403 `RetentionRuleViolation`; the script counts that answer as "already there", so
a lost list (a rebuilt VM) raises no alarm, and any other refusal stays a failure with
Oracle's message in the log. Tests: `test_cloud_offsite_backup_sh.py`, Linux only (CI); run
on the VM with a stand-in for pytest: 6 passed, and the 2 tests of the refusal fail on the
first version. After the merge the VM got the merged script (script, service and timer equal
to the repository's by SHA-256; a run: 0 copied, 0 already there, 0 failed). Runbook: "Copies in Oracle Object Storage" in
`docs/deployment/CLOUD_HOST_ORACLE.md`.

**2026-11-21: the Docker host task's rebuild starts from "C:\Program Files\SMS"** (PR 464,
merged as `4a2e8274a`; todo 40; the owner: "continue with the fix PR"; CI green). Found by the first update from the page (todo 40):
the task ran the v1.18.79 installer, then `DOCKER.ps1 -Update` exited with code 64.
`update-watcher.ps1` handed script paths to `Start-Process -ArgumentList` unquoted, and
`Start-Process` joins that list with spaces and quotes nothing, so
`C:\Program Files\SMS\DOCKER.ps1` reached PowerShell as `-File C:\Program` (reproduced with
Windows PowerShell 5.1 and pwsh 7.7: 64 unquoted, 0 quoted). The same unquoted path restarted
the watcher after an update and started it (`-Start`). All three are quoted now
(`ConvertTo-QuotedArgument`). Tests: `test_rebuild_runs_from_a_folder_with_a_space_in_its_name`
really starts a stand-in `DOCKER.ps1` from `…\Program Files\SMS` and fails on the old script
with the same `bridge_failed`; `test_every_script_path_handed_to_start_process_is_quoted`; the
existing test had pinned the unquoted form. **The next update from the page (v1.18.79 to
v1.18.80) still stops at the rebuild:** the task that runs it is the v1.18.79 copy already in
memory, so SMS is then started from SMS Manager, as on 2026-11-21. From v1.18.80 on, the task
finishes by itself.

### In v1.18.79

**2026-11-21: the Control Panel on the System page reads in the dark theme** (PR 463, merged as
`b0254d674`; todo 66; the owner: "fix the dark theme container too"; CI green: backend 2,073
passed and 56 skipped, frontend 2,100, E2E 77 passed, started by hand). In the dark theme of the default appearance
the app shows white cards on a dark page (the Dashboard's, the System page's own), and the
Control Panel's container there stayed white too. But its text turned light and its tabs'
`dark:` colours (dark backgrounds, pale text) still applied, so every tab had unreadable parts.
Instead of redrawing eight tabs in dark colours, the embedded Control Panel is now a "light
island":
- `index.css` defines the dark variant as `&:is(.dark *):not(:where(.light-island,
  .light-island *))`; `:where` adds no specificity, so the cascade elsewhere is unchanged.
- The two hand-written `dark:divide-*` rules of `styles/tailwind3-compat.css` got the same
  exclusion (they bypassed the variant: the Ports dividers stayed dark).
- The container carries the class, and its `dark:text-gray-100` is gone.

Inside it the light colours apply in both themes, like the page's other cards; the standalone
layout and every other page are unchanged. The tabs' other dark-only colours got light partners,
as the Updates panel did in PR 462: Diagnostics' status pills and subtitles, the Ports pills and
dividers, the log text, the Environment labels and button, the Rate Limits banner, the Docker
status line. Seen in a browser on a scratch server: the System page and all eight tabs, light
and dark, before and after (inside the island the two themes now render alike, within 0.3 % in
file size); also the dark theme with the `mieek-dark` appearance (its own dark remapping
applies, readable) and with `modern-dark` (a light island, readable). `lightIsland.test.ts`
reads the sources (the variant, every hand-written `:is(.dark *)` rule of the CSS files, the
container's class); its three tests fail on the old code.

**2026-11-21: the rest of the Updates panel reads in the light theme** (PR 462, merged as
`e8e6aed3d`; todo 66; the owner: "continue with suggested"; CI green: backend 2,073 passed and
56 skipped, frontend 2,097, E2E 77 passed, started by hand). Every colour in `UpdatesPanel.tsx` that was written for a
dark background only now has a light partner: `light-class dark:dark-class`, as the panel's
notices already were. That covers the "Update Available" banner, the Windows installer box, the
"Update Instructions" box, the release card's labels and links, the timeline, the channel
selector and the small grey labels. Seen in a browser (a scratch server from the clone, its
`VERSION` set one release back for the check so that every box shows; screenshots before and
after in both themes): in the light theme the banner, the installer box and the instructions'
heading were unreadable before and read well after. In the dark theme nothing changed, for the
reason under todo 66 (now in part 5 of the archive).

**2026-11-21: the installer reads and writes the uninstall entry that Inno Setup creates** (PR
461, merged as `e38de9f90`; todo 65; the owner: "continue with suggested"; CI green: backend
2,073 passed and 56 skipped, frontend 2,097; no E2E, nothing in the application changed). `SMS_Installer.iss` now names the key Inno
registers, `…\Uninstall\{B5A1E2F3-…}}_is1` (define `MyAppUninstallKey`), in all 18 places its
code used the one-brace key. So the renamed uninstaller (`unins<version>.exe`) reaches the
entry that Settings → Apps runs, and an existing installation is found by its entry. Nothing is
written to HKCU any more. After installing, the two-value key that older versions left in HKLM
and HKCU is removed, only when it has no `DisplayName`. **The uninstaller keeps the settings
when the answer is "keep the data":** the three `.env` files and `config\lang.txt` left
`[UninstallDelete]`, which ran whatever the answer; Yes still deletes them in
`InitializeUninstall`. The AppId itself is unchanged (every installation is registered under
it). Checks: the script compiles with ISCC (`/O-`, with an empty stand-in for the built
`SMS_Manager.exe`); `test_installer_uninstall_entry.py` reads the script, and its five tests fail
on the old one. The registry side is proven only by an installer built from this, installed
over an installation: the next release's update of the Docker test install (todo 40) shows it.

**2026-11-21: after its own Update, SMS Lite starts again with the user's own rights** (PR 460,
merged as `beb10d533`; todo 68; the owner: "continue with suggested"; CI green: backend 2,068
passed and 56 skipped, the Windows-only test among the skipped on Linux; frontend 2,097; E2E 77
passed, started by hand). SMS Lite no longer asks the installer to start
it again (`/RESTARTLITE=1`): started through "runas", the installer runs elevated and cannot go
back to the user's rights. Before it starts the installer, SMS Lite now starts a small hidden
PowerShell helper as its own child, so with the same user's rights. The helper waits for this
SMS Lite to exit, then for the installer's processes to finish (found by the installer's file
name, which a process without administrator rights can see), then starts `SMS_Lite.exe`. Each
step goes to `lite-restart.log` beside the downloaded installer, in the user's profile. A No at
the UAC prompt stops the helper (SMS Lite keeps running, as before); if the helper cannot be
started, the installer restarts SMS Lite as before. The installer itself is unchanged, so an
older SMS Lite that still passes `/RESTARTLITE=1` behaves as before. "runas" stays: the comment
saying CreateProcess failed did not need re-checking for this way. Tests: the order (helper
first, then the installer, without `/RESTARTLITE`), the helper stopped after a No, the fallback,
the script's quoting, and the real script under Windows PowerShell with stand-in processes (it
starts SMS Lite only after both are gone). The restart itself is proven only by a real update
from a release that carries this.

**2026-11-21: the dependency review checks an allow list of licences** (PR 459, merged as
`b14a60b9f`, CI green with the new list accepted by the action; the owner,
after the deprecation notice that `actions/dependency-review-action` posted on PR 458: "Allow
today's licences"). Its `deny-licenses` option (here GPL-3.0 and AGPL-3.0) is deprecated, with
possible removal in the action's next major version; the maintainers' reason (their issue 997)
is that a deny list lets through every licence nobody thought to list. `allow-licenses` now
names the 21 licence identifiers that GitHub's dependency graph showed on 2026-11-21, checked
against its SBOM (none missing, none extra); GPL-3.0 and AGPL-3.0 are not among them, LGPL-3.0
and MPL-2.0 are (about 29 packages use them). A new dependency with another licence fails the
review until its licence is added there or the package is named in `allow-dependencies-licenses`;
a licence GitHub cannot detect only warns. The first real test is the next Dependabot PR that
brings in a new package.

**2026-11-21: the Updates panel says what failed, in the page's language** (PR 458, merged as
`fc339907b`; todo 66). CI green on the PR: backend 2,066 passed and 55 skipped, frontend 2,097
passed (four more than before), E2E 77 passed (started by hand: a PR opened without the
`requires:e2e` label skips it).
A failed install is titled "Automatic update failed…" instead of "Error checking for updates",
and the note that the update started goes when it fails (the page used to say both). The start
of an update and SMS Lite closing for the installer are told with translated texts
(`updateLiteStarted`, `updateDockerStarted`, `updateLiteRestarting`) instead of the server's
English sentences. The two boxes have light-theme colours beside the dark ones. Tests in
`UpdatesPanel.modes.test.tsx`: three fail on the old panel, one per defect; the fourth keeps a
failed check under its own title.

**2026-11-21: SMS Lite's Update saves the installer it downloads in the user's profile** (PR
457, merged as `a3c7d580e`; found the same day by todo 40's Lite test). CI green on the PR:
backend 2,066 passed and 55 skipped, frontend 2,093 passed, E2E 77 passed (started by hand).
Until now it saved it beside its code, in `C:\Program Files\SMS\_internal\artifacts\updates`. SMS Lite runs without administrator rights
and cannot write there, so the Update of every installed SMS Lite stopped with "[WinError 5]
Access is denied" before the Windows security prompt. The tests never saw it: each one replaced
that folder with a temporary one. The entrypoint now names
`%LOCALAPPDATA%\SMS_Native_Lite_Simple\updates` (`SMS_UPDATES_DIR`, beside the backup key and the
mail settings it already keeps there), and `_get_updates_download_dir()` uses it. Tests:
`test_lite_db.py::test_installed_lite_saves_update_downloads_in_the_users_profile` and
`test_control_maintenance.py::test_lite_update_saves_the_installer_in_the_folder_sms_lite_names`
(through the real endpoint, the folder not replaced); both fail on the old code. **An SMS Lite
up to v1.18.78 cannot update itself from the app** (unless it runs with administrator rights):
it takes the next installer once, run by hand. From the release that carries this on, Update
works; the release notes must say so.

**2026-11-21: the release-notes generator keeps Greek text intact** (PR 456, merged as `7bf7a7132`, CI green: 38 checks passed, the new test ran on Linux too; the
owner: "if all ok, continue with next"). `GENERATE_RELEASE_DOCS.ps1` now decodes its `git
log` as UTF-8 (`[Console]::OutputEncoding` set for that one call and put back in a `finally`,
and `i18n.logOutputEncoding=UTF-8`), whatever the console's code page. Test:
`test_release_docs_generator.py::test_greek_in_a_commit_subject_reaches_the_documents_intact`
runs the real generator with the console at code page 737 and a subject with "ΜΙΕΕΚ"; it
fails on the old script (the CHANGELOG line garbled, as in v1.18.78) and passes on the new one.

### In v1.18.78

**Found while releasing v1.18.78 (2026-11-21), fixed after it (above):** `GENERATE_RELEASE_DOCS.ps1`
reads `git log` through the console's code page (737 on the dev PC), so a Greek word in a
commit subject reached `CHANGELOG.md` and `docs/releases/RELEASE_NOTES_v1.18.78.md` garbled
("ΜΙΕΕΚ" in the subject of `2848b2be3`). Corrected by hand in both files. The script needs
`[Console]::OutputEncoding` set to UTF-8 around its `git log` (the same trap as the memory
note on code page 737).

**2026-11-20: the owner went through every open todo before a release** (the owner: "help me
go through all todos one by one before a release"). The answers, each recorded in its todo:
the contrast design calls fixed (PR 455, below); the test data in the shared database erased
(todo 56, the next entry); the privacy controller's name and contact set on the VM when it is
updated, never in the repository (todo 50); the closed records moved to the archive (todo
57, the same day); the Lite update through UAC tried on this PC after the release (todo 40);
todo 44 closed; the two migration runners left as they are (todo 58); and v1.18.78 released
with the cloud VM moved onto it.

**2026-11-20: the test data in the shared database is erased** (todo 56; the owner, shown the
list of soft-deleted rows first: "Test data only"). A read-only listing found 55
soft-deleted students, all test accounts (`SID…`, `PROBE…`, `VRF…`), and 28 soft-deleted
courses, all test courses, plus the live and empty probe course `PC50411`. It also found 21
soft-deleted enrolments of **real** students (S2026001 to S2026017 in AUT0303 on 25
September, and four in AUT0105 and AUT0106 in October): those are someone's un-enrolments
and were **kept**.

- **First a backup:** the application's own encrypted backup, `backup_20261120_224719.enc`
  (581,198 bytes, 30 tables, 2,449 rows), taken by the same code as the panel's. It was
  decrypted afterwards and holds the erased rows (for example `VRF48697`).
- **Then one transaction**, written to refuse anything else: the foreign keys were read from
  `information_schema`, the counts (55 and 29) and the test-like patterns were asserted, and a
  course that held rows of any other student was refused. Deleted: 1 attendance row, 23
  enrolments, 1 daily-performance row and 14 grades of those test students and courses, then
  the 55 students and 29 courses; the old and new values of their 116 audit-log entries were
  set to NULL (the entries stay, without the data). Committed.
- **After:** 26 students, 26 courses (27 before), 40 enrolments, 24 grades, 1,121 attendance
  rows (1,122 before). No soft-deleted student, course or grade remains; the 21 real
  un-enrolments do. No code or schema change.

**2026-11-20: the four contrast design calls of 2026-10-07 are fixed** (PR 455, merged as
`9b462bb56`, CI green: 38 checks, E2E green on a dispatched run; the owner, going through the
open todos before a release: "Fix all four").

- **Measured, not guessed:** the frontend was built and the four elements were placed in a page
  with their real wrapper classes and the compiled CSS, then measured (text against its
  composited background, every stop of a gradient, transitions switched off) in all 32
  combinations of theme (light, dark, relaxing, fancy) and appearance (default and the seven
  named ones). Before, at their worst: Present 2.28:1, Late 1.67, the footer 2.47, the small
  Dashboard text 2.12 to 2.47, the Dashboard card hints 1.61 to 3.35. After, at their worst:
  5.02, 13.17, 5.70, 6.28 and 5.68; every one of the 32 is at least 4.5:1 (WCAG AA for small
  text).
- **What changed:** Present is `bg-green-700` with white text, Late `bg-yellow-400` with
  `text-slate-950` (on the Quick Actions and on each student's row); the footer takes the
  appearance's own muted text colour (`--appearance-muted-text`, grey-600 where an appearance
  sets none), which also fixed a dark theme combined with a light appearance; the semester,
  "+N more" and year-percentage lines of the Dashboard are `text-slate-600`; the hint of a
  Dashboard card is `text-slate-600` instead of its accent colour (darker accents still failed
  on the dark appearances; the card's icon keeps the accent).
- Test: `src/__tests__/contrastDesignCalls.test.ts` (the pairs that failed must not come back;
  its three tests fail on the old code, as checked). The two Attendance E2E tests that check a
  marked button's colour (`student-management.spec.ts`) look for the new classes.

**2026-11-20: the Database panel's backups are the application's encrypted backups** (PR 454,
merged as `a16769ce7`, CI green: 38 checks passed, CodeQL clean after its two alerts were
repaired; todo 58; the owner: "make that panel use the same encrypted backup as everything
else"). The one plain panel backup on the VM
(`/data/backups/postgres/primary_student_management_20261116_184624.sql.gz`) is encrypted by
the first automatic check after the VM runs a release with this change.

- **Found:** Control Panel > Maintenance > Database Management wrote its own backups (pg_dump
  scripts or data-only COPY files, some gzipped) **in the clear** into
  `<BACKUPS_DIR>/postgres`, with a list of its own; every other backup was encrypted in
  `<BACKUPS_DIR>/database`.
- **Now** (`services/database_panel_backups.py`, the panel's endpoints): Backup makes the same
  encrypted backup as Manage Backups (`create_database_backup`: the configured `DATABASE_URL`
  for the primary, an extra instance by its own settings, never through an address built from
  its password);
  the list shows the encrypted PostgreSQL backups of that folder (automatic, manual,
  pre-migration), each matched to its instance by host and database name; Download serves the
  `.enc` file; Delete removes it with its metadata; Restore decrypts in a private temporary
  folder and hands the content to the same engine as before (`restore_sql_content`). Only plain
  `*.enc` names are accepted. A SQLite backup is left to Manage Backups.
- **The old plain files** are encrypted where they lie at every automatic backup check
  (`encrypt_legacy_plaintext`): SQL unzipped, encrypted as `<name>.enc`, decrypted again and
  compared byte for byte, and only then the plain file and its `.meta.json` deleted. A file
  younger than ten minutes waits (a backup in progress passes through that folder).
- **The page:** each backup carries an "Encrypted" label (EN/EL, with a hint that a downloaded
  copy opens only with the installation's key); the data-only notice no longer says "or with
  psql"; the Backup request drops the gzip option the server now ignores.
- Tests: `test_database_panel_backups.py` (backup, address of an extra instance, the list,
  names, delete, restore through the same engine, SQLite refused, legacy files encrypted and
  checked, a young file waits, a mismatch keeps the plain file, the automatic check does it,
  the endpoints end to end; two of them fail on the old router and check, as checked); the
  traversal test of the download accepts only `*.enc` names; a Vitest test of the panel.

**2026-11-20: the readable copies older builds left beside encrypted backups are removed**
(PR 453, merged as `1011c4e93`, CI green: 38 checks passed; todo 58).

- `database_backup.remove_readable_leftovers()`, at every automatic backup check (the first a
  minute after the start; also when the automatic backup is switched off): a `<name>.db` in
  `<BACKUPS_DIR>/database` is deleted only when a non-empty `<name>.enc` stands beside it, which
  is how builds up to v1.18.70 left them on Windows (the whole SQLite database in the clear). A
  backup made unencrypted on purpose has no twin and stays; nothing else is touched. The log
  names what was removed. The v1.18.71 notes asked people to delete them by hand.
- Tests: `test_readable_backup_leftovers.py` (removed beside a twin; kept without one, with an
  empty twin, and for other files; no folder; done by the check even when switched off).

**2026-11-20: a test run writes no log files into the checkout** (PR 452, merged as
`84317544a`, CI green: 38 checks passed; todo 58).

- One setting, `SMS_LOG_DIR` (`backend.logging_config.log_dir_override`), moves every log file
  the server writes by default: `app.log` (the app factory), `migrations.log` (both runners,
  through `migrations_log_dir`) and the log of a development frontend started from the
  Control Panel. The Control Panel's log viewer reads `app.log` from there too. Unset, nothing
  changes. An explicit `log_dir` passed to `initialize_logging` still wins.
- `conftest.py` sets it to a temporary folder for the run, as it does for `BACKUPS_DIR`. Before,
  every run added to the checkout's `logs/migrations.log` (900 KB in a clone),
  `src/backend/logs/app.log` (rotating, a few MB) and left an empty `src/logs/frontend-*.log`
  per Control API start test (about forty in a clone). Measured: the checkout's three log
  folders are byte for byte the same after the affected test files ran (5,845,439 bytes).
- Tests: `test_log_dir_setting.py`; the default-folder test clears the setting.

**2026-11-20: a backup right before a migration changes the database** (PR 451, merged as
`df41a31fc`, CI green: 38 checks passed; todo 58, taken up on the owner's "continue", which
asked for best practices).

- `services/pre_migration_backup.py`, called by both migration runners before `upgrade head`:
  when migrations are pending it makes an encrypted `pre_migration_<timestamp>.enc` in
  `<BACKUPS_DIR>/database`, of the very database the runner migrates (the runner's Alembic URL,
  by the rule of `migrations/env.py`, not merely `DATABASE_URL`; `create_database_backup` takes
  a `db_url` for it).
- **No backup** for a new empty database, one already at head, or one at a revision this code
  does not know (a newer release migrated it; this code does not migrate it either).
- **A failed backup stops the migration** (the usual rule for an upgrade that changes data): the
  runner reports failure, the log names `SMS_SKIP_MIGRATION_BACKUP=1` for an operator who has a
  backup of their own, and the administrators get a bell notice. A database the backup cannot
  handle at all (in-memory, an unsupported engine) is not a failure.
- These backups are listed and restored like any other and are never pruned by the automatic
  retention. `docs/admin/BACKUP_AND_RESTORE.md` has a section "Before an update changes the
  database".
- Tests: `test_pre_migration_backup.py` (a backup that restores the row and the old revision;
  the three cases without one; a failed backup leaves the database at its old revision and tells
  the administrators; the skip setting; both runners back up, then migrate). The three runner
  tests fail on the runners without the step (checked). On SQLite; the PostgreSQL path is the
  automatic backup's own, proven in the restore drill.

**2026-11-20: the sign-in settings, credential import and update install need a signed-in
administrator too** (PR 450, merged as `f9c6815f3`, CI green, the E2E run dispatched by hand
passed; the owner's "yes" to the three actions PR 449 left on the same-machine rule).

- `require_signed_in_control_admin` now also guards `GET`/`POST
  /control/api/maintenance/auth-settings` (the settings can switch sign-in off), `POST
  /control/api/database/import-credentials` (it points the server at another database), `POST
  /control/api/maintenance/updates/auto-install` and its `…/{job_id}/status`. Its refusal says
  "This needs a signed-in administrator." The update check stays open to anyone at the PC.
- **The page:** Control Panel > Updates keeps the check for everyone, but for an account that
  is not an administrator the install button is off, with a note that says why (EN/EL key
  `updateNeedsAdmin`), instead of a button the server refuses.
- Tests: `test_control_backups_need_admin.py` is now `test_control_admin_only.py` and covers
  the five addresses as well; the tests of these endpoints sign in as a real administrator
  (`control_admin_headers`); two Vitest cases for the Updates panel by role.
  `PERMISSION_MATRIX.md` regenerated (5 rows) and its text names the new members.

**2026-11-20: backups, restore and the database's contents need a signed-in administrator,
also on the PC itself** (PR 449, merged as `32e9e019e`, CI green: 38 checks passed, none
failed; the server side of the same decision as PR 448). Neither PR changes the database;
the cloud VM and the home installs get both with the next release.

- **The rule:** `require_signed_in_control_admin` in `control_auth.py` passes an
  administrator's access token or the operator's `X-ADMIN-TOKEN`, and nothing else; the
  same-machine trust of `require_control_admin` does not apply. It guards 19 endpoints: every
  backup address of `/control/api/operations/database-*` and `/control/api/database/backups…`
  (list, make, download, zip, save to a folder, delete, restore, upload a database), and
  `/api/v1/admin/list-encrypted-backups`, `reset-database` (drops every table) and
  `sample-data` (writes test students). The last three were not named in the decision; they
  belong to the same family and passed with no sign-in from the PC. Start, stop, restart and
  the status keep the same-machine rule that the PC's own tools rely on. No script or tool
  called the guarded endpoints; both pages send the signed-in user's token.
- ~~**Not changed, and worth a look (same-machine rule still applies):**
  `POST /control/api/maintenance/auth-settings` (it can set `AUTH_MODE`),
  `POST /control/api/database/import-credentials` (it can point the server at another
  database) and `POST /control/api/maintenance/updates/auto-install`.~~ **Done the same day
  on the owner's "yes"** (the entry above).
- **Found in the tests:** the `admin_token` fixture is a teacher (registration never grants
  `admin`), and `control_auth` looked up tokens in another database than the test's. Every
  Control API test passed only because the test client counts as the same machine. The
  `client` fixture now hands `control_auth` the test's own session, and a new
  `control_admin_headers` fixture is a real administrator; the backup tests use it.
  `test_backup_requires_authentication` accepted 200, 400, 401, 404 or 500 and now asks for 403.
- Tests: `test_control_backups_need_admin.py` (all 15 addresses refuse nobody signed in and a
  teacher on the same machine; an administrator and the operator token pass; the status still
  trusts the machine). `PERMISSION_MATRIX.md` regenerated (19 rows changed) and its text
  explains the second rule.

**2026-11-20: unused endpoints removed, backups and restore hidden from teachers** (PR 448,
merged as `08e21c487`, CI green, the E2E run dispatched by hand passed; the owner: "do
recommended", after a review of todos 58 and 63 with a recommendation for each).

- **Removed, nothing called them:**
  - The notification WebSocket: `/api/v1/notifications/ws`, `services/websocket_manager.py`,
    and the frontend's `services/notificationWebSocket.ts` with its test. The broadcast
    endpoint no longer pushes anything; it stores one notification per receiver as before,
    and it is a plain `def` now (no `await` left).
  - `POST /api/v1/admin/restore-encrypted-backup` with its file-name check;
    `GET /api/v1/admin/debug-processes`.
  - `GET /api/v1/analytics/course/{id}/students-comparison` and its service method. It read
    the grades once per student (the one N+1 the detector found), and its plain average
    ignored the course's evaluation rules, so its figures disagreed with the final grades.
  - `GET /api/v1/analytics/reports/templates`, which answered without a sign-in; the pages
    use `/api/v1/custom-reports/templates`.
- **The E2E suite no longer starts a backend.** Outside CI, with nothing answering at the API
  address, `playwright-global-setup.ts` stops with a message that names
  `RUN_E2E_ISOLATED.ps1`. The E2E guide's advice to start a backend from the checkout (which
  would have used the shared database) is replaced by the same.
- **Control Panel > Maintenance: System Operations and Database Management are for
  administrators only.** Both offer backup and restore through the Control API, which trusts
  the PC itself (todo 58), so a teacher at an SMS Lite PC could use them. The server side of
  that rule is the entry above.
- **Todo 63's scheduled and e-mailed report, tested end to end the same day** (the owner's OK
  in the same decision). A throwaway server from a clone of `1b8a6d7ff` on its own SQLite
  database, with the owner's Brevo settings handed over in memory: a report scheduled every
  minute and one generated by hand with e-mail both completed (PDF, 44 KB), and
  `email_notification_service` logged "Email sent successfully" at 14:01:38 and 14:02:02 UTC.
  The schedule was switched off after one run. **The owner received both e-mails, with
  their PDF.** The server and its database were deleted afterwards.
- Not changed, by the same decision: `GET /control/api/restart` stays open (it only says
  whether a restart is possible), and the in-app User Guide stays the one-page leaflet.
- Tests: `test_removed_endpoints.py` (the five addresses answer 404; no WebSocket route), and a
  Vitest test of the Maintenance tab by role, which fails on the old Control Panel.
  `PERMISSION_MATRIX.md` regenerated: 337 endpoints, 342 before.

### In v1.18.77

Release commit `da95ba89e` (`RELEASE_READY -ReleaseVersion 1.18.77`, no `-TagRelease`, run by
the assistant on the owner's word "prepare a new release so to include all the changes
accordingly"): exit 0, backend 1,997 passed, 43 skipped, 0 failed, the frontend suite passed,
the local test installer built and signed (never uploaded). Tagged on `09c7c0d3a` (the
hand-written notes) and verified: see the status block at the head of this plan.

**2026-11-20: `/health` no longer holds the event loop, and a dead tool is gone** (PR 447,
merged as `4c4694367`, CI green: 39 checks passed, none failed; the owner: "do all
suggested", after the report that todo 52 stage 3 was the one step left).

- **Stage 3 measured on the cloud VM** (read only: `/metrics` read from inside the container
  and a probe against `127.0.0.1` from the VM itself; no sign-in, nothing written; container
  v1.18.76, up 3 h 44 min). `GET /health` was **440 of the 501 requests** the container had
  answered and **322.7 of their 336.4 seconds** (96 per cent), mean 0.73 s per call: Docker's
  check every 30 s. The probe: `/health` alone 0.60 to 0.72 s; **15 at once took 2.7 s to
  13.6 s**, one after another, and `/health/live` asked 30 times meanwhile answered in 4 ms
  except once, **12.95 s**. So the server still stalled for 0.7 s every 30 s, and 15 health
  calls at once stalled it for 13 s. The real requests of those hours were three of each
  kind from the owner's phone check (students list 0.91 s, analytics overview 0.90 s, courses
  0.66 s, unread count 0.13 s); they are too few, and the container's counters start with the
  container, so no before and after of stage 2 can be read from them.
- **Cause.** `GET /health` and `GET /health/ready` (`app_factory.py`) and the Control API's
  `GET /health` (`admin_routes.py`) were `async def` with only blocking database work and no
  `await`: the shape stage 2 fixed, but stage 2's script walked the router files only. They
  are plain `def` now; `/health/live` stays `async def` (no database). Answers unchanged.
- **Tests** (`test_health_endpoints_off_the_loop.py`, 6): a database stand-in that takes 0.4 s
  per call; the loop's longest stall (4 of the 6 fail on the old code: 0.40 s held, five
  calls 2.01 s), the answer's shape, and a guard that no `async def` endpoint in `routers/`
  never awaits except the seven left on purpose in stage 2.
- **Left `async def` with no `await`, outside `routers/`, on purpose:** seven rare admin
  actions in `admin_routes.py` (reset, performance, restore, list backups, sample data, debug
  processes, shutdown), the static-file routes and the root of `app_factory.py`,
  `/metrics` (CPU only) and SMS Lite's own routes. None is called on a timer.
- **On the cloud VM since 2026-11-20, 07:54 UTC** (the owner: "add the fix", on the report that
  the VM still lacked it): `git checkout 4c4694367` (a `main` commit, not a tag, as on
  2026-11-16; it still reports v1.18.76 because `VERSION` is unchanged), `docker compose up
  -d --build` (9 s from the layer cache), healthy after 29 s; `/health` answers with the
  database connected; no ERROR line, no traceback (one WARNING, the standing CSRF notice);
  the five backups and the key are on the volume; no database change, no forced backup (the
  daily one stays at 15:19 UTC). Rolling back is `git checkout v1.18.76` and the same
  rebuild. **The same probe afterwards** (from the VM, 15 `/health` calls at once and
  `/health/live` asked 30 times meanwhile; two warm rounds):

  | | before (v1.18.76) | after (`4c4694367`) |
  |---|---|---|
  | `/health` alone | 0.60 to 0.72 s | 0.60 to 0.63 s |
  | 15 `/health` at once | 2.7 s to 13.6 s | 1.3 s to 1.9 s |
  | `/health/live` meanwhile, worst | 12.95 s | 0.15 s to 0.33 s |

  The loop is free: `/health/live` answers in a fraction of a second while 15 health checks
  run. One check still takes 0.6 s, which is its own database work (about nine round trips
  at 65 ms), and 15 of them at once take three times that on one CPU; my forecast of "about
  1 s" was too low (not measured further). Docker's one call every 30 s no longer holds
  anything up.
- **The unused import validator is deleted** (todo 56): `scripts/utils/validators/` and its
  one test, which scanned a `backend/` folder that has not existed since the June flatten.
  The two READMEs, `CONSOLIDATION_MAP.md` and the example in `scripts/run_in_venv.py` no longer
  name it.
- **Plan text corrected** (todos 44, 50, 52, 56, 61, 63 and the lists that cite them): see the
  entries; the Oracle agreement, the phone and the key expiry were recorded as done at the
  head of this plan (the v1.18.68 paragraph) and still stood as open in todos 44 and 50.

### In v1.18.76

**2026-11-20: the Android app keeps its sign-in, offers to save the password, and signs in from
the phone's password manager with one tap** (the owner, with Google's page on Android autofill:
"if I log in with my credentials from my mobile, I should rather keep them saved and re enter
the login by my built in Autofill service"; then "do all three: check on your phone over Wi-Fi
debugging whether the session survives, change the field to username, and add the Credential
Manager piece").

- **Checked on the owner's phone first** (Galaxy A55, Android 17, app v1.18.75, paired over
  Wi-Fi with a QR code made on the PC): signed in on the Dashboard, the app closed and reopened
  from the PC: **back on the sign-in page**. The cloud server's log had four sign-ins from the
  app since its restart on 19 November and **not one renewal request**.
- **Two causes, read from the code.** (1) `authService.refreshAccessToken` posted to a bare
  `/api/v1/auth/refresh`; inside the app that is the app's own files (`https://localhost`), not
  the server the owner chose, so no renewal ever reached a server. (2) Even there, the 30-day
  renewal token lives only in an HttpOnly `SameSite=Lax` cookie, which the app's WebView
  neither keeps nor sends for a server at another address. So the app lost its session on
  every restart and whenever the 30-minute access token ran out.
- **Repair.** The renewal goes to the chosen server (`getApiBaseUrl()`, the same address as
  every other request). The app (only the app: header `X-SMS-Native-Session: 1` **and** origin
  `https://localhost` or `capacitor://localhost`, which a web page cannot claim) gets the
  renewal token in the body of the sign-in and of each renewal, keeps it in its private storage
  (Capacitor Preferences; the app's backups are off) and sends it in the body. A refused token
  is forgotten; one that met an unreachable server is kept. Signing out sends it, so the server
  revokes it, and forgets it; a failed renewal neither revokes nor forgets it. Browsers and SMS
  Lite are unchanged: the cookie stays the only copy and the body never carries the token.
- **Saved sign-ins (the assistant's design).** The e-mail field is `autocomplete="username"`
  (it was `email`; password managers pair username + current-password as one sign-in). A local
  plugin, `SavedLoginPlugin.java` (`androidx.credentials` 1.5.0, with the Play services
  provider for Android before 14), uses Android's Credential Manager: after a typed sign-in the
  server accepted, the phone's password manager offers to save it; when the sign-in page opens
  (once per run of the app, not right after a sign-out), the phone's sheet of saved sign-ins
  opens, and a pick signs in at once; a button "Sign in with a saved password" opens it again.
  A saved password the server refuses says so (`auth.savedLoginFailed`).
- **Tests.** Server: `test_native_app_session.py` (3): the app gets the token and renews with
  it alone, rotation, sign-out revokes; five browser-like requests (no header, a web origin
  asking for it, the app's origin without asking, another port, `http://localhost`) never get
  it in the body. App: `authService.native.test.ts` (6), `AuthContext.native.test.tsx` (3),
  `LoginWidget.savedLogin.test.tsx` (7); the earlier auth tests pass unchanged.
- **Seen in the Android emulator** (Android 16, a debug build of this branch, a scratch server
  from the branch): signed in as a teacher, closed and reopened the app: **still on the
  Dashboard** (`POST /auth/refresh` 200 in the server's log); with a 1-minute access token,
  a search after it ran out answered 401, the app renewed and repeated it (200), the page
  stayed; sign-out: all three of the teacher's tokens revoked, the app back on the sign-in page
  after a restart; the saved-password button reached Google's credential service, which had
  nothing saved on the emulator, and the page went on. **Not seen:** saving and picking a real
  saved password (the emulator has no Google account); that is the owner's phone after the
  release.
- **Found on the way:** the keystore on this PC (`C:\Users\Vasilis\.android\sms-release.jks`,
  `CN=SMS App`) is **not** the key of the published APKs (`CN=MIEEK SMS`, SHA-256
  `686fb6ed…d2ea`, kept only in the repository's secrets), so a build made here cannot update
  the app on a phone; a test build would need the app uninstalled first (its server setting
  and any unsent offline changes would be lost), which was not done.

**2026-11-19: 230 endpoints that never await are plain `def`, so the server stops queueing
behind them** (todo 52, stage 2; the owner, after the list of what waited: "create a suitable
plan order to accomplish all pending tasks and suggested, and continue". The entry said it is
a large change and asked first; it is 230 one-word changes and was done as one reviewable rule
instead of router by router, which would have been 35 gates).

- **The rule, applied by a script** (`async def` to `def` on a route function whose body has
  no `await`, `async for` or `async with`): FastAPI runs a `def` endpoint in its worker
  threads, so the database calls of the endpoint no longer hold the event loop. Skipped on
  purpose, left `async def`: the seven whose body names `asyncio`, `anyio`,
  `run_in_threadpool` or `BackgroundTasks` (`generate_report`, `bulk_generate_reports`,
  `create_student_import`, `create_course_import`, `create_grade_import`,
  `commit_import_job`, `create_export`). 230 changed in 35 router files; the decorators on
  them (`require_permission` 144, `limiter.limit` 72, `require_any_permission` 2,
  `require_all_permissions` 1) already handled plain `def` endpoints since stage 1 (PR 393).
- **Two callers read from the code.** `start_monitoring_stack` was awaited by
  `trigger_monitoring_from_container`; both are `def` now and the `await` is gone. A test
  called `download_database_backup` with `await`; it calls it plainly. A search for `await`,
  `asyncio.run`, `run_until_complete` and `iscoroutinefunction` on the 225 changed names found
  nothing else.
- **Measured** on a scratch server with a database made 65 ms slow per statement (the cloud
  host's round trip), the same data, 20 authenticated GETs at once, `/health/live` asked
  every 20 ms meanwhile:

  | endpoint | before: 20 at once, worst `/health/live` | after |
  |---|---|---|
  | `GET /courses/` | 3.43 s, 3.16 s | 0.60 s, 0.15 s |
  | `GET /grades/` | 3.30 s, 3.05 s | 0.54 s, 0.14 s |

  (each run beside a commit gate, so the after figures are a little noisy). What is left of
  the queueing: the dependencies that are awaited directly (`Depends(get_current_user)`,
  `/health`) still do their database work on the loop, and stage 3 (the same measurement on
  the cloud VM through `/metrics`) needs the VM on this code.
- **What a server now does that it did not:** every one of these endpoints can overlap, so a
  busy server uses more database connections at once (the pool allows 30 per process; stage
  1's soak used 21). The QNAP's `max_connections` has not been looked up.
- **The rate-limit guard.** The first whole-suite run failed one test,
  `test_rate_limit_enforcement.py`: it had only ever looked at plain `def` endpoints, and 51
  `async def` write endpoints had no limit. That was repaired on its own first (PR 444, the
  entry above); this change was then made again by the same script on top of it (230 again,
  the same as before apart from PR 444's lines). **Whole backend suite** (batch runner, in the
  clone): 1,988 passed, none failed.

**2026-11-20: 51 write endpoints that had no rate limit have one, and the guard test sees
`async def`** (found while making todo 52 stage 2: the `def` change made the guard fail).

- **What was wrong.** `test_rate_limit_enforcement.py` enforces the rule "every write endpoint
  has `@limiter.limit`", but it walked `ast.FunctionDef` only: an `async def` endpoint was
  never looked at. 51 POST/PUT/DELETE endpoints, all `async def`, had no limit: custom reports
  (11), dashboards (4), the profiler reset (1), feedback (4), import/export (7), permissions
  (7), roles (12), search (5). Turning them into `def` (stage 2) brought them into the guard's
  view and it failed.
- **Repair.** The guard checks both kinds. Each of the 51 got its limit after the route
  decorator, as in the other routers (the assistant's choice of class): `RATE_LIMIT_READ`
  for `advanced_search` (a read sent as POST, as the Search page types); `RATE_LIMIT_HEAVY`
  for report generation (single and bulk), the three imports, the import commit, the export,
  the test e-mail, the GitHub feedback import and the import of the default templates;
  `RATE_LIMIT_WRITE` for the rest. The limits are per client and minute (1,000 / 200 / 500 by
  default, changeable in the Control Panel), so ordinary use does not reach them.
- **Shown:** the guard fails on the old routers and passes on the new; with the limiter
  switched on and a write limit of 3, the fourth dashboard create answers 429 on the new
  router and never on the old one (a throwaway test, not kept). Whole backend suite in the
  clone: 1,971 passed, none failed.

**2026-11-19: SQLite enforces foreign keys where its data allows it** (todo 61; the owner,
after the list of what waited: "create a suitable plan order to accomplish all pending tasks
and suggested, and continue").

- **What was wrong.** `init_db` ran `PRAGMA foreign_keys=ON` once, on one connection, and the
  engine opens a new SQLite connection for every use (`NullPool`): the application's
  connections answered `PRAGMA foreign_keys` with 0. A deleted parent left its children, and
  the next row that got the same number inherited them (PR 419 repaired one such case by
  hand, for accounts). PostgreSQL always enforced them.
- **The assistant's choice** (the entry of todo 61 left it open: "each installation's
  database has to be looked at first"): the server looks at its own database. At the end of
  the startup work, after the migrations and the seeding, `backend.db.sqlite_foreign_keys`
  runs `PRAGMA foreign_key_check`. **No row without its parent: every new connection runs
  `PRAGMA foreign_keys=ON`** (log line "SQLite foreign keys are enforced"). **Some rows
  without a parent: nothing changes**, the installation works as it did, and a warning names
  the tables ("SQLite foreign keys NOT enforced: 2 row(s) have no parent row (user_roles ->
  roles: 1, user_roles -> users: 1) ..."); once the rows are repaired or removed, the next
  start switches enforcement on. It never raises and does nothing on PostgreSQL. To turn it
  round: delete the call in `lifespan.py`.
- **What it changes for a clean installation:** a delete of a row that others still point at
  is now refused with the database's own error instead of leaving orphans, as on PostgreSQL
  (the account and the student-erasure endpoints already delete their dependants first, since
  they were written for PostgreSQL).
- **Tests.** `test_sqlite_foreign_keys.py` (7): the pragma does not reach new connections
  without the switch; a clean database refuses an orphan insert and a delete of a parent
  that still has a child on every new connection; a database with an orphan is left as it
  was and the log names the tables; a second call stacks no listener; another engine is not
  touched; a failing check never raises. `db_setup.py` gained an opt-in,
  `SMS_TEST_SQLITE_FOREIGN_KEYS=1`, that runs the whole suite with enforcement on.
- **Seen on a scratch server** (SQLite file, the clone's code): an empty database logged
  "enforced"; the same file with one `user_roles` row for account 9999 and role 9999 inserted
  by hand logged the warning above and started normally.
- **The whole suite with enforcement on** (`SMS_TEST_SQLITE_FOREIGN_KEYS=1`, the batch runner,
  in the clone): 1,947 passed, 24 failed. Twenty-three are test fixtures, not code: the test's
  stand-in for the signed-in user is account 1, which has no row, so the audit rows, report
  rows and archive rows the tests write point at nobody (`test_audit*.py`,
  `test_custom_report_generation_service.py`, the GitHub feedback import, the semester
  archive). The last one is the installer check that the clone's new files are not yet
  tracked. A real signed-in user always has a row, and deleting an account clears its
  refresh tokens and nulls its audit rows first (`routers_auth.py`), so no path of the
  application was found to break. The opt-in therefore stays off by default; the fixtures
  are not changed here. The suite without the opt-in is CI's run on this PR.

**2026-11-19: a request the server could not serve is no longer answered with 200** (todo 61;
the owner, after the list of what waited: "create a suitable plan order to accomplish all
pending tasks and suggested, and continue").

- **What was wrong.** Four routers (search, custom reports, import and export, dashboards;
  81 places after PR 439 removed two search endpoints) answered a refusal or a failure with
  HTTP 200 and `{"success": false, "error": {...}}`. A caller that read only the status took
  the failure for an answer: the custom reports list became an object that was not a list,
  and the download of a report that was not there saved the JSON of the failure as a "PDF".
- **The assistant's choice** (the entry said "a fix changes answers the pages rely on"): the
  body is **unchanged**, the status is not. `error_json(...)` in `schemas/response.py` builds
  the same envelope as `error_response(...)` and answers it with the status that goes with
  the code: `UNAUTHORIZED` 401, `FORBIDDEN` 403, `NOT_FOUND` and `FILE_NOT_FOUND` 404,
  `DUPLICATE_ERROR` 409, `VALIDATION_ERROR` and the `INVALID_*` codes 422, every other
  `*_ERROR` 500. A caller that reads `error.message` from the body keeps working; one that
  read the status as "it worked" was wrong before and sees the failure now. The helper is typed
  `Any`: FastAPI refuses `-> APIResponse[...] | JSONResponse` as a return annotation, and the
  whole router then fails to load with only a warning in the log (seen: every test of the
  import/export panel errored at setup until the annotations were put back).
- **The pages, read first.** Dashboards (`useDashboards.ts`) and custom reports
  (`customReportsAPI.ts`) already caught an HTTP error and read `error.message` from the body
  (they were written for this and never received it). The Search hook keeps the server's
  message when the error arrives as a status (a test); the Import/Export client
  (`importExportApi.ts`) did show `Error.message` in the wizard and the dialogs, which for an
  HTTP error is axios's "Request failed with status code 422": a wrapper (`asServerError`)
  now hands them the server's text, also from the Blob of a failed download (5 tests). The
  old 200 answer is still read as a failure by both.
- **Tests.** The dashboards, search-contract and search-endpoint tests that pinned the 200
  now expect 404, 403, 409, 422 and 500 with the same envelope; `test_failures_are_not_
  answered_with_200.py` (17) covers the status of each code, five "not there" answers, the
  403 that the custom-report endpoint gives for a report that is missing or not the caller's
  (as before), and the helper itself.
- **Not changed:** the answers of the other routers (they raise `HTTPException`); the
  endpoints' documented `responses` lists.
- **The whole backend suite** (batch runner, in the clone): 1,980 passed, 1 failed, the
  installer check that the clone's new files are not yet tracked.

### In v1.18.75

**2026-11-19: the Updates tab of the Control Panel sends the login token, so the update check no
longer answers 403 in the Docker edition** (PR 441, merged as `48617cf26`; the owner, with a screenshot of the Docker stack at
`localhost:8080/#/power`: "on docker image running, the update check fails"; "Request failed
with status code 403").

- **Cause, read from the container's log.** `GET /control/api/maintenance/updates/check` was
  refused with "Rejected control API call — non-loopback request without token"
  (`control_auth.require_control_admin`), while every `GET /control/api/status` of the same
  page was granted "via admin bearer token". `UpdatesPanel.tsx` called a bare `axios`, which
  carries no login token; the token is put on `apiClient` and `controlApiClient` only. The
  Control API lets a request in with an admin token, with the `X-ADMIN-TOKEN` header, or from
  a loopback address. SMS Lite and a developer checkout are reached from the same machine
  (loopback), so the missing token never showed there; in the Docker edition the browser
  reaches the container from the Docker bridge (`172.17.0.1`), so the token is the only way
  in. The panel's other two calls (start the update, ask its status) used the same bare
  `axios` and would have been refused the same way; that is read from the code, not run.
- **Repair.** `UpdatesPanel` calls `controlApiClient` (relative paths, the token, and the
  Android server address) and no longer takes the unused `controlApi` property.
- **Tests.** `UpdatesPanel.auth.test.tsx` renders the panel over the real client with a
  recording adapter and asserts `Authorization: Bearer …` on the update check: it fails on the
  old panel and passes on the new one. `UpdatesPanel.modes.test.tsx` (5) now mocks
  `controlApiClient`.
- **Verified:** the two test files (6 tests), ESLint and `tsc --noEmit` pass; the handler,
  run inside the v1.18.74 image once the guard is passed, answers (latest release 1.18.74,
  edition Docker, method host task), so nothing else was hiding behind the 403. **Not
  verified:** the repaired page in a browser against a rebuilt Docker image (the owner's stack
  was stopped during the session and no image is built on this PC) and whether the host updater
  task is running on the owner's PC (`host_updater_ready`). A Docker stack runs this
  repair only from the next release.
- **Merged:** PR 441, branch commit `d86cce795`, as `48617cf26` with `--admin` after every CI
  check was green (backend job 9 min 45 s, frontend 3 min 7 s, the Ubuntu and Windows quick
  gates 12 and 20 min; the Windows one was cancelled once, at about 20 minutes, by the
  assistant, who took it for a hang after misreading local time as UTC, and re-run). E2E was
  skipped: no test under `src/frontend/tests` touches the Updates
  tab.

**2026-11-19: after Docker's cleanup SMS comes back; every text of the wizard in both
languages; the installer's older notes, two unused pages and a CI step** (PR 438, merged as `27adbfca3`; on the PR's commit CI's backend job passed 1,948 tests with 55 skipped, E2E 77 with none flaky, and the gate job on Ubuntu and Windows, its repaired page check included. The owner's
answer to the report on PR 437, quoted in todo 64, which this closes).

- **`DOCKER.ps1`'s cleanup.** `-Prune`, `-PruneAll` and `-DeepClean` stay Docker's own
  cleanup (the owner's point 1 asks for the way back, not for a narrower cleanup). Read from
  the script: `-Start` already rebuilt a removed image and recreated a removed container, and
  `-Update` rebuilds from the installed version after a backup; but `-DeepClean` stopped and
  removed the running SMS container and left SMS down, and no cleanup said how to get it
  back. Now every cleanup ends with "Your data is kept (volume 'sms_data'). To bring SMS
  back:" and the two commands, and **`-DeepClean` rebuilds and starts SMS again at the end
  when it was running before**. `-Prune` and `-PruneAll` never touched a running container
  and still do not. The Docker guide (section 5) says so.
- **Every text the wizard and the uninstaller show is a message of both languages.** Thirty-
  six texts moved out of the code into `[CustomMessages]` (English) and `Greek.isl` (Greek):
  the titles and subtitles of the pages "Prerequisites Check", "QNAP Database Configuration
  (Optional)" and "Completing Installation"; every label of SMS Lite's QNAP page and of the
  Docker edition's database page (the Lite page's **Browse...** reuses the existing
  `DbBrowse`); the eight lines the Docker build page can show; four message boxes; and the
  uninstaller's question about the Docker images. Some English was corrected on the way: the
  build page "builds the SMS Docker image" (it said "container"; it starts nothing), its
  error line names `DOCKER_INSTALL.log` and `DOCKER.ps1 -Install`, its success line says how
  to start SMS, and the uninstaller's question says that the data in the volumes is not
  removed. The English stays ASCII (the `.iss` has no byte order mark; the "— OR —" label
  is now "- or -").
- **The two unused pages** `installer_complete_lite.rtf` and `installer_complete_lite_el.rtf`
  are deleted: no line of the script named them, their text was the stale one, and SMS
  Lite's last page is the message `LiteFinishedText` since PR 437. (A tracked deletion; `git
  revert` of this PR's commit brings them back.)
- **The installer's older notes.** `INSTALLER_TROUBLESHOOTING.md`, the one written as a live
  guide, is written anew against the scripts (it named a log and a progress window the
  installer no longer has). The other eleven are records of their day (a fix, a build, an
  audit, a plan, the test plan of v1.18.3, a changelog that stopped at v1.18.11): their text
  is kept as history, and each now says so at its head, names what is different today and
  points to the README and the installation guide. **`MANUAL_CLEANUP_GUIDE.md` had a
  dangerous step**: "Clean Docker System (Optional but Recommended)", `docker system prune
  -a -f --volumes`, after a step that stops Docker. With the container stopped, the volume
  `sms_data`, the database of the Docker edition, is unused, and `--volumes` deletes it. The
  command no longer has `--volumes`, and the note says why.
- **The CI step** of `commit-ready-smoke.yml` (Windows job) that looked for the page
  generator at the repository's root and always skipped now runs
  `infra/scripts/diagnostics/fix_greek_encoding_permanent.py` and fails when the tracked
  `.rtf` pages differ from what it writes for this version.
- **Tests:** `test_docker_cleanup_brings_sms_back.py` (8) takes `Invoke-DockerCleanup` out of
  `DOCKER.ps1` and runs it with Docker replaced by stubs that record what is asked: each
  cleanup prints the way back; `-DeepClean` starts SMS after the cleanup when it was running
  and not when it was down; `-Prune` and `-PruneAll` leave the SMS container alone; nothing
  prunes volumes; and `-Start`/`-Update` still rebuild and recreate. Two more in
  `test_installer_info_pages.py`: no page title, label or message box of the wizard's code is
  written as text, and every message has the same `%1` places in both languages and ASCII
  English. Five of the new tests fail on `main`; with the other installer tests, 40 pass.
- **Verified:** the installer's script compiles with and without SMS Lite; `DOCKER.ps1`
  parses; the CI step's two commands were run here. **The owner on 2026-11-19, after looking at the Greek wizard: "greek are ok."** Before that no wizard had been run, so
  whether each Greek text fits its label was not known (Greek is often longer, and several
  labels have a fixed width). Nor was any cleanup run against Docker. The Greek was written
  by the assistant and read by nobody else.

**2026-11-19, later (the owner: "first proceed with 2, 3, and 4" of the list of what waited):**

- *2, the cloud VM's daily backup hour:* a one-time timer on the VM (`sms-backup-hour`, made
  with `systemd-run`, gone after it ran or after a reboot) runs one forced automatic backup at
  15:19:06 UTC today, so the daily backup is back at about 15:19 UTC (17:19 in Cyprus).
  Its output goes to `~/backup_hour_2026-11-19.log` on the VM. Nothing else on the VM was
  changed.
- *3:* the Recycle Bin was already empty (the nine local builds are gone). CLAUDE.md's i18n
  example corrected in PR 439.
- *4, the older entries:* **PR 439 merged** (`caba53fbd`, todo 61: two dead search endpoints
  and unused code removed) and **PR 440 merged** (`e3f988fc2`, todo 59's four findings and
  todo 61's separate accent marks); both unreleased, CI and E2E green. **Not done, each
  needing the owner's word:** todo 52 stage 2 (about 160 endpoints turned from `async def`
  to `def`, router by router: a large change) and stage 3 (a measurement on the VM); todo 55
  (b) and (c) open or restore real backups, which needs a new yes; todo 61's foreign keys on
  SQLite (each installation's database looked at first) and the 83 places that answer a
  failure with HTTP 200 (a change of the API's answers that the pages read); todos 40, 44
  and 50 are the owner's own steps (an update on a device one release behind; Oracle's
  agreement and ΜΙΕΕΚ policy, the phone, Tailscale key expiry). Oracle's pages refuse an
  automated reader (HTTP 403), so the agreement of todo 50 has to be read in a browser.

**2026-11-19: the installer's information pages are right for both editions and in both
languages, and the Docker guide and the installer's README are written anew** (PR 437,
merged as `1edcb8283`; on the PR's commit CI's backend job passed 1,938 tests with 55
skipped, the frontend job 2,135 and E2E 77, each at its first try, and the gate job passed on
Ubuntu and Windows. The owner's "continue" after the report on v1.18.74, which named this as
what it would take up: the stale texts that PRs 431 and 435 had listed and left).

- **What was wrong, read from the scripts.** The wizard shows one page before the files are
  copied and one after, the same two whichever edition was chosen on "Installation Type".
  Both were written for the Docker edition: somebody installing SMS Lite read "Docker Desktop
  installed and running" among the requirements and then "The installer will now set up the
  SMS Docker container. This may take 5-10 minutes". For the Docker edition the page said
  "Docker container will be built and started": the wizard's next page builds the image
  (`run_docker_install.cmd`: `DOCKER.ps1 -Install -Silent -NoShortcut`) and starts nothing.
  The English pages were files written by hand and said "v1.18.30" through 44 releases. The
  Greek pages were written at every build and said something else again ("the first start
  takes 5-10 minutes (container download)", and a closing line with a misspelt
  word). The last page of an SMS Lite installation was English text in the wizard's code,
  in a Greek wizard too, and told the reader to "log in with admin account (see
  documentation)", although the wizard itself asks for the administrator of a new local
  database since v1.18.55.
- **The pages.** `infra/scripts/diagnostics/fix_greek_encoding_permanent.py`, which the
  installer build already ran for the Greek pages, now writes all four
  (`installer_welcome.rtf`, `installer_complete.rtf` and their `_el` twins) from one set of
  lines per language, with the version of the `VERSION` file. Each page has a part for the
  Docker edition and a part for SMS Lite, under the names the page "Installation Type" uses.
  Before the files: what each edition needs (for Lite: no Docker, nothing is built) and what
  is installed. After the files: for Docker, that the next page builds the image, that the
  wizard does not start the application, how to start it (the shortcut, 1, START,
  `http://localhost:8080`) and where the first administrator's address and password are
  (`config\.env`), or the existing account with the shared QNAP database; for Lite, the
  shortcut and which account to sign in with. The published installer gets the pages from
  this script: the tag's workflow runs the same build.
- **The last page of SMS Lite** is the message `LiteFinishedText`, English in the script and
  Greek in `Greek.isl`: how to start it, and which account (the one typed into the wizard,
  or the existing one). The script's head comment no longer names v1.18.11 and its "latest
  changes".
- **`docs/deployment/DOCKER_OPERATIONS.md` is written anew against `DOCKER.ps1`.** It was the
  guide of v1.9.3: two containers (`sms-backend`, `sms-frontend`) that have been one
  (`sms-app` from the image `sms-fullstack`) for a long time, a script `SMART_SETUP.ps1`
  that does not exist, a "Power Tab", `docker rmi sms-backend:1.3.8`, and a first-time setup
  that "starts containers" where `-Install` asks first and the installer's call starts
  nothing. Now: what runs and where its settings and data are, the three ways the database
  can be set, every option of the script and what it does, how to see whether it is up, the
  two kinds of backup (with PostgreSQL `-Backup` copies nothing and says so), the cleanup
  options, monitoring, and the section on updating as it was (v1.18.57; it was right). **One
  thing an administrator should know and the old guide did not say: `-Prune`, `-PruneAll`
  and `-DeepClean` call Docker's own cleanup, which is not limited to SMS**: on a PC with
  other containers they remove those containers' leftovers too (every stopped container,
  with `-DeepClean` every unused image). They keep the volumes.
- **`infra/installer/windows/README.md` is written anew** for whoever changes or builds the
  installer: the two editions, which installer is the real one (the tag's; a local build is
  for testing), the files of the folder and which are generated, where the wizard's texts
  are and how they are kept in two languages, the build and a compile check without an
  installer, the certificate (valid until 27 November 2028), the uninstaller's file name.
  It was the README of v1.18.11 ("Fresh Install", an upgrade that "restores `.env` files",
  `Uninstall_SMS_1.18.11.exe`, "25-30 MB").
- **Smaller:** `docs/misc/INSTALLER_STRATEGY.md`, a design of May 2026, says at its head what
  it is and where today's facts are (three of the files it draws were never written);
  `docs/operations/INSTALLATION_GUIDE.md` names the new pages (sections 1 and 2).
- **Tests:** `test_installer_info_pages.py` (10): the four files are the ones `[Languages]`
  names; the tracked files are what the generator writes for this version (a page edited by
  hand, or a version bumped without the generator, fails with the command to run); plain
  ASCII RTF with the Greek letters as escapes; each page has a part for each edition in both
  languages, under the wizard's own names for them; the two languages of a page are built
  alike line for line, with the same addresses, setting names and numbers; SMS Lite's part
  does not name Docker Desktop; and each thing the page after the files says is tied to the
  text of the script it describes (the build page's place, the silent `-Install` that returns
  before the start, the first line of the menu, the port, the two setting names, the folder,
  the wizard's own sentences about the administrator). All ten fail on the tree before this
  change (the test of the escapes only because the old function took no code page). The
  existing check that every `CustomMessage` name exists in both languages covers the new one.
- **Verified:** the generator's four files are byte for byte the same before and after the
  linter's reformat of the script; the installer's script compiles with Inno Setup's
  `ISCC /O-` with and without SMS Lite, and a copy with a missing bracket in the changed line
  fails (exit 2). **A wrong message name does not fail the compile** (the name is looked up
  when the wizard runs): the test above is what guards it. The three installer test files
  pass together (30). Each of the four pages was loaded into a Windows rich-text control,
  the kind of control the wizard shows them in: the text, the Greek letters and the bullets
  come out as written. `GREEK_ENCODING_AUDIT.ps1 -Audit` and the installer input guard pass.
- **Not verified, and it cannot be here: no wizard was run and no page was seen.** The
  installer needs administrator rights, and its window cannot be driven from a test. What
  the pages say is checked as text against the scripts; how they look, and whether the
  Greek of the last page fits its place, is not. The Greek was written by the assistant and
  read by nobody else.
- **Found and not changed** (todo 64): about forty texts of the wizard are still English in
  the code; two `.rtf` files that nothing shows; older notes in the installer's folder; a CI
  step that looks for the generator where it is not.

### In v1.18.74

**2026-11-19: before the tag of v1.18.74: the local installer builds, the smoke test, the
release run** (everything of the owner's go-ahead below is merged: PRs 432 to 436. What
followed the tag, the published files and the update of the cloud VM, is at the head of this
plan.)

- **The nine local installer builds** (`infra\installer\dist`, v1.18.65 to v1.18.73, 798 MB;
  made before PR 431, so with the PC's own settings and data in them) **are in the Recycle
  Bin.** The owner's list said "delete or keep"; the bin keeps it reversible, and emptying it
  is the owner's. The build of this release is the first that takes tracked files only.
- **Smoke test (isolated copies under `D:\tmp`, scratch databases only; the code of PR 436's
  commit, which is the code of the release before its version number).** Each edition as an
  administrator and as a teacher: 45 to 48 checks through the API (the checks of v1.18.73 and
  fourteen for what is new: the two roles and "No role", the audit log's author, a mark taken
  off the attendance sheet, the session file as a teacher with the two grades of one
  assignment kept apart, the return to a backup refused, export jobs as CSV and PDF, an
  import with a fault and one without, an account's own password), the packaged-edition
  check, and ten pages in a browser with every API answer and every console line watched.
  - *The released v1.18.73 first, as the "before":* the server from source on PostgreSQL
    14.25 and the packaged SMS Lite. Eleven of the checks fail there, the things this
    release changes (and the released server drops the connection of an export job it cannot
    write).
  - *The server from source on PostgreSQL 14.25, upgraded from the database v1.18.73 had
    made:* the three migrations ran in order (`5189ab647b5a`, `9c41f7e2a6d3`,
    `e2b7c9d4a1f6`); the roles are admin and teacher; the three Student accounts are "No
    role" (one signs in and is refused the list of students); 44 permissions and 53 grants;
    the teacher's role holds 26 with `sessions:manage`; the unique index on a permission's
    key was there before and is there after; 6 students, 6 grades and 6 attendance rows as
    before. 48/48, among them the teacher, the students, the grades and the message of
    before; in the browser all claims for each role; no ERROR line in 1,703 log lines.
  - *The server from source, a first start on SQLite:* 45/45, 11/11, in the browser all
    claims for each role, no ERROR line in 1,448 log lines; the new database has the unique
    index.
  - *Packaged SMS Lite, upgraded:* the released v1.18.73 build in a throwaway profile (34 of
    45), then the new build on that profile: 48/48, 11/11, in the browser all claims for each
    role, no ERROR line in 1,124 log lines; the profile's database is at `e2b7c9d4a1f6` and
    got its unique index.
  - **Not done this time: the Docker image was not built or run on this PC.** Its build took
    the PC's free memory down to 722 MB and the memory watch stopped it (the PC restarted
    from such a shortage on 18 November). The PostgreSQL path was tried with the server from
    source instead, old code and then new code on one database. The image is built by CI on
    every change and for both processor types before the tag. Not checked either: the
    installer was not installed, and the Android app was not run on a device.
- **`RELEASE_READY` (no `-TagRelease`):** 66.8 minutes, exit 0, every gate passed; the backend
  suite ran 62/62 batches with 1,940 passed, 43 gated skips and 0 failed; the local installer
  (90,207,816 bytes) was built and signed, with the frozen-Lite check passing 11/11. The
  release commit is `b8dd61be8`. The generated GitHub body said only "5 new features" and "8
  bug fixes" and is rewritten by hand in the commit that carries this entry.

**2026-11-19: the owner's go-ahead for everything that waited** (one message, after the list
of what waited for a word: "after getting finished with the tasks pending, you should proceed
without stop until finish all suggested actions as of these you listed", and the list: the
release of v1.18.74 and the update of the cloud VM; the nine local installer builds; *Clear*
on the Attendance page; the database choice of the Docker wizard; the uninstaller's "Delete
all user data"; the unique index on the permission keys; CLAUDE.md's release text; what
identifies a grade in a session import; teachers and the session file; the Import/Export
panel of todo 62; the unused tools and page parts). Where the list left a choice open ("delete
or keep", "repair or take off the page") the entries below say which was taken and why; each
is the assistant's choice and one change to undo.

**2026-11-19: the Import/Export panel of the Control Panel does what it offers** (PR 436,
merged as `e40e0a294`; on the PR's commit CI's backend job passed 1,928 tests with 55
skipped, the frontend job 2,135 and E2E 77, each at its first try. Todo 62, the last of the things of the owner's go-ahead above that is code. The plan had
left it open: "repair it as the Search page was repaired, or take the dialog off the page".
It is repaired: nothing the owner sees goes away, and what it offered now works. Taking it
off instead would be a smaller change: say so if that is wanted.)

- **What was wrong, beyond what todo 62 listed.** Reading the code for the repair showed
  more than the smoke test had seen:
  - *The export.* Nine generators, one for each kind of record and format, written against
    columns the models do not have (`Student.status`, `Course.code`, `Grade.points`): only
    the Excel file of students could be made. A PDF used a font without Greek letters.
  - *The import wizard never stored anything.* It sent the file, waited for the check, and
    closed as if the import were done. No request asked for the rows to be stored.
  - *The list* asked for the audit history and showed columns that history does not have.
  - *The older import itself*, for whoever called it by hand: a file with faults was "ready"
    all the same; a commit that failed half-way kept the rows before the failure; a student
    was matched by e-mail address alone, also among deleted ones, and one that was there
    was left as it was; a new student without a `student_id` column got a made-up number.
- **What changes.**
  - *Exports* (`async_export_service.py`, written anew): a kind of record is one table (the
    same columns in every format) and a format is one writer. **Students, courses, grades
    and attendance, each as Excel, CSV or PDF.** The file is in the format of the request's
    body, the one the job is stored with; "excel" is read as xlsx; "dashboard", which
    nothing ever wrote, is refused; a job whose file cannot be written ends as "failed" and
    does not stay "processing". A CSV file has a byte order mark, so that Excel opens its
    Greek names; a PDF uses the fonts of the other PDF files.
  - *Who may see a job.* The state of a job and the list ask for `exports:view` or
    `exports:generate`: whoever may start a job may see how it went. No grant was changed.
  - *Imports* (`import_export_service.py`): a file with faults ends as "invalid" and cannot
    be committed; the faults are listed under the row's number as a spreadsheet shows it; a
    commit is all of the file or nothing of it; students and courses follow the rule of
    Utils > Imports (the same student ID or e-mail address, the same course code; one that
    is there is updated); a file of students needs the `student_id` column; a grade row is
    checked for its student, its course and its numbers.
  - *The page.* The three components go through the signed-in client. **Export Data** asks
    what and in which format (the date range and "include headers", which the server never
    looked at, are gone). The import wizard shows what the check found and has **Store the
    rows**. **History** lists the import and export jobs with **Download**. New texts in
    both languages.
- **Tests.** `test_import_export_panel.py` (28): every kind in every format is the file it
  is called, with its rows; the format of the request; "excel"; what nothing writes; a file
  that cannot be written; a teacher's job; an account without a role; a file with faults; a
  missing column; a checked file stored when committed and not before; a student who is
  there; a commit that fails; courses; grades with their category; the order of the lists.
  `ImportExportComponents.test.tsx` (11; the file held one test, which asserted that true is
  true).
- **Tried in a browser on a scratch copy, as an administrator.** The page opens with both
  lists answered. All twelve exports were saved and are what their names say (Excel files,
  PDF files with the Greek names in their text, CSV files with them). An import with a
  fault names its row and offers nothing to store; one without is stored only after **Store
  the rows**, and the students are then on the server. 85 requests of the panel, none
  refused. The Greek page was looked at.
- **Documents.** `docs/admin/IMPORT_EXPORT_GUIDE.md` says what the panel does now; the
  permission reference and matrix; a dated note on `EXPORT_API_REFERENCE.md`, which
  describes schedules, metrics and settings the application never had.
- **What it leaves.** The panel stays for administrators (the Control Panel). No template
  to download and no limit on rows. Exports made here are not in `GET /history`. The two
  ways to import students and courses remain (this panel, and Utils > Imports, which shows
  more and takes several files).

**2026-11-19: the database chosen in the installer reaches a new installation, and the
uninstaller says what it deletes** (PR 435, merged as `9fd729c26`; on the PR's commit CI's
backend job passed 1,900 tests with 55 skipped, the frontend job 2,125 and E2E 77, each at
its first try. Two of the things of the owner's go-ahead above.
Both were read from the scripts on 18 November and not seen on an installation; **no
installer was run for this either**.)

- **The database choice of the Docker wizard.** The wizard writes it to `.env` in the
  installation folder (`WritePostgresEnv`); `DOCKER.ps1` works with `config\.env` and never
  read the other file, so a new installation ran on its own SQLite database whatever the
  wizard was told.
  - *A new installation* (its `config\.env` was made in this run): `DOCKER.ps1` writes the
    wizard's choice into `config\.env` (`Sync-InstallerDatabaseChoice`: engine, `POSTGRES_*`,
    `DATABASE_URL`; what the first start generated, the secret key and the administrator's
    password, stays).
  - *An installation that already has a `config\.env`* keeps the database it runs on. This is
    the assistant's choice, and the careful one: every installation made so far ran on its own
    database whatever its wizard's file says, its records are there, and a switch at an update
    would look as if they were gone. When the wizard's file names another database,
    `DOCKER.ps1` changes nothing and says so (output and `DOCKER_INSTALL.log`).
  - *The wizard's database page* on an update showed what its own file of an earlier run
    said; it reads `config\.env` first now.
- **The uninstaller's second question** asked "Do you want to delete all user data?" and
  listed "Database (data folder)". Yes deletes the folders `data`, `backups`, `logs` and
  `config`; the database of the Docker edition is in the Docker volume `sms_data` or on a
  PostgreSQL server, and the one of SMS Lite in the user's AppData. **The question now says
  what it deletes, that the database is not among it, and where the database is.** Deleting
  the database from the uninstaller was not built: it cannot be tried here, and it would
  remove what cannot be brought back. Say so if it is wanted.
- **Two questions in Greek.** That question, and the wizard's question about an installation
  that is already there, were English text in the code; they are texts in both languages now
  (the Greek texts that existed were for a choice between update and "fresh install" that the
  wizard no longer offers).
- **Documents.** `INSTALLATION_GUIDE.md` (sections 2, 7 and 10). The installer's own
  `README.md` describes v1.18.11: it has a dated note and two repaired links, and was not
  rewritten.
- **Tests.** `test_installer_database_choice.py` (12): the function taken out of `DOCKER.ps1`
  and run on folders of two files (a new installation told PostgreSQL; told its own database;
  an installation that runs; the same server with another password; no file, no database, an
  engine it does not know; no `config\.env`), where the script calls it, the wizard's page,
  the uninstaller's text in both languages, and that every text the code asks for is there in
  English and in Greek.
- **Compiled, not run.** Inno Setup compiled the whole script without making an installer
  (`ISCC /O-`): it passes, and a copy with a deliberate mistake in the uninstaller's code
  fails. The wizard, the uninstaller and `DOCKER.ps1 -Install` were not run.
- **Not changed:** the copy the installer makes before an update still does not hold the
  database; `DOCKER_OPERATIONS.md`, the two `.rtf` pages and the rest of the installer's
  README are as they were.

**2026-11-19: permission keys are unique in every database, the tools nothing ran and the
unused page parts are gone, and CLAUDE.md's release text no longer ends with an upload by
hand** (PR 434, merged as `2f2f65a0d`; on the PR's commit CI's backend job passed 1,888 tests
with 55 skipped and the frontend job 2,125, and the E2E job passed (its count could not be
read: GitHub did not hand out the log). Three of the things of the owner's go-ahead above).

- **The unique index on a permission's key** (migration `e2b7c9d4a1f6`). The model says
  unique. Read from the migrations: on PostgreSQL revision `3af743932574` already makes
  `ix_permissions_key` a unique index, so **the shared database needs nothing and the
  migration does nothing there**; that revision skips SQLite, and a migrated SQLite database
  (every SMS Lite, a Docker installation on its own database) had no unique index on the key.
  The migration does nothing where a unique index or constraint is there; otherwise it first
  makes every key single (of rows that share a key the oldest stays and takes over the
  others' grants to roles and accounts; none are expected, and a database that has them must
  not fail to start because of them) and then makes the index. The way back leaves the index.
- **Deleted, on the owner's go-ahead ("the unused tools and page parts"; the list said
  "delete or keep", and nothing ran or used any of them):**
  - `src/backend/scripts/seed_permissions.py` (a second seed, "53 permissions", beside the one
    the application uses), `scripts/audit_router_permissions.py`,
    `scripts/validate_rbac_decorators.py` and `scripts/rbac_monitor.py` (all three looked for
    `backend/routers` where it was before the folders were rearranged);
  - `components/tools/DevTools.tsx` (a panel with "Add Sample Data" that no page imported)
    and `adminOpsAPI.generateSampleData`, which nothing called. The server never had that
    route: only the on-device worker of the Android app (`sw-local-api.js`) answers
    `POST /adminops/generate-sample-data`, and nothing calls it now. The worker was left as
    it is (it cannot be tried here without a device).
  - `PRE_COMMIT_HOOKS_GUIDE.md` (January 2026) describes three hooks of which none is
    configured; it has a dated note now and was not rewritten. The dated deployment records
    of January that name `rbac_monitor.py` are left as records.
- **CLAUDE.md, "Release Workflow"**, ended with `gh release upload vX.X.X
  SMS_Installer_X.X.X.exe`. The workflow on the tag builds, signs and uploads the installer;
  the text now says so, says to verify the published installer, and says never to upload or
  hand out the one built on this PC. The same line of `.claude/agents/release-manager.md` is
  corrected. Not touched, because the owner's list did not name it: CLAUDE.md's i18n
  example, which does not resolve as written (see the entry of PR 429).
- **Tests.** `test_permission_keys_unique.py` (4): before the migration a SQLite database
  takes a key twice; after it the database refuses; keys that are there twice become one and
  keep their grants, without a grant twice; it can run again and the way back leaves the
  index.
- **Not tried:** the migration on PostgreSQL (it is expected to find the index and do
  nothing; the smoke test before the release starts a database of v1.18.73 on PostgreSQL and
  upgrades it).

**2026-11-19: *Clear* on the Attendance page takes saved marks off** (PR 433, merged as
`aceaf1dcd`; on the PR's commit CI's backend job passed 1,884 tests with 55 skipped, the
frontend job 2,125 and E2E 77, each at its first try. One of the
things of the owner's go-ahead above. Found on 18 November while PR 430 was made: *Clear*
emptied the page, and two seconds later the marks were back.)

- **Why it did nothing lasting.** A sheet could only create and update
  (`attendance_sheet_service.py`). The page sent the sheet without the marks it had taken
  off, the server kept its rows, and the refresh after the save put them back.
- **What changes.**
  - *The server.* A sheet has a list of marks to take off (`attendance_deletes`: student and
    period), beside the one it had for ratings. Each is marked as deleted, as every delete
    here, and a slot that is taken off and marked in the same request ends with the new
    mark. It asks for nothing more than the sheet already asks (`attendance:edit`,
    `students:edit`): taking a mark off is part of editing the sheet, as changing it is.
    `DELETE /attendance/{id}` keeps `attendance:delete`.
  - *The page.* What the server holds, as far as the page knows, and the page no longer
    shows is sent as deletions (`removedAttendanceKeys`): with the autosave, with the sheet
    that is sent when a day is left, and in the offline queue. A server without the sheet
    endpoint is asked to delete the records one by one.
  - *A question before the whole day goes.* **Clear** above the list now deletes: when saved
    marks are among those it takes off, the page asks first ("This takes the saved marks of
    Students with saved marks on this day: N…"). One student's **Clear** is not asked about. This was the
    assistant's addition: say so if the question is in the way.
  - *The Greek label.* The button read **Άκυρο** ("Cancel") in Greek; it reads
    **Εκκαθάριση**, which is what the Greek guide already called it.
- **Tests.** `test_attendance_sheet.py` (14, six new: one mark, the whole day and marking it
  again, a slot taken off and marked at once, a mark that is not there, this day and this
  course only, the row kept as deleted). `useAttendanceSaveSync.marksKept.test.ts` (nine
  new: the hook with real state, one student, the whole day, a mark never saved, a sheet
  without deletions, the offline queue, the day left inside the two seconds, a server
  without the sheet endpoint).
- **Tried in a browser on a scratch copy** (two students marked and saved, then **Clear**):
  answered "Cancel", both marks stay and the server holds both; answered "OK", the marks are
  off at once, the next sheet carries two deletions, the server holds nothing, and the page
  loaded anew shows both unmarked. A mark that was never saved is cleared without a question
  and without a request. In Greek the button reads **Εκκαθάριση** and the question is Greek.
  Seven of the nine new hook tests fail on the hook as it was. Not tried in the browser: one
  student's **Clear** (the scratch course has no day with several periods; the hook's test
  covers it).
- **What it leaves.** A phone app newer than its server: a server from v1.18.69 to v1.18.73
  has the sheet endpoint and does not know the list, so there *Clear* still does nothing
  lasting. A sheet that waited in the offline queue deletes what it was told to when it is
  sent, also a mark somebody else made meanwhile (as it overwrites one).

**2026-11-19: a semester's session file is the teacher's too, and an import knows a grade by
its category as well** (PR 432, merged as `b470d8f00`; on the PR's commit CI's backend job
passed 1,878 tests with 55 skipped, the frontend job 2,116 and E2E 77, each at its first
try. Two of the things above).

- **Teachers and the session file.** "Who may import: both teachers and admins" was read on
  18 November as the import of students and courses (PR 425), and the session file stayed
  with the administrator. The role teacher now holds `sessions:manage`: the seed gives it in
  a new database, migration `9c41f7e2a6d3` in an existing one (data only: one grant for the
  teacher, the same for the administrator beside the wildcard, the permission row if a
  database lacks it; a database without roles is left to the seed; the downgrade takes the
  teacher's grant away). **The shared database gets this migration at the first start of
  this code.**
- **Two things stay the administrator's**, both changed here because the grant would have
  opened them:
  - *Returning the whole database to a backup.* `POST /sessions/rollback` replaces the
    database with the copy made before an import. It asked for `sessions:manage`; it asks for
    `adminops:restore` now, as every other restore does. No page uses it.
  - *Students' health information.* A session file can carry it, and an import stored it
    whenever recording was on. A file imported by an account that is not an administrator's
    is now imported without it, and what is stored stays as it is (the export already left
    it out for such an account).
- **What identifies a grade.** The session import (`routers_sessions.py`) and the older import
  behind Control Panel > Import/Export (`import_export_service.py`) recognised a grade by
  student, course and assignment name. The same assignment is kept under two categories on
  purpose (the owner, 15 November: rows 141 and 146), and those two were one record to both:
  with **Update Existing** the first record got the second row's category and mark and the
  second kept its old mark. **The category is part of the match now** (chosen: name and
  category, not the date as well, because a corrected date must not make a second grade). A
  grade without a category is matched with one without. The older import also took a deleted
  grade for the one meant; it no longer does. What this leaves: two grades of the same name
  and category on two dates are still one record, and a category renamed since the file was
  made gives a second grade.
- **Texts.** The help's answer on the session file, the guides that said "administrators
  only" (`SESSION_EXPORT_IMPORT_GUIDE.md`, the two import/export guides, the user guide in
  both languages, `RBAC_GUIDE.md` and its Greek twin, `RBAC_ADMIN_GUIDE.md`), the permission
  reference and matrix (26 permissions for the teacher, 53 grants in a new database; the
  endpoint table written anew by the application's own script).
- **Tests.** `test_teachers_session_file.py` (16): the migration (the grant and nothing
  else; taken back and run again; a database that lacks the permission; one without roles),
  a teacher's export and import, the return to a backup refused to a teacher and open to
  the administrator, an account without a role, health information in a teacher's file, two
  grades in two categories with "update" and with "skip", a grade without a category in four
  spellings, a deleted grade, and the older import. Five of them fail on the code as it was.
- **Not tried:** no page was opened as a teacher for this; the panel shows itself to whoever
  the server answers, and its tests cover that.

**2026-11-19: the `release-manager` agent and the `plan-review` skill run on a cheaper
model** (asked for by the owner after `/usage`: which models the subagents use, and a
cheaper one in the file that defines them where it fits the work. Each change was shown and
chosen before it was made. Nothing of the application changes.)

- **What the subagent logs of this project showed** (29 runs since October):
  `release-manager` said `model: inherit` and used the session's model in its four runs;
  `test-runner` and the built-in page reader were already on the cheapest model. The
  largest cost by far was the three document audits of 18 November (PR 429): they were
  already on the cheaper model, and their length was the cost (565 requests).
- **What changes.** `.claude/agents/release-manager.md`: `model: sonnet`.
  `.claude/skills/plan-review/SKILL.md`: `model: sonnet` and `context: fork`, so the audit
  runs as a separate agent and only its report comes back, instead of this plan being read
  into the main conversation.
- **Not tried.** Neither has been run since the change. The first use shows the model in
  the subagent's log. In a separate agent the skill's step 5 (the memory notes) may find
  nothing to read.
- **Not changed, by the owner's choice:** no default model for subagents is set
  (`CLAUDE_CODE_SUBAGENT_MODEL`). The built-in agents have no file of their own; their
  model is named on each call.

**2026-11-18: an installer built by hand takes tracked files only; the installation guide
read against the installer** (PR 431, merged on 19 November as `9616411fc`; on the PR's
last commit CI's backend job passed 1,862 tests with 55 skipped, the frontend job 2,116 and
E2E 77, each at its first try, and the job that runs the gate passed on Ubuntu and on
Windows. The last things named for a "continue" after PR 429:
`docs/operations/INSTALLATION_GUIDE.md`, the toast of a session import, the index of the
permission keys).

- **After the merge the guard was run in the main tree**, with its own script and the files
  as they lie there (about 570 untracked files under the backend folder besides the caches,
  three under `config`): it passes, every one of them is left out by the lines.

- **What an installer built on the developer's PC packed.** A wildcard line of
  `SMS_Installer.iss` (`Source: "..\..\..\src\backend\*"`) takes every file in its folder,
  tracked by git or not. The published installers are built by the workflow
  `release-installer-with-sha.yml` from a clean checkout, which holds tracked files only.
  `RELEASE_READY` also builds one locally, from the main tree, and there the two lines for
  `config\*` and `src\backend\*` found (counted in the main tree on 18 November; the local
  builds themselves were not unpacked, but Inno Setup was run on a sample folder with the
  two lines as they were, and it packed every one of these kinds of file):
  - `config\.env`, `config\environments\production.env` and its `.SECURE` copy: the PC's
    secret key and database password;
  - `src\backend\.keys\master.key`, the key of the encrypted backups;
  - 273 generated reports, 185 exports, four uploaded import files and 46 test result
    files (`src\backend\reports`, `exports`, `data`, `test-results`).
  - Nine such local builds lie in `infra\installer\dist` (v1.18.65 to v1.18.73, ignored by
    git). **None was published:** the v1.18.73 asset on GitHub is another file (87,360,944
    bytes against 90,266,856, another SHA-256). The copy installed on this PC from the
    v1.18.63 installer holds no packed `config\.env` (its uninstall data lists the files
    placed; the file there was made by `DOCKER.ps1` a minute after the install).
- **What changes.**
  - `SMS_Installer.iss` excludes those files on the two lines: `.env`, `*.env` and
    `*.env.SECURE` under `config` (the `*.example` templates stay), and `reports`,
    `exports`, `data`, `test-results`, `.keys` and `.mypy_cache` under the backend. None of
    these folders holds a tracked file. Tried with Inno Setup on the same sample folder:
    with the new lines it packs the code (a `routers_reports.py` and a `schemas\reports.py`
    included) and the `*.example` templates, and none of the others.
  - **The gate's "Installer Input Guard" now fails when a wildcard line would take a file
    that git does not track** and the line does not exclude
    (`scripts/validate_installer_release_inputs.ps1`). It used to look for database files
    only. It asks git once per folder and takes 3.5 seconds. A clean checkout passes; a
    working tree passes as long as every local file is excluded, so a new kind of local
    file stops the gate with its name instead of travelling in the next local build.
  - *What the guard found on its first run on CI.* The job that runs the gate on CI
    machines ("COMMIT_READY Smoke (quick)", Ubuntu and Windows) first runs the tests, which
    write `src\backend\pytest-results.xml` and `src\frontend\vitest-results.xml`; the guard
    named both and the job failed. A test run's reports are not part of an installer: the
    two lines leave them out now, with the other reports a run can write there
    (`.coverage`, `coverage.xml`, `htmlcov`; `coverage`, `.vitest`, `test-results*.json`,
    `test-output.log`, `e2e-results.txt`, `*.tsbuildinfo`). No tracked file has such a name
    (a test checks it), Inno Setup packed none of them from a sample folder, and with the
    two reports in place the guard passes. The new lines were also tried, read-only,
    against the files of the main tree as they lie there: the guard passes.
  - `DOCKER.ps1` no longer writes the first administrator's password into
    `DOCKER_INSTALL.log` when the installer runs it: the console shows it, the log gets the
    address and where the password is kept (`config\.env`).
- **The installation guide** (`docs/operations/INSTALLATION_GUIDE.md`, "Version 1.9.8",
  607 lines) is written anew from the installer's script, `DOCKER.ps1`, the Lite entry
  point and the Control Panel's texts (246 lines): which edition, what the wizard asks and
  does, the first sign-in, where the data and the backups are, updating, uninstalling.
  Nothing was installed for it, and it says so, with a list of what was never tried.
  `LITE_EDITION_GUIDE.md` named an installation folder (`C:\Program Files (x86)\SMS-UT\`)
  and a layout of files that the installer does not make; both are corrected, and two dead
  links. The README linked a Docker guide that does not exist.
- **The toast of a session import** read "Created: 3, updated: 2, errors: 1", and in Greek
  a singular beside two plurals: the three words were found in three places. They are asked
  for in the export texts by name now.
- **Tests.** `test_installer_packs_tracked_files_only.py` (8): the guard run against a
  throwaway repository (a tracked checkout passes; a local settings file, a key and an
  untracked note fail it and are named; what a line excludes is not counted; a line without
  `recursesubdirs`), the two lines of the real script, the reports of a test run, and this
  checkout.
- **Found and not changed** (read from the scripts by the helper that wrote the guide, and
  not tried on an installation; each is the owner's word or a later entry):
  - *The database choice of the Docker wizard may not reach the application* (**repaired in PR 435** for a new installation)*.* The wizard
    writes it to `.env` in the installation folder (`WritePostgresEnv`); `DOCKER.ps1` reads
    `config\.env` there and nothing was found that reads the other file. A new Docker
    installation would then run on local SQLite whatever the wizard offered. To settle it:
    one installation with the QNAP choice, then **System** > **Show System Health**.
  - *"Delete all user data" of the uninstaller does not delete the database* (**the question says so since PR 435**)*.* It deletes
    the folders `data`, `backups`, `logs` and `config`; the Docker edition's database is in
    the Docker volume `sms_data`, and Lite's in `%LOCALAPPDATA%\SMS_Native_Lite_Simple`.
    Neither is touched, and the question's own list says "Database (data folder)".
  - *The copy the installer makes before an update does not hold the database*, for the
    same reason: it copies the installation folder's `data` folder and the `.env` files.
  - *The permission keys are not unique in a migrated SQLite database* (**done in PR 434**)*.* Its `permissions`
    table has no index at all (read from a scratch database at the head revision): the
    application's own checks keep a key from being stored twice, the database does not. A
    migration that adds the unique index is a change to the shared database's schema: the
    owner's word. What the same migrations leave on PostgreSQL was not looked at.
  - *CLAUDE.md, "Release Workflow", ends with `gh release upload vX.X.X
    SMS_Installer_X.X.X.exe`* (**corrected in PR 434**, on the owner's go-ahead)*.* The workflow on the tag builds and uploads the installer;
    uploading the local build by hand would have published the files above. Not edited: the
    file is the owner's instruction to the assistant.
  - Stale texts that were not corrected: `infra/installer/windows/README.md` (it says the
    upgrade restores the `.env` files and offers a "Fresh Install", names an uninstaller
    file of v1.18.11 and links a file that does not exist); `installer_welcome.rtf` and
    `installer_complete.rtf` (a version of their own; "the container will be built and
    started", which the wizard does not do); the existing-installation box of the wizard
    is English only although Greek texts for it exist; `DOCKER_OPERATIONS.md` on what
    `-Install` does; `docs/misc/INSTALLER_STRATEGY.md` links the missing Docker guide.

**2026-11-18: a mark on the Attendance page is no longer lost** (PR 430, merged as
`30fc8cd30`; on the PR's last commit CI's backend job passed 1,854 tests with 55 skipped,
the frontend job 2,116 and E2E 77, each at its first try. Taken up from the E2E test that
needed a second try on the CI of PR 429, "should mark student attendance").

- **What happened.** The page replaced its marks with the server's answer whenever one
  arrived: the records of a day that was just chosen, and the refresh that follows every
  save. A mark made while such an answer travelled was dropped by it, and never saved,
  because the page then agreed with the server again. Seen in a browser on a scratch copy,
  with the server's answers held back as a far-away server holds them (the cloud VM, a
  phone on mobile data):
  - *A mark made before the chosen day's records had arrived:* the button went green and
    back to unmarked when the records came. If the save went out first, the page showed the
    student unmarked while the server held "Present". This is what the E2E test ran into on
    a slow runner.
  - *A mark made while the autosave of an earlier mark was on its way:* gone when the
    refresh after that save arrived. One sheet with one mark was sent; the second mark never
    reached the server. A teacher who marks a class with a pause of two seconds in it could
    lose the first mark after the pause, on any server that takes a moment to answer.
  - *A mark followed, inside the two seconds before the autosave, by another day, another
    course or another page:* dropped with the sheet. No request went out.
  - A refresh that failed after a save emptied the page of every mark, saved or not.
- **What changes** (`useAttendanceSaveSync.ts`). When an answer arrives the page keeps what
  the user changed since it last agreed with the server (`keepLocalChanges`: marks, ratings
  and observations), and what is kept is unsaved, so the autosave sends it. An answer that
  crossed a save is not used: the day is asked for again. What is unsaved when a sheet is
  left (another day, another course, another page) is sent on the way out, and queued when
  there is no connection. A refresh that fails leaves the page as it is.
- **Tests.** `useAttendanceSaveSync.marksKept.test.ts` (16): the hook with real state
  around it, for each of the cases above, the queue without a connection, and a sheet the
  server refuses. An E2E test, "keeps the marks made while the server is slow to answer":
  two students marked while the day's records and then a save are held back; on the old
  code it fails (no save ever goes out), on the new one both are stored.
- **Tried in a browser on a scratch copy, before and after:** the four cases, each with the
  server asked afterwards what it holds. Before: the mark lost in all four. After: kept and
  stored in all four.
- **The new E2E test itself needed a second try on its first CI run, and why is not
  known.** On the first try none of the page's requests passed through Playwright's
  `page.route`, and none was seen as an event, so the test waited for an answer it could
  not see. The page had done its work: the video of that try shows the mark kept and the
  "saved" message after five seconds. Looked at and ruled out here: the service worker of
  the production build (a page under its control had its requests routed, with `fetch` and
  with XMLHttpRequest), the on-device worker `sw-local-api.js` (only in the app's local
  mode), and the request layer (nothing withholds a request). Twenty local runs with
  service workers and eight without all passed at the first try. The test was rewritten to
  judge by what the page shows and what the server holds, never by a request it expects
  to see, and to skip, saying so, when nothing could be held back. Tests that wait for a
  response are open to the same thing; it was not seen on them.
- **The message after a save of the attendance read "File saved successfully"** (seen in
  that video): the page asked for a text without its namespace and found the one of the
  backup files. It has a text of its own now, "Attendance saved".
- **Found and not changed:**
  - ***Clear* does nothing lasting to saved marks.** It empties the page; two seconds later
    the marks are back, and the server never heard of it: a sheet only creates and updates
    attendance rows (`attendance_sheet_service.py`). The same holds for clearing one
    student. The user guide said that Clear "takes all of them away"; it now says what
    happens. To make Clear remove saved marks, the sheet needs a list of marks to delete
    (as it has for ratings), on the server, the page and the offline queue: the owner's word.
    **Done in PR 433 (above), on the owner's go-ahead of 19 November.**
  - Closing the browser or reloading the page inside the two seconds still loses the mark
    (the request of a page that is going away is not sent). The help already says to wait
    until "Changes pending..." has gone.
  - The lesson log and a student's notes save by themselves too, each with code of its own;
    they were not looked at for the same faults.

**2026-11-18: the older documents, read and corrected, and what the reading found in the
code** (PR 429, merged as `aeceec62f`; on the PR's commit CI's backend job passed 1,854
tests with 55 skipped, the frontend job 2,100, and E2E 75 with one more that passed on its
second try: see the end of this entry. The owner's message of that day, at the head of
todo 63: point 6, "About twenty-five older documents (admin and user) were not read: read
and correct as needed").

- **The documents.** Twenty-three: the 22 that `docs/user/INDEX.md` and todo 63 listed as
  not read, and `docs/admin/IMPORT_EXPORT_GUIDE.md`, which was in neither list. None was
  deleted or renamed, because other documents link to them; each was corrected in place or
  written anew, says at its head how it was checked, marks what is read from the code and
  was not tried, and says that its earlier text is in the repository's history. Together
  they went from 9,577 lines to 2,841.
  - *Roles and permissions:* `PERMISSION_MANAGEMENT_GUIDE.md` (now "Managing permissions
    through the API": the requests behind the pages, with bodies and answers),
    `RBAC_OPERATIONS_GUIDE.md` (what to check, what every start repairs, adding a
    permission), `RBAC_DATABASE_SCHEMA.md` (the tables, completed, and how a permission is
    resolved), `API_PERMISSIONS_REFERENCE.md` (for developers; no endpoint table of its
    own, the generated one in `PERMISSION_MATRIX.md` is the list), `RBAC_GUIDE.md` and
    `RBAC_GUIDE_EL.md` (the model on one page), and three records of January 2026 cut down
    to "what it found then, what is true today" (`RBAC_CODEBASE_REVIEW.md`,
    `RBAC_ENDPOINT_AUDIT.md`, `PERMISSION_MATRIX_ENDPOINT_MAPPING.md`).
  - **`RBAC_GUIDE.md` and its Greek twin recommended `AUTH_MODE=permissive` for production
    and said it still asked for a sign-in.** It does not: a request without a sign-in
    passes the permission checks. Both now say so, in bold.
  - *The user guide in Greek:* `ΟΔΗΓΟΣ_ΧΡΗΣΗΣ.md` is the text of `USER_GUIDE_COMPLETE.md`
    in Greek, with the names the Greek pages show (154 of its names in bold or in «» are
    texts of the Greek locale files; the others are headings and examples). It was not
    itself read against a running copy, and says so. `SMS_USER_GUIDE_EN.md` and `_EL.md`
    (the guide of version 1.9.7) are short notes that point to the current guide and keep
    the three things that were true and nowhere else.
  - *Starting the application:* `QUICK_START_GUIDE.md` and `ΓΡΗΓΟΡΗ_ΕΚΚΙΝΗΣΗ.md`, read
    against `DOCKER.ps1` and `NATIVE.ps1` (where the scripts are, what `-Install` and
    `-Setup` do, the password they generate and print); not run. **The README's "First-Time
    Login" published `admin@example.com` with a fixed password that no edition creates any
    more** (the server lists it among the known public ones); it now points to the Lite
    guide and the quick start.
  - *Features:* `IMPORT_EXPORT_USER_GUIDE.md`, `SESSION_EXPORT_IMPORT_GUIDE.md`,
    `RATE_LIMITING_GUIDE.md`, `RATE_LIMITING_QUICK_REFERENCE.md`, `THEME_GUIDE.md`,
    `THEMES_SUMMARY.md` (eight themes under Utils > Settings, not six in the Control
    Panel), `LOCALIZATION.md`, `README_PDF_CONVERSION.md`, and the admin
    `IMPORT_EXPORT_GUIDE.md` (the older panel of the Control Panel: which page to use
    instead, and its API).
  - `docs/user/INDEX.md` and `docs/INDEX.md` list them as corrected, not as "not checked".
- **Repaired, because a document or a page said something the application does not do:**
  - *The Rate Limits tab said "Changes apply immediately".* Tried on a scratch copy: the
    read limit saved as 3 per minute, the server reported 3, and eight reads in a row were
    still answered; after a restart the fourth was refused (429, `{"detail":"3 per 1
    minute"}`, no `Retry-After`). Each endpoint takes its limit when its module is
    imported. The tab and its two messages now say that a saved limit takes effect the next
    time the server starts (both languages); `ENV_VARS.md` lists the five
    `RATE_LIMIT_*_PER_MINUTE` variables, which it lacked. The limits were not made to apply
    at once.
  - *The session import promised a backup that most installations do not get.* The tip on
    the page and the help answer said "A backup is automatically created before import".
    The copy is made only where the database is a SQLite file
    (`routers_sessions.py`); on PostgreSQL, which the shared database and the cloud VM
    use, none is. Both texts now say to make a backup first.
  - *A role or a permission created, changed or deleted left no line in the audit log*, so
    PR 428's "every change" was not yet true. No page does these; the API does
    (`/admin/rbac/roles`, `/admin/rbac/permissions`, `/permissions`). They write an entry
    now: a role created, renamed, described anew or deleted (with how many accounts held
    it), a permission created, changed, switched off or on, or deleted (with how many
    roles and accounts held it); a save that changed nothing writes none. The Audit Log
    page has a sentence for each, and for three operations the server already wrote and
    the page showed as "Role changed" without the role (`bulk_assign_role`,
    `bulk_grant_permission`, `auto_assign_inherited`). The page's test now reads the
    operation names out of the three server modules, so one added there fails it until it
    has a sentence in both languages.
  - *Found while testing that: the accounts of a deleted role held the next role created.*
    On SQLite (no foreign-key enforcement, and the number of the last role deleted is
    handed out again) the rows in `user_roles` stayed and pointed at the new role. Seen in
    a test before the repair (`{'auditor', 'teacher'}` for an account that had been given
    "librarian"). Deleting a role now removes those rows itself, and creating one clears
    any that an earlier version left under its number. Reachable through the API only.
  - *Renaming a role or a permission to a name that exists answered 500* (the database
    refused the second row). It is a 400 now.
  - *The check of Utils > Imports dropped what it could not read.* The messages for a CSV
    row without a name, an address or a student ID, and for a CSV file offered for
    courses, were collected and then thrown away: the check showed the other rows, said
    nothing, and left **Confirm & Import** open. Each is a row with an error now, which
    closes the button as any other error does. (Found by the helper that read the import
    guide against the code; the new test fails on the old code.)
  - `USER_GUIDE_COMPLETE.md`, section 15, still said the application has no page for the
    audit log (it has since PR 428). The Greek page text of the ΜΙΕΕΚ theme had a wrong
    article ("με πράσινη τονισμό"). Comments in five modules still named viewer, guest
    and student roles, "83 requests per minute" and a dependency that is not used.
- **Tried in a browser, in English and in Greek, on a scratch copy:** a role created, given
  to an account, renamed, described, refused the name "teacher" and deleted, and a
  permission created, granted, switched off and on, described and deleted, all through
  the API; the Audit Log lists each with its sentence, its author and its details, and no
  row of `user_roles` is left for the deleted role; the Rate Limits tab's line and what it
  says after **Save Changes**; the tip of the session import.
- **Tests.** `test_audit_author.py` (27, eight new: the entries for roles and permissions,
  the role made after one was deleted, what an earlier version left behind, the two 400s);
  `test_imports_integration.py` (23, two new); `AuditLogPanel.test.tsx` (13, two new).
- **How it was done.** Three helpers read the documents against the code and the checked
  guides, each wrote the corrections for its own documents, and every file was then read
  by the assistant, with a script that looks up each quoted message, setting and
  permission in the code (43 of 43 found) and each name in bold among the page texts.
- **Found and not changed** (the owner's word, or a later entry):
  - *The session import recognises a grade by student, course and assignment name, not by
    category* (`routers_sessions.py`), and the older `/import-export/imports/grades` does
    the same. Two grades of one assignment in two categories, which the owner keeps on
    purpose (rows 141 and 146), are one record to both: with **Update Existing** the
    second overwrites the first, with **Skip Existing** it is left out. Two grades of the
    same name and category on two dates collapse the same way. Read from the code, not
    tried; the guide warns. What identifies a grade (name and category, or the date too)
    is a decision. **Done in PR 432: name and category.**
  - The older import path of the Control Panel's Import/Export panel (todo 62) marks a job
    "ready" also when rows have errors, recognises a student by the e-mail address among
    deleted ones too, and has no rollback, template or row limit, all of which its old
    guide promised. Read from the code.
  - *CLAUDE.md's own i18n example does not work as written:* `useTranslation()` without a
    namespace reads only the root texts, so its `t('common.save')` never resolves
    (`useTranslationKeys.test.ts` says so and guards it). `useLanguage().t('common.save')`
    or `useTranslation('common')` with `t('save')` do. Not edited: the file is the
    owner's instruction to the assistant.
  - The **Bulk Imports** limit of the Rate Limits tab covers one route that Utils >
    Imports does not use; the imports of that page count under **Heavy Operations**.
  - `GET /admin/rbac/change-history` lists three kinds of action, so a change to a
    permission's description or key (action "update") is in the Audit Log and not there.
    No page uses that request.
  - The toast of a finished session import may mix capital and small letters in
    "Created/Updated/Errors" (two namespaces hold the words); not tried.
  - Not looked at: `docs/operations/INSTALLATION_GUIDE.md` (the helper says it still
    tells the reader to unzip and run `.\DOCKER.ps1`), and the records under
    `docs/deployment/`, `docs/releases/`, `docs/training/` and `ACADEMIC_PRESENTATION.md`
    that describe the nine RBAC documents as they were ("1,050 lines covering daily ops").
  - Carried over from the reading and still open: the migration `d37fb9f4bd49` creates the
    index on a permission's key without "unique" while the model says unique (not checked
    on a real database; **done in PR 434**: a later revision makes it unique on PostgreSQL, a
    migrated SQLite database lacked it and gets it); the download links of the help are plain addresses that the
    Android app may not reach (not tried); the tools nothing runs and the two unused page
    parts (todo 63).
- **Seen on this PR's CI and not explained:**
  - *One E2E test passed only on its second try:* "Attendance Tracking › should mark
    student attendance" (`student-management.spec.ts`). On the first try the **Present**
    button of the test's student was clicked and had not turned green after ten seconds;
    on the second it did. The PR changes nothing of the Attendance page, and the five E2E
    runs before it (PRs 427 and 428, and three pushes to `main`) passed all 76 at once.
    Whether a click can be lost on that page while its list is still loading was not
    looked into: if it is seen again, start there. **Looked into the same day: it can, and
    in three more ways. Repaired in PR 430 (above).**
  - *The Auto-label workflow failed*, on this PR alone: GitHub's API refused the labeler
    with "too many files changed" (the diff removes 9,354 lines). It is not one of the
    required checks, and the label `requires:e2e` was on the PR from its opening.

**2026-11-18: the audit log says who did it, has a line for every change of an account, a
role or a permission, and a page shows it** (PR 428, merged as `f0f07e085`; on the PR's
commit CI's backend job passed 1,844 tests with 55 skipped, the frontend job 2,098 and E2E
76. The owner's message of that day, at the
head of todo 63: point 5, "Fix The audit log does not say who changed a role, and no page
shows it", and the last of the things to take up, "audit log entries that do not say who
changed a role").

- **No entry ever had an author.** The audit service names the author from a note on the
  request (`request.state.current_user`) that, by its own comment, an "auth middleware" was
  to set. There is no such middleware, and nothing else set it: every entry written through
  it, the imports and the data-subject requests included, had an empty `user_id` and
  `user_email`. The note is now made where the account behind a request is resolved
  (`remember_actor` in `backend/security/current_user.py`): its number and address, not the
  database object, because an entry is written after the endpoint's own commits.
- **Most changes had no entry at all.** Only the requests under `/admin/rbac` (Assign Role
  to User) wrote one. What User Accounts does (create an account, change its role,
  activate, deactivate, delete, reset a password) and what the Permissions Catalog does
  (grant and revoke, for a role or for one account) left no line, so the usual way of making
  somebody an administrator was not in the log. All of them write an entry now, and so does
  an account's change of its own password. A password is never in an entry; a deleted
  account stays in the log by its address; a refused request, and a save that changed
  nothing, leave none.
- **The page.** Control Panel > Maintenance > **Audit Log**, for administrators: When, Who,
  What and About, the newest first, 25 to a page, narrowed by what was done, by who did it
  and by a range of days. An entry is a sentence where the page knows what was done
  ("Changed the role of ... from Teacher to Administrator", "Granted audit:view to the role
  Teacher", "Set a new password for ..."), and the server's own words with its details where
  it does not. "Not recorded" stands for an entry without an author: the ones written before
  this change, and a request without a sign-in.
- **Seen in the browser and repaired: the time of an entry was two hours early.** The time is
  stored in UTC, SQLite hands it back without its zone, and a browser reads a time without a
  zone as local time. The answer now carries the zone.
- **Texts.** A help answer "Where do I see who changed what?" (82 answers); a section "The
  audit log" in the administrator's guide; the matrix, the reference and the user guide.
- **Tests.** `test_audit_author.py` (19): who is named, for each of the three panels'
  changes; that nothing secret is written; that a refusal and an unchanged save write
  nothing; the time with its zone. `AuditLogPanel.test.tsx` (11): the sentences, the
  filters, the pages, a refusal told from a failure, and a name for every action and kind of
  record in both languages.
- **Tried in a browser, in English and in Greek, on a scratch copy:** ten changes made as two
  administrators and a teacher (a role from Edit, a role revoked, a grant to a role and its
  revoke, a grant to one account, an account deactivated, reset and deleted, an own
  password, and a teacher's refused try to make itself an administrator); the page lists
  each of the nine that happened with the right author and none for the refused one; the
  filters by action and by author; a teacher is not shown the section.
- **Not changed:** the panel is offered to administrators only, although the API answers any
  account that was granted `audit:view`. Signing in and out is not written to the log.
  Entries of before this change keep their empty author.

**2026-11-18: what an account can do for itself, and what it is told** (PR 427, merged as
`3d465ab21`; on the PR's commit CI's backend job passed 1,825 tests with 55 skipped, the
frontend job 2,087 and E2E 76. From the owner's message of that day, at the head of todo 63: point 4, "A teacher has no page for
changing their own password, should have access there", and three of the four things to take
up: "the registration form's message that appears in two languages at once; a sentence
telling an account without access why its pages fail; the text of the one-page PDF behind the
help").

- **Every account changes its own password.** The form "Change Your Password" stood behind
  the administrator check of User Accounts, so the panel answered a teacher "Access Denied".
  It now shows an account that is not an administrator that form, and a line saying that the
  other accounts are managed by an administrator; the list of accounts and the form for a new
  one stay with the administrator. The panel also asks the account itself whether it is an
  administrator, where it waited for an effect: for a moment a teacher was shown the
  administrator's forms. Tried as a teacher with the Control API answering 404, as it does in
  Docker: the request is `POST /auth/change-password`, the old password is refused afterwards
  and the new one accepted.
- **An account without a role is told so**, by one line at the top of every page ("Your
  account has no role, so no page of records opens for it. Ask an administrator to give it a
  role."). It used to see a row of unrelated failures. Any word but Administrator and Teacher
  counts as no role; an administrator and a teacher see nothing.
- **The sign-in form's own messages are in the page's language.** It was the sign-in form,
  not the registration form: an empty address and an empty password were answered in Greek
  and English at once, written in the code, and an address that is not one with the server's
  English ("Validation failed: body.email — ..."). Three texts in both languages.
- **The Quick Guide** (the one-page PDF behind Utils > Help & Documentation) is written anew
  in both languages. It promised a "Help" button, video tutorials "coming soon" and support
  links, none of which exist; its Greek called the students "φοιτητές". It now gives the five
  steps to start, the pages, the account and where the help is, naming each button, tab and
  page as the application names it; `quickGuide.test.ts` finds every such name among the
  application's texts of that language, so a renamed button fails the test. A4, one page.
- **The Greek Quick Guide had no Greek letters on Docker.** The page was set in a font of the
  operating system; the Docker image installs none, so there it fell back to Helvetica, which
  has no Greek letters (read from the code and the image's packages; not looked at on a
  Docker copy). It is set in the DejaVu fonts the application carries, like the other PDFs.
- **Texts.** A help answer "How do I change my password?" (81 answers); the user guide
  (sections 1, 13 and 14), the administrator's guide, the matrix and the reference.
- **Tests.** `AdminUsersPanel.ownPassword.test.tsx` (7), `NoRoleBanner.test.tsx` (14),
  three changed and one new in `LoginWidget.test.tsx`, `quickGuide.test.ts` (4),
  `test_quick_guide.py` (10).
- **Tried in a browser, in English and in Greek:** the teacher's password change as above;
  the line for an account without a role on four pages, and none for a teacher or an
  administrator; the three messages of the sign-in form. The text of both PDFs was read back
  out of the files.
- **Seen and not changed:** the two download links of the help are addresses of the page's
  own origin (`/api/v1/help/user-guide/en`). In the Android app, whose pages do not come from
  the server, they would not reach it (read from the code, not tried on a phone).

**2026-11-18: the Weight of a grade counts** (PR 426, merged as `56b7e873f`; on the PR's
commit CI's backend job passed 1,815 tests with 55 skipped, the frontend job 2,061 and E2E
76. The owner's decision of that day, point 7 of the message at the head of todo 63: "The
Weight box of a grade: make it count").

- **What it was.** Grades > Grade Entry has a Weight box, and Grade History showed what was
  typed ("×3"). The number was stored and never read: the final grade took the plain average
  of a category's grades.
- **What it is.** Within its category a grade counts as often as its Weight says: 20/20 with
  weight 1 and 0/20 with weight 3 average 25%, not 50%. Grades of equal weight average as
  before. A grade without a weight, or with 0, counts once: the pages have always shown such
  a grade as "×1", and a grade that is recorded and silently left out would be worse than one
  that counts. Midterm Exam and Final Exam take their latest grade alone, so a weight changes
  nothing there. A day's rating from Attendance counts beside the weighted grades, with the
  multiplier of the category's rule.
- **What it means for the grades that exist.** A final grade changes where one category
  holds grades of different weights; nothing else changes. Which final grades of the real
  database that touches was not looked at.
- **The pages.** Under the Weight box a line says what the weight does. The box is closed for
  both exam categories: it was closed for the form's starting value only, and for "Midterm
  Exam" it stayed open and silently saved 1. On the card of Students > View Performance the
  average of a category is the weighted one, so that it agrees with the final grade, and a
  grade whose weight is not 1 is marked ("×3"). `total_items` of a category is the number of
  grades and ratings, where it was the sum of their weights.
- **Found in the browser and repaired: a grade of 0/20 shown as "10000.0%" with the letter
  A**, under Recent Grades on a student's profile. The fallback for the points possible stood
  on the quotient, and a quotient of 0 counted as "nothing there".
- **Left as they are:** the other averages of the application (a student's "Average", the
  class statistics, the projections of the Outlook) are plain averages over all the grades,
  whatever their category or weight. They are not the final grade and never followed its
  rules.
- **Texts.** The help answer on the Weight and the one on the final grade, in both languages;
  sections 7 and 8 of the user guide.
- **Tests.** `test_grade_weight_counts.py` (20): through the API for each case above, and a
  changed weight changes the final grade at once. `GradingView.weight.test.tsx` (7), four
  more in `CourseGradeBreakdown.test.tsx`, one more in `StudentProfile.test.tsx`.
- **Tried in a browser, in English and in Greek, on a scratch copy:** two homework grades
  with weights 1 and 3 give "Homework: 25.0%" and a final grade of 25; with a final exam of
  10/20 (rules 40 and 60) the final grade is 40; the history shows ×1 and ×3; the card shows
  25.0% and "×3"; the profile shows 0/20 as "0.0%" with an F.

**2026-11-18: two roles, "No role" for every other account, and nothing but the rows**
(PR 425, merged as `8b91caa2b`; on the PR's commit CI's backend job passed 1,795 tests with
55 skipped, the frontend job 2,049 and E2E 76. The E2E run was started by hand: the workflow
reads a pull request's labels from the event that opened it, and this time the label
`requires:e2e` was attached a moment later, so the run was skipped; the pipeline's own check
for the label cannot work at all, because it asks `gh pr view` without naming the
repository in a job that has no checkout, and throws the error away. The owner's decisions
of that day on the three choices the report on PRs 422 to 424 had left: "1. Who may import: both teachers and admins. 2. Student accounts: Remove "Student"
from the role boxes. 3. Viewer and Guest: Remove both considering Removing the built-in
permission list for accounts that never got a role row, which the note also asks for. It is a
larger change: a start-up step, and most test fixtures." The rest of that message is at the
head of todo 63.)

- **How the message was read.** Point 3 as "remove Viewer and Guest, and remove the built-in
  list as well". Point 1 as the import of students and courses from a file (Utils >
  Imports); a semester's session file (`sessions:manage`: grades and attendance of a whole
  semester in one file) stays with the administrator. If teachers are to have that too, it is
  one more grant. **Granted on 19 November: PR 432.**
- **What an account may do is what its rows say.** `backend/rbac.py` had a list of
  permissions for each word an account's Role column can hold, used when the account had no
  matching role row. It is gone, with the special case that let the word "admin" pass every
  `imports:` permission. A leftover word grants nothing any more.
- **Two roles.** `admin` and `teacher`. The Role column of an account holds one of them or
  `none` ("No role"). User Accounts offers Administrator and Teacher for a new account, and
  Administrator, Teacher and No role under Edit; Assign Role to User and the Permissions
  Catalog list the two roles; a message "to a role" goes to one of the two. The server refuses
  any other word (422).
- **A closed list of 44 permissions:** `*:*` and the 43 the endpoints ask for. The thirteen
  that were asked for without a row were added (`imports:create`, `imports:view`,
  `exports:view`, `sessions:manage`, four `jobs:`, two `diagnostics:`, `admin:manage`,
  `reports:create`, `analytics:export`), so each can be granted from the Permissions Catalog;
  the eight that opened nothing were removed. Two tests fail when an endpoint asks for a key
  without a row, or the list holds a key nothing asks for.
- **Teachers import.** The role `teacher` holds 25 permissions: the 20 it had that open
  something, the four `imports:` ones, and `jobs:view`. The last was found in a browser: the
  import ran, and the Imports tab could not follow it, because the job's status asked for a
  permission only the administrator's wildcard covered.
- **The step at every start.** Each account whose Role column says `admin` or `teacher` is
  given the row of that role if it lacks it (`backfill_role_rows`). Without it three kinds of
  account would have been left with nothing: the first administrator of an installation (the
  start creates it after it seeded the roles), an account from before the role tables, and one
  created with `python -m backend.db.cli.admin`. The bootstrap and that command now give the
  row themselves; the step also runs after a restore from a backup, with "Initialize RBAC
  Defaults", and at a start whose migrations failed (so that an administrator can sign in and
  see what went wrong). It never gives a role back: "No role" names none.
- **What the upgrade does to a database** (migration `5189ab647b5a`, data only, no table or
  column changes): an account whose Role column says student, viewer or guest becomes `none`,
  or keeps `teacher`/`admin` if it held that role too; the roles `viewer` and `guest` go with
  their grants and the rows that gave them to accounts; the eight permissions go, the thirteen
  come; `teacher` is granted the four `imports:` permissions and `jobs:view`. Changes an
  administrator made to what `teacher` holds, and grants to single accounts, stay. A copy of
  an older version keeps working against a database at this revision (it starts on a newer
  revision, and gives the word `none` nothing). The downgrade puts roles, permissions and
  standard grants back; it cannot know who was a Student, Viewer or Guest.
- **Found while the tests were adapted, and repaired: with the list gone, deleting the role
  `admin` would have locked every administrator out for good.** PR 422 had left renaming and
  deleting that role as they were, because an administrator without the role was served by
  the list. Without the list a deleted role left no administrator with anything, "Initialize
  RBAC Defaults" included, and a restart did not seed (the tables were not empty); a renamed
  one left every administrator created afterwards with nothing. The roles `admin` and
  `teacher` can now be neither renamed nor deleted (400), and a start puts a missing one
  back.
- **The pages.** The names of the permissions are a table of exactly the 44, in both
  languages, pinned to the server's list by a test (it had some sixty names, forty of them
  for permissions that never existed). The help has an answer on importing (80 answers), and
  its roles answer names two roles; the privacy notice says that students have no accounts.
  Two Greek misspellings on the Imports tab corrected.
- **Documents.** `PERMISSION_REFERENCE.md` rewritten (the sections "In the list, opening
  nothing" and "Asked for by an endpoint, not in the list" are gone with their contents; new:
  "Accounts without a role", with the step at start and the upgrade); the head of
  `PERMISSION_MATRIX.md` (three kinds of account) and `RBAC_ADMIN_GUIDE.md` (no read-only
  account any more; a section "After the upgrade"); `USER_GUIDE_COMPLETE.md` sections 10, 11,
  12 and 14.
- **Tests.** `test_two_roles_model.py` (15): the seed's shape; the step at start, also after
  failed migrations, for the bootstrap and for the command line; a teacher's import from the
  check to the finished job; what stays with the administrator; and the migration on a
  scratch database filled as the version before left one (ten kinds of account), up, down and
  up again. Eighteen test files had relied on the list or on the four roles: their accounts
  now get what a start gives (`started_installation` in `conftest.py`). Page tests for the
  role boxes, the message form and the name table.
- **Tried on running copies.** A database made by the code of `main` with ten kinds of
  account, then started with the new code: the two roles, 44 permissions, every Viewer, Guest
  and Student account "No role" and refused everywhere, the two accounts without rows working
  again, a grant to one account kept. In a browser, in English and in Greek: a teacher checks
  and imports a student and the tab shows the job as completed; the session panel still says
  the account may not use it; the role boxes offer what is written above; "No role" from Edit
  takes the access away and "Initialize RBAC Defaults" does not give it back; Overview lists
  2 roles and 44 permissions, each with a name. Every row of the matrix's table tried as an
  administrator, a teacher, an account without a role and without a sign-in.
- **What an installation will see at its first start of the next version:** accounts that
  were Student, Viewer or Guest are listed with "No role" and can do nothing until an
  administrator gives them a role. On the shared database that happens as soon as any copy of
  this code starts on it, the development server of the main tree included. A copy of an
  older version that still runs on the same database (the cloud VM, until it is updated)
  goes on working; "Initialize RBAC Defaults" pressed on such a copy would put the two roles
  and the eight permissions back (read from the older code, not tried).
- **Left as it is:** `exports:view` stays with the administrator (the export jobs are todo
  62); the rule in `backend/rbac.py` that lets an account with the word "student" read its own
  student record (no account can have that word any more; removing it touches nine endpoints);
  `src/backend/seed_database.py`, which still makes four roles and cannot run (it imports
  `models` from a path that does not exist).

**2026-11-18: the answers of Utils > Help & Documentation say what the pages do** (PR 424,
merged as `38f8052ae`; the last of what the owner's "continue" selected: "read the ninety-one
answers of the in-app help against the pages"; on the PR's commit CI's backend job passed
1,768 tests with 55 skipped, the frontend job 2,045 and E2E 76).

- **What it was.** 91 answers in 18 groups, most of them older than the pages. "Click Save
  Attendance" (no such button); "Only unexcused absences affect grades" (excused periods
  count towards both limits); "Operations → Export Center", "Operations → Backups",
  "Operations → Settings", "Operations → Reports" (the tab is Utils, the backups are under
  System); a "Power" tab (it is called System); themes "Light", "Dark" and "System" with a
  Save button (there are eight themes, none of those names, and no Save); "use sample data
  first" (no page offers sample data); ten charts for a dashboard (there are five); "the
  role tabs" of RBAC Configuration; a "performance multiplier" set in the rules (no page
  sets one). The Greek answers were older again, in two vocabularies ("φοιτητής" and
  "σπουδαστής"), beside two whole groups of texts that no page showed.
- **What it is.** 79 answers in the same 18 groups, in English and in Greek, written from
  the recordings of the pages of 17 November, the code, and an experiment for the grades.
  Every button, tab and page an answer names is named as the page names it, in each
  language. Twelve answers are gone: about things that do not exist (sample data, a System
  theme, a performance multiplier, the Windows installer) or that said nothing ("Can I
  disable autosave?"); four Docker answers became one, about what Control Panel >
  Operations is for. The texts no page showed are removed from both files.
- **Tried with grades on a scratch copy, because the help and the code disagreed.**
  - *The Weight of a grade does nothing.* Homework 20/20 with weight 1 and 0/20 with weight
    3 give a category average of 50%, the plain average. The page's own hint says "Higher
    weight = more important". The help and the user guide (which called it a multiplier)
    now say what happens; whether the box should count or go is todo 63.
  - *For Midterm Exam and Final Exam only the latest grade counts:* 10/20 and then 20/20
    give 100%.
  - *A day's rating counts like one more grade of its category.*
  - *The absence penalty of a course is real, and the user guide did not have it:* with a
    penalty of 2, two Absent periods took 4 points off (75% became 71%); an Excused and a
    Late period took nothing. Section 8 of the guide has it now.
- **The page ran every answer's lines together** into one paragraph ("1. Open … 2. Click …
  3. …"), in both languages: the answers are shown line by line.
- **"User Guide, Complete reference guide"** above the two PDF links is "Quick Guide, a
  one-page summary, as a PDF", which is what the links give.
- **Tests.** `helpContent.test.ts` (7): the page shows only texts that exist in both
  languages, the two files hold the same texts and none that the page does not show, and
  every name an answer puts in quotation marks is a text of the application in that
  language, so that a renamed button fails the test. `HelpDocumentation.test.tsx` (3).
- **Not read:** the text of the one-page PDF. **Not tried:** a scheduled report and a report
  sent by e-mail, from end to end; the answers say what the form offers.

**2026-11-18: an account whose last role is revoked is left with nothing** (PR 423, merged
as `dfd11a55c`; the first point of a note the owner sent that day, in answer to the four
decisions the report of the night before had left open: revoking the only role, who may
import, student accounts, Viewer accounts; on the PR's commit CI's backend job passed 1,768
tests with 55 skipped, the frontend job 2,035 and E2E 76).

- **What the note says, and what of it applies here.** Its four points: an account without
  a role is denied by default and a revoke takes effect at once; the permissions are one
  closed list, each one asked for by some endpoint and present in the database; a student
  account is tied to a student record or the choice "Student" goes; a Viewer has one
  coherent purpose or goes. Read against the code:
  - *Already so:* every check reads the account and its roles from the database at each
    request; the role in the sign-in token is not used, and the optional cache is emptied by
    any change made through the application. A revoke counted from the next request before.
  - *The mechanism the first point is about:* an account without role rows gets a built-in
    list for the word in its Role column (`backend.rbac._default_role_permissions`), and
    the endpoints that ask for the administrator role read that word. A revoke removed the
    row and left the word, so nothing was lost; "Initialize RBAC Defaults" then gave the
    role back, because it gives every account the role its Role column names.
- **What changed.** `POST /admin/rbac/revoke-role` makes the Role column follow the roles
  that are left: the highest of them, or `none` when the last is gone (it used to stay, and
  an administrator's became "teacher"). `none` is not a role and nothing is built in for
  it, so every permission check and every role check refuses the account; it can still sign
  in. The page says "The account has no role left…" after such a revoke, User Accounts
  lists the account as "No role" (EN) / "Χωρίς ρόλο" (EL), and a role given again, under
  Assign Role to User or in Edit, brings the access back. A permission granted to the
  account itself stays, as the administrator's own word about that account.
- **Seen on a scratch copy**, in English and in Greek: a teacher's only role revoked in the
  browser; students, courses, the Dashboard's figures and an export answered 200 before and
  403 after, for the sign-in the account already had and for a new one; "Initialize RBAC
  Defaults" changed nothing; Edit > Teacher > Save brought it back. Signed in, such an
  account lands on the Dashboard and sees the pages' failure messages, with no page error.
- **Not done, on purpose: taking the built-in list away altogether** (the note's "never let
  a leftover role name grant access"). It still serves an account that has no role rows
  because it never got any: a database from before the role tables, and most accounts the
  test suite creates. Removing it needs a start-up step that gives every such account its
  row first, and a pass over the test fixtures; offered to the owner as a next step.
- **Tests.** Backend `test_revoke_last_role.py`, 7 tests, all failing on the old code.
  Frontend: 2 added to `RBACPanel`, 1 to `AdminUsersPanel.roles`.
- **Documents.** The admin guide, the permission reference, the matrix and the user guide
  name the fifth kind of account, "No role", and say how the older versions behave.
- **The note's other three points wait for the owner's choice** (todo 63): who may import,
  student accounts, Viewer and Guest.

**2026-11-18: the small page repairs of todo 63, and what they uncovered** (PR 422, merged
as `bf6535bda`; on the PR's commit CI's backend job passed 1,761 tests with 55 skipped, the
frontend job 2,032 and E2E 76; the
owner's "continue" after a report that named five repairs as what it would take up: the two
places where a page shows the name of a text, the empty role list of the Permissions
Catalog with a guard for the administrator's full access, the blank permission names of the
Overview tab, saving a Viewer account from Edit, and the dates on a student's page). Each
was seen on a scratch copy before and after, in English and in Greek.

- **Pressing Save could turn an administrator into a teacher** (found while repairing Edit;
  the worst of the day). User Accounts replaced each account's role with the first of its
  role rows. An administrator who got the role under Assign Role to User has the rows
  teacher, admin, viewer, guest: the list said "Teacher", the Edit row said "Teacher", and
  **Save**, with nothing changed, sent `"role": "teacher"`. The server did as told. The list
  now shows the role the server sends with the account (which follows the highest role),
  and Save sends the role only when another one was chosen.
- **A Viewer or Guest account can be saved from Edit.** The role box shows the account's own
  role as a fourth entry, selected, and leaves it alone. Before, the box showed
  "Administrator" and the save was refused (422). Whether the two roles are offered for a
  new account stays with the owner's decision on read-only accounts (todo 63).
- **The Permissions Catalog can grant to a role and revoke from one.** Both role boxes were
  empty: the page asked `GET /rbac/roles`, which does not exist (`/admin/rbac/roles` does).
  The page's own test answered the wrong address too, so it could not fail. Seen in a
  browser: `audit:view` granted to the role teacher opened the audit log for a teacher,
  revoked it closed again.
- **The administrator's full access cannot be taken away any more.** Now that the page can
  send it, `POST /permissions/roles/revoke` refuses `*:*` for the role `admin`, as
  `POST /admin/rbac/revoke-permission` always did; the page refuses first, with a sentence.
  Looking for other ways found three, none sent by a page: switching the permission `*:*`
  off (`PATCH /permissions/{id}`), deleting it (two addresses) and renaming it. After the
  switch-off **a restart did not put it back** (the check at start looked for the grant, not
  at whether the permission was on): seen on the scratch copy, whose administrator stayed
  out of the account and role panels until the new code started. All are refused now, and
  the check at start repairs a database in that state. Renaming or deleting the *role*
  `admin` was tried as well and locks nobody out (the grants follow the role's number, and
  an administrator without the role gets the built-in list); those requests are unchanged.
- **The Overview tab names the permissions, and the Users tab the accounts.** Overview read
  a `name` the server never sent: 39 blank rows, and mappings with nothing after the arrow.
  It shows the key and a name in the page's language (20 of the 39 had none in either
  language; added). i18next splits a key such as `students:view` at the colon and answered
  "view", so the table of names is read whole. Users showed "User 3", "user_3@system",
  "Legacy role: user"; it lists every account with its name, address, number, Role word and
  roles, and says so when the list of accounts is refused. `rbacAPI.grantPermission`, which
  posted to an address that does not exist and was called by nothing, is removed.
- **The two names of texts, and four more.** "currentRules:" above a course's rules and
  "failedToLoadSemesters" in Session Export/Import have their texts. The session panel no
  longer raises an error for an account the server refuses: it says "Your account may not
  export or import a session. Ask an administrator." and offers no form (every request of
  the panel asks for the same permission). **Why they got through:** a test checks every
  key used through `useTranslation()`, none checked the application's own `useLanguage()`,
  which most pages use. `useLanguageKeys.test.ts` does now, and found four more:
  `localModeLabel` (the "Local" badge of SMS Lite, English for a Greek reader), `dialog`
  (the spoken name of a window without a title), and `other` and `noGradesAvailable` in the
  grade breakdown of a student's page, where two tests expected the raw names.
- **A student's page.** The dates of enrolment were labelled "Courses" (the word for the
  count on a student's row); they read "Enrolled:". **A correction of yesterday's entry:**
  the dates of "Recent Grades" are not missing for grades typed on the Grades page, which
  stores a "date submitted". They read "N/A" for a grade that has only a "date assigned"
  (one made through the API, as mine were, or brought by a session import). The table now
  shows either date, as the Grades page and the student card do, and a dash for none.
- **Tests.** Backend `test_permissions_role_grants.py`, 11 tests, 6 of them failing on the
  old code. Frontend: `AdminUsersPanel.roles` (4), `SessionExportImport` (4),
  `useLanguageKeys` (4), and additions to `RBACPanel` (3), `PermissionsPage` (1),
  `useSessionExportImport` (2) and `StudentProfile` (2).
- **Documents.** `RBAC_ADMIN_GUIDE.md`, `PERMISSION_REFERENCE.md` and the user guide said
  what the application did; they say what it does, with the old behaviour kept under "In
  v1.18.73 and earlier" for installations that are not updated.

**2026-11-17: the user guide says what the application does** (PR 421, merged as
`8eb82f9e9`; the owner's "continue": the rest of the last entry of todo 59; on the PR's
commit CI's backend job passed 1,750 tests with 55 skipped and the frontend job 2,012; E2E
does not run on a PR that changes documents only). `docs/user/USER_GUIDE_COMPLETE.md` is
written anew, 430 lines for 1,560. Nothing of the application changes.

- **What it was.** A text of 2025 about the application as planned: an installer
  "SMS_Installer_1.8.6.3", a default administrator "admin@example.com", navigation entries
  "Reports" and "Control Panel", a "System Settings" page (semester weeks, e-mail
  notifications, caching), keyboard shortcuts, attendance alerts at 70 and 80 per cent,
  `AUTH_MODE=permissive` as the recommended setting, and the advice to set
  `AUTH_MODE=disabled` when a sign-in fails. Its one checked part was the lesson log.
- **How it was checked.** A scratch copy with a course set up as a teacher would (rules, a
  schedule, a week of attendance, a lesson log, grades). Every page was opened as a teacher
  and as an administrator, and as a viewer and a student account for what they are refused;
  every window, tab and form was opened and its text and fields written down by a script
  (several thousand lines of page text), with every refused request.
- **What it says now.** Signing in and asking for an account; the frame of every page; the
  Dashboard; Students; Courses with rules, schedule and enrolment; Attendance with the day's
  rating, the lesson log and the absence table; Grades; how absences and the final grade are
  worked out; Calendar; Search; the six tabs of Utils; Analytics; System; what each kind of
  account may do; what the application does not have; what to do when something goes wrong.
- **The index of the user documents** (`docs/user/INDEX.md`) named neither this guide nor
  the notification guide and recommended keyboard shortcuts. It now lists what was checked
  and, apart, the fifteen older documents that were not.
- **A pointer** in `docs/deployment/QNAP_POSTGRES_SINGLE_SOURCE.md` led to a section of the
  old guide; it leads to the new one's.
- **Found on the way:** seven more entries of todo 63.

**2026-11-17: the three permission documents say what the application does, and a test
keeps them to it** (PR 420, merged as `a192ace59`; the owner's "continue", which takes up
the last entry of todo 59; on the PR's commit CI's backend job passed 1,750 tests with 55
skipped, the frontend job 2,012 and E2E 76). `docs/admin/PERMISSION_REFERENCE.md`, `RBAC_ADMIN_GUIDE.md` and `PERMISSION_MATRIX.md`
are written anew. Nothing of the application changes.

- **What they were.** Texts of the design of January 2026, kept as if they described the
  product: "26 permissions" with three the code never had ("notifications:broadcast",
  "imports:manage", "metrics:view"), a working Student role, tasks done with `curl` and SQL,
  a "migration guide" from v1.18.3 to v1.18.3, and a matrix in which a teacher could not add
  a student.
- **How they were checked.** What each endpoint asks for was read from the application's own
  route table (344 endpoints of the API and the Control API), not from the source by eye.
  Then a scratch copy (SQLite, `AUTH_MODE=strict`) was used as an administrator, a teacher, a
  viewer, a guest, a student account and without a sign-in: 52 requests for each, and every
  step of the administrator's guide in a browser, with what each click sends.
- **What they say now.** The matrix: the five kinds of account, 22 tasks with who may do
  them, what the pages show to whom, the rules of the Control API, and the table of all 344
  endpoints. The reference: how a request is decided, what the four roles hold, the 39
  permissions with what each opens, the eight that open nothing, the thirteen the code asks
  for that are not in the database, the checks that are not permissions, the three auth
  modes. The guide: accounts, roles, a read-only account step by step, how to take access
  away, what the Permissions Catalog can and cannot do, what to do when locked out, and what
  the application does not have.
- **The table is written by a program and the documents are tested.**
  `python -m backend.scripts.endpoint_requirements --write` writes the table of endpoints
  into the matrix. `test_permission_documents.py` (13 tests) fails when a document names a
  permission the code does not have, when the reference leaves one out or sorts it under the
  wrong heading, when what it says a role holds is not what a new database gets, and when
  the table is behind the route table. Against the old documents ten of the thirteen fail.
- **The index** (`DOCUMENTATION_INDEX.md`) sends an administrator to these three. The row
  named `PERMISSION_MANAGEMENT_GUIDE.md`, which has not been read (todo 63).
- **Found on the way:** two ways an account kept access it should not have had, repaired in
  PR 419 (below), and the entries of todo 63, none of them changed.

**2026-11-17: an account changed to "Student" no longer keeps its old access, and a deleted
account leaves nothing for the next one** (PR 419, merged as `31dd259f0`; not asked for:
both were found while the permission documents were being checked against a running copy, on
the owner's "continue", and repaired at once because each let an account do what the list of
accounts said it could not; on the PR's commit CI's backend job passed 1,737 tests with 55
skipped, the frontend job 2,012 and E2E 76). The server only; no database change, no page change.

- **The role "Student" took nothing away.** Changing an account's role to Student in Control
  Panel > Maintenance > User Accounts changed the word in the Role column and left the
  account's role rows as they were: "student" is not a role in the tables, and the code
  returned early for a role without a row. Seen on a scratch server: a teacher changed to
  Student went on reading, adding and exporting students and sending messages to all users;
  an administrator changed to Student still listed the accounts and gave itself a role. On
  every database, PostgreSQL included. Now the rows of the four built-in roles are removed
  whatever the new role is. A change between Administrator and Teacher worked before and is
  unchanged; a role made through the API, and a permission granted to the account itself,
  stay.
- **A deleted account's roles passed to the next account** (SQLite only). Deleting an
  account left its rows in `user_roles`, `user_permissions`, `notifications`,
  `notification_preferences`, `saved_searches`, `reports`, `generated_reports` and
  `custom_dashboards`. PostgreSQL removes them through the foreign keys; SQLite does not,
  because the application runs it without foreign-key enforcement (todo 61), and SQLite gives
  the next account the number of the last one deleted. Seen on a scratch server: an account
  created as a teacher straight after an administrator was deleted held the administrator's
  role. Now deleting an account does what its foreign keys say (the rows marked `CASCADE` go,
  the columns marked `SET NULL` are emptied), read from the models, so a table added later is
  covered. And because a database may still hold what an earlier deletion left, the same
  rows are cleared under a new account's number when the account is created, by an
  administrator or by registration.
- **Tests.** `test_account_role_leftovers.py`, ten tests through the API with the roles and
  permissions of a new installation: a teacher and an administrator changed to Student, back
  to Teacher, between Administrator and Teacher, a role outside the four; what a deletion
  leaves, what the next account gets, what stays for another account (`granted_by` emptied);
  rows planted under the next number before an account is created by an administrator and
  before one registers. On the old code nine of the ten fail; the tenth guards what already
  worked.
- **Checked on a running copy** (scratch SQLite, the fixed code, a database that still held
  an administrator's role row under the number of an account deleted before the fix): the
  next Student account got that number and no role, and was refused the students, the
  accounts and the audit log; a teacher changed to Student was refused at once with the
  sign-in it already had; after a deletion no table held a row of the account.
- **Not done.** The foreign keys of SQLite stay off (todo 61): this repairs the one place
  where it gave access away, not the setting. Nothing looks for rows that earlier deletions
  left under numbers no account will get again; they do no harm there.

### v1.18.73 and older

The records of v1.18.73 down to v1.18.66 are in part 4 of [`UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md`](./UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md), and those of
v1.18.65 down to v1.18.51 in part 1, word for word.

## 📋 Next todos

**The one list of open work**, highest priority first. Consolidated 2026-09-17 from the two
lists that used to hold it — in the PostgreSQL restore section and the smoke-test section —
which now point here. The evidence stays in those dated sections. When an item is done, remove
it here and mark it resolved where it was raised.

**Mandatory pre-flight before starting any new work:** check the repository's GitHub CI/CD state
for open PRs and failed or pending workflows, plus outstanding GitHub security and code-quality
findings (for example Dependabot, CodeQL, and quality-gate failures). Record material findings in
this list, then rank them against existing work by urgency and impact; security, broken CI/CD, and
release-blocking quality defects take priority for resolution. Do not treat a local clean working
tree as evidence that GitHub is clear.

*Everything from the original 2026-09-17 list is **done**, and so are the follow-ups it raised on 2026-09-21:*
*CI now runs the 9 restore round-trip tests against a `postgres:16-alpine` service (confirmed in the CI log),*
*the stale `import_export.spec.ts` was deleted as a broken duplicate of `feature_127_import_export.spec.ts`,*
*and GradingView now fetches a student's courses with one `getByStudent` request instead of one per course*
*(active enrolments only, matching the per-course endpoint; `GradingView.enrollments.test.tsx` fails on the old code).*
*What is left is below.*

**Open work as of 2026-12-30, late morning.** The cloud VM, the Docker test install and the
owner's phone are on v1.18.91 (the top of this plan). Still waiting on others: todo 95 (a Pillow release) and GitHub's
purge ticket. **Nothing else is open that needs no decision.**

**Open work as of 2026-12-30, morning.** The dependency updates of 30 December and Dependabot
alert 351 are dealt with (under "In v1.18.92"). Unchanged: the cloud VM and the test install
stay on v1.18.90 until the owner says otherwise; todo 95 (a Pillow release, still 13.0.0) and
GitHub's purge ticket wait on others. **Nothing else is open that needs no decision.**

**Open work as of 2026-12-29, evening.** v1.18.91 is released with todos 97 and 98 (the top of
this plan). The cloud VM and the Docker test install stay on v1.18.90: an update needs the
owner's yes. Still waiting on others: todo 95 (a Pillow release) and GitHub's answer on the
purge ticket. **Nothing else is open that needs no decision.**

**Open work as of 2026-12-29, late morning.** Todos 97 and 98 are done (under "In
v1.18.91"), on `main` and unreleased: a release needs the owner's yes, and the Android fix
reaches the phone only with one. Still waiting on others: todo 95 (a Pillow release) and
GitHub's answer on the purge ticket. **Nothing else is open that needs no decision.**

**Open work as of 2026-12-29, morning.** The cloud VM and the Docker test install are on
v1.18.90 (the top of this plan). Todo 97 is done (under "In v1.18.91"). Still waiting on others:
todo 95 (a Pillow release) and GitHub's answer on the purge ticket. **One item is open that needs
no decision: todo 98.**

**Open work as of 2026-12-29, after the release.** v1.18.90 is released (the top of this plan)
and was the latest release when checked. The cloud VM and the Docker test install are on
v1.18.89: **each update to v1.18.90 needs the owner's yes** (the test install from its Updates
page, which the owner presses; the VM from the tag; no migration on either). Still waiting on
others: todo 95 (a Pillow release) and GitHub's answer on the purge ticket. **Two items are open
that need no decision: todos 97 and 98.**

**Open work as of 2026-12-28, evening.** v1.18.90 is being released (the owner: "release the 28
December updates"), with the PDF export fixes under "In v1.18.90". The cloud VM
and the test install stay on v1.18.89 until the owner says otherwise.

**Open work as of 2026-12-28.** The week's Dependabot updates are merged (under "In
v1.18.90"). No open pull request, no Dependabot alert, no `startup_failure` run, and
`main`'s CI/CD, E2E and Android build are green on `84e6e1e64`. The one code-scanning alert is
still #1951 (todo 95), and Pillow's latest release is still 13.0.0. Todo 96, filed and fixed
the same day, is under "In v1.18.90"; CI/CD and E2E are green on it too
(`d3625d4cb`). The cloud VM and the Docker test install were then updated to v1.18.89 on the
owner's word (the top of this plan). **Nothing else is open that needs no decision.**

**Open work as of 2026-12-22, after the release.** v1.18.89 is released (the top of this plan).
Pre-flight before it: no open pull request, no Dependabot alert, `main`'s workflows green on
`66adde89c`, no `startup_failure` run. **One code-scanning alert is open** (#1951, "Unified
Security Audit": the Pillow advisory of todo 95). It comes from `ci-cd-pipeline.yml`'s
consolidated SARIF upload, which does not use #600's ignore, and it is regenerated on every
push to `main` until Pillow has a fix. The cloud VM and the Docker test install are on v1.18.88:
**each update to v1.18.89 needs the owner's yes** (the test install from its Updates page, which
the owner presses; the VM from the tag; no migration on either). **Nothing else is open that
needs no decision.**

**Open work as of 2026-12-22.** The Dependabot batch of 21 December is merged (under "In
v1.18.89"); #579 was closed and replaced by #588 (Capacitor 9). `main`'s CI/CD had been red
since mypy 2.5.0 came out; #584 fixed it, and every workflow is green on `525c9980c`. Unreleased
at the time: the dependency updates, #569's test change and #588, which moves the Android app to
Capacitor 9 and so **drops Android 7** (minimum API 26) for everyone who updates to v1.18.89.
Todos 93 and 94 are done, in #590 and #591; todo 95 waits for a Pillow release, not for a
decision.

- **Todo 95: drop the Pillow ignore when Pillow ships a fix** (waits for a release, not for a
  decision). `backend-deps.yml` ignores GHSA-rr9w-vmjp-9cg9 (#600). When a Pillow release newer
  than 13.0.0 lists it as fixed, remove `--ignore-vuln GHSA-rr9w-vmjp-9cg9` there, and
  `test_audit_ignores.py` with it; the audit then checks the installed Pillow again. Pillow is
  not pinned (`reportlab` pulls it), so CI gets the release by itself: look at PyPI and at the
  Sunday audit run (27 December and after). Code-scanning alert #1951 (the same advisory, from
  the CI pipeline's SARIF) closes by itself then; dismissing it before is the owner's call.
  Looked 2026-12-28: the 27 December audit passed (run 52030093360, with the ignore), and PyPI's
  latest Pillow is 13.0.0.
- ~~**Todo 97: the analytics PDF's categories table passes the page's edge with more than 13
  categories.**~~ **Done 2026-12-29**, under "In v1.18.91".
- ~~**Todo 98: the Android app's heartbeat goes to the wrong address in its first session.**~~
  **Done 2026-12-29**, under "In v1.18.91".
- ~~**Todo 96: the release script stops on a locked `ruff.exe`.**~~ **Done 2026-12-28**, under
  "In v1.18.90".
- ~~**Todo 92: Capacitor 9 for the Android app.**~~ **Done 2026-12-21 (#588)**, under "In
  v1.18.89". Released in v1.18.89.
- ~~**Todo 93: the app's offline cache never installs inside the Android app.**~~ **Done
  2026-12-22 (#590)**, under "In v1.18.89": `favicon.ico` is out of the precache
  list. Found in todo 92's phone test: Capacitor's local server answers `/favicon.ico` with an
  empty response on purpose (`WebViewLocalServer`, the same in 8.6.3 and 9.2.0), so the
  service worker's install failed. Released in v1.18.89.
- ~~**Todo 94: `config/mypy.ini` has sections that match nothing, and `mypy` is only a
  floor.**~~ **Done 2026-12-22 (#591)**, under "In v1.18.89". Found with #584: mypy
  runs on `src/backend` from the repository root, so it names every file `src.backend.…`
  (`mypy -v` shows it), and none of the eight sections written for `backend.…` modules applied
  to a checked file (`--warn-unused-configs` lists only four of them as unused). The routers,
  `admin_routes`, `error_handlers`, `main` and `report_exporters` were type-checked all along;
  renaming the sections to `src.backend.…`, as the first version of #584 did, would have
  switched that off. They are deleted, and `mypy` is pinned exactly (it was a floor, which turned
  `main` red on 21 December before Dependabot's pull request arrived).

**Open work as of 2026-12-14, after the release.** v1.18.88 is released (the top of this plan).
Todo 91 (a port test that failed on a port Windows had just reserved) is fixed in #569.
The Docker test install and the cloud VM are on v1.18.88 (the top of this plan). The
Dependabot batch of 14 December came at 07:24 local (#561 to #568; #568 replaced the first
npm group, #563) and is merged, as is #569 (under "In v1.18.89"). **Nothing is
open that needs no decision:** no open pull request and no open Dependabot or code-scanning
alert. Unreleased on `main`: the dependency updates and #569's test change. A release needs
the owner's yes. The next Dependabot batch is due on Monday, 21 December. Later that day the
Oracle free trial ended; the VM stays (Always Free) and runs a keep-alive service since #570.

**Open work as of 2026-12-14.** The owner: "go for todos 58, 65 and 68". All three are closed
and in part 5 of the archive. 58 needed no work: its two items are the owner's decisions, which
stand, and the migration runners have not drifted apart. 65 and 68 were seen on real
installations on the development PC that night, in a guided test with the owner clicking. 65
works: an uninstall answered No keeps the `.env` files and the data folders. 68 did not: SMS
Lite never came back after its Update, and Setup's "launch" ran it as administrator; #559 fixes
both, seen working in a packaged SMS Lite built from it (under "On `main` since v1.18.87"). The
owner's Docker test install and SMS Lite folder are as before (v1.18.87, healthy). Found the
same night and decided by the owner ("remove exit-all, then release v1.18.88"): todo 90, the
broken `exit-all` endpoint, removed in #560 and moved to part 5. **Next: release v1.18.88**
(the owner's yes, 2026-12-14), the first whose SMS Lite comes back by itself after its next
Update. Unreleased on `main`: as below, plus #559 and #560. The list of open work holds nothing
else.

**Open work as of 2026-12-13.** The pre-flight of 13 December found no open pull request, no
open Dependabot or code-scanning alert, and `main`'s CI/CD and E2E green on `e0aa17942`, but
the scheduled "Backend Dependency Audit" red on four new `orjson` advisories with no fix. #558
removes the unused pin (under "On `main` since v1.18.87"). The next Dependabot batch is due on
Monday, 14 December. Unreleased on `main` as of 9 December below, plus #558. A release needs the
owner's yes; todos 58, 65 and 68 are unchanged (the paragraph of 2026-12-04).

**Open work as of 2026-12-09.** #542 is proven (under "On `main` since v1.18.87"): the
Dependabot patch updates of 7 December were approved and merged by themselves. The pip pull
requests of that day (#543 to #547) were red because of `filelock` 4.2.4's new advisories on
`main` and the OpenTelemetry set split over three of them; #556 (`eaf135316`) fixed both, and
the rebases that followed closed #545 and #547. Merged since: #557 (the pip group that
replaced #543), #544 (`cryptography` 51), #546 (`keras`) and #555 (the frontend's npm group,
74 updates, `6bab6280b`). **Nothing is open that needs no decision:** the pre-flight of 9
December found no open pull request, no failed or "startup failure" run in the last 40, no open
Dependabot or code-scanning alert, and `main`'s CI/CD and E2E green on `6bab6280b`. The next
Dependabot batch is due on Monday, 14 December. Unreleased on `main`: #541, #542, #556 and the
dependency updates #557, #544, #546 and #555. A release needs the owner's yes. What the list
still holds is in the paragraph of 2026-12-04 below (todos 58, 65 and 68), unchanged. The
paragraph that follows is the state of 2026-12-04, kept as it was.

**Open work as of 2026-12-04.** The pre-flight found two workflows that GitHub had stopped
since 2 December (`pull_request_target`, now blocked on public repositories); #542 (merged the
same day, `b6c2bd620`) moves both to `pull_request` (under "On `main` since v1.18.87"). **Open, and it needs no work, only the
next Dependabot pull request** (expected on Monday, 7 December): that Dependabot's update is
approved again and that a patch update merges by itself. If it does not, the pull request's
"Auto-approve Dependabot" run says why. Unreleased on `main`: #541 and #542, tests and CI
only, nothing for an installation. Nothing else is open that needs no decision. **What this
list still holds** (the closed todos 40, 54, 88 and 89 moved to the archive the same day):
todo 58, where two of the owner's choices stand (PostgreSQL 14.18 on the NAS "for now", the
two migration runners "keep deferred"); todo 65, fixed and seen, except that an uninstall
answered "No" keeps the `.env` files (no uninstall since); todo 68, fixed, waiting to be seen
at a real update of an installed SMS Lite. The paragraph that follows is the state of
2026-12-03, kept as it was.

**Open work as of 2026-12-03.** v1.18.86 is released (the top of this plan) with #539; the
cloud VM runs it since 06:17 UTC on 3 December, and the Docker test install since 08:49 local
the same day, updated from its page with no click, no window and a timeline that followed every
phase: **todo 40 is proven to the end** (the top of this plan). The timeline's SMS Lite lines
on Docker, found by that update, are fixed in v1.18.87 (released the same day, under "In
v1.18.87"). The cloud VM runs v1.18.87 since 14:29 UTC the same day, and the Docker test
install since 17:24 local, updated from its page. The commit gates that hung on the development
PC that evening (the Store edition of `pwsh`) are fixed in #541 (under "On `main` since
v1.18.87"). Nothing else is open that needs no decision. The paragraph that follows is the state
of 2026-12-02, kept as it was.

**Open work as of 2026-12-02.** v1.18.85 is released (the top of this plan). Todo 89 was fixed
on 2026-12-02 (under "In v1.18.85"). The owner, the same day ("continue with all
5", then three answers): passlib removed (done, same section); release v1.18.85 (done); the
Docker test install's update from the page (done, no click; the hidden rebuild and the timeline
are proved only by the next update); the cloud VM on v1.18.85 (done); the new SMTP key in the
home app (done: the owner said on 2026-12-02 it was saved there earlier). Since then, #539 (the
Updates card after an update) is on `main`, unreleased; a release needs the owner's yes.
The paragraph that follows is the state of 2026-11-25, kept as it was.

**Open work as of 2026-11-25.** v1.18.82 is released (2026-11-25, the top of this plan) and
the cloud VM runs it (the same day, the owner: "update the VM to v1.18.82"; its first start
migrated the shared database to `e5c1a7d9b3f2`). The owner's Docker test install on the dev
PC runs v1.18.83, updated from the page on 2026-12-01. Still open: todo 40's last step, an
update from the page that finishes by itself. Run on 2026-12-01, it finished after one click
on the installer's question, and the page then reported a failure; #528 and #529 fix both,
proven only at updates from the page: the next release's update shows no click and a correct
ending, the one after it the timeline (its Lite half was done on 2026-11-21 and found that the
Update of an installed SMS Lite could never save its download, fixed in v1.18.79). Todos 65
and 68, found by that test (65, the uninstall entry in Settings → Apps;
68, SMS Lite running elevated after its own Update), fixed in v1.18.79 and proven only at a
real update from the page; todo 58's PostgreSQL 14 on the NAS (the owner stays on 14.18 for
now) and its smaller items, each the owner's call or deferred by the owner. Nothing in this
list waits for work that needs no decision: todo 88 (two smaller things seen on 2026-12-01) was
fixed the same day (#530 and #531). Closed
on 2026-11-25: todos 75 to 78, 80 to 85 and 87,
every point done and released in v1.18.81 or v1.18.82, all moved to part 5 of the archive
(the earlier moves are listed at the end of this list). Moot: `viewer` and `guest` getting
403 on the Dashboard overview, since those roles no longer exist (PR 425 turned them into "No
role").

**v1.18.83 released 2026-11-28** (the top of this plan): the Attendance page lists only the
courses taught on the selected day; no database change. The cloud VM runs it since the same
evening (the owner: "update the VM to v1.18.83").

**GitHub housekeeping: done (2026-12-01), under "On `main` since v1.18.83".** #523 merged on
the owner's go; the backlog purge from this PC deleted 3,532 runs, 1,535 artifacts, 42 caches
and 26 deployments; #524 (retries) and #525 (the `glob` advisory) followed. Since #527 runs
are kept 7 days instead of 30 (the owner's choice); a second purge from this PC deleted the
3,454 runs that fell outside, which left 943 runs on GitHub. The workflow keeps it tidy every
night at 02:00 UTC. Nothing is left for the owner.

**The cloud VM's backups and its watch (todos 55 and 54): nothing is left for the owner.** Since v1.18.71 the cloud
VM backs up the shared database once a day, and a restore of its first backup was proven;
since v1.18.72 it reports to a monitoring service, and a failed backup puts a notice in the
administrators' bell; the owner set the service up and its test mail arrived. Since the
night of 2026-11-16 the VM's backup key and one backup are also on the dev PC, and since
2026-11-17 the key is in a third place: the owner put it, with a note on how to check a copy
and how to restore, into the vault of their own cloud storage, which opens only after a
second identity check. Since 2026-11-21 every backup is also copied off the VM, to Oracle
Object Storage every 6 hours, watched by a second check: the copy by hand now and then is no
longer needed (todo 55, closed on 2026-11-22 and moved to part 5 of the archive). **The shared database's PostgreSQL 14 reached its
end of life on 2026-11-12, and no newer image runs on the NAS; the owner stays on 14.18 for
now** (todo 58).

**Order of work, set 2026-11-19** (the owner, after the list of what waited: "create a suitable
plan order to accomplish all pending tasks and suggested, and continue"). That word covers the
v1.18.75 release, todo 52 stage 2, todo 55 (b) and (c), and the two decisions of todo 61. It
does not cover, and each is asked for afterwards: a release after v1.18.75, updating the cloud
VM, and todo 52 stage 3 (it measures on the VM). One heavy local job at a time (a gate, the
release run, a whole suite); while the release runs detached, only text is read and written.
Where the list left a choice open, the entry says which one the assistant took.

1. PR 441 (the Updates tab sends the login token): merge when CI is green; the plan notes of
   PRs 437 to 441 and todo 40's Android half (done on the owner's phone, 2026-11-19).
2. ~~**Release v1.18.75 with PRs 437 to 441 only.**~~ **Done 2026-11-19** (status block). First, so that the large changes below do not
   ride on it: the isolated smoke test, `RELEASE_READY`, the Docker build check, the tag, the
   published files checked.
3. Todo 55 (b) and (c): try the key on the 22 older backups (decrypted in memory, nothing
   written out), then repeat the restore drill on a fresh backup taken off the VM, since
   v1.18.74 changed the database.
4. Todo 61, SQLite foreign keys: a read-only count of rows without a parent, then enforcement
   switched on only for a database where that count is zero; a database that has such rows
   keeps working as today and logs what it found (the assistant's choice: it cannot refuse a
   change an installation could make before).
5. Todo 61, failures answered with 200: router by router, the page that calls it read first and
   changed in the same PR.
6. Todo 52 stage 2: router by router, each its own PR, measured before and after with the
   measurement of stage 1; it stops at the first router whose tests fail for a reason that is
   not understood.

**Steps 3 to 6 done, 2026-11-19/20:** step 3 as above; step 4 in PR 442 (`e7e730e8a`); step 5
in PR 443 (`c44f0df40`), as one PR for the four routers rather than one per router; step 6 in
PR 445 (`3750dc1bf`), as one rule applied by a script in one PR rather than 35 (the entry says
why). Step 6's first suite run found that the rate-limit guard had never looked at `async def`
endpoints; PR 444 (`190936bf7`) gave those 51 write endpoints their limit first. All four
are under "In v1.18.76". **All of it was released and put on the cloud VM on 2026-11-20 (the
owner: "do all three ... A v1.18.76 release with PRs 442 to 445. and also Update the cloud
VM"); stage 3 was measured the same day, and PR 447 (the `/health` fix it found) is on the VM
since 07:54 UTC (the owner: "add the fix"; top of this plan).** What waits for the owner's
word: the next release.

**Older entries that are still open:** none. The last three, 58, 65 and 68, were closed on
2026-12-14 and moved to part 5 of
[`UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md`](./UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md), word for word,
with the closed entries that stood between them in its part 2.

**Where the rest went (2026-11-15, todo 57).** The closed entries of this list, the notes that
stood between them (the Tailwind 4 migration, the dependency rounds, the September and October
follow-ups) and the dated sections from September 29 back to June 15, 2026 are in
[`UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md`](./UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md), word for word. A section this plan names and
does not contain is there.
On 2026-11-20 the closed todos 44, 48, 52, 53, 56, 57, 59, 60, 61, 62 and 64 went to part 5 of it, and the records of v1.18.73 back to v1.18.66 to part 4. Todo 63 followed on 2026-11-21, every point of it done, and todo 55 on 2026-11-22 (the owner: "yes, archive todo 55"). Todos 66, 67 and 69 to 74 followed the same day, all done (66, 67 and 69 to 72 released in v1.18.80, 73 and 74 on `main` since). Todo 50 followed the same day, its two optional chores settled by the owner. Todos 75 to 78, 80 to 85 and 87 followed on 2026-11-25, every point done and released in v1.18.81 or v1.18.82. Todos 40, 54, 88 and 89 followed on 2026-12-04, with the dark-theme design calls that closed this list (settled on 2026-11-20): 40 proven to the end on 2026-12-03 (the top of this plan), 54 with nothing left to do, 88 and 89 fixed and released in v1.18.84 and v1.18.85. On 2026-12-14 the closed todos 58, 65 and 68 went there too.

## 🗄️ Historical Archive (Feb–Aug 2026)

Older release-cycle logs (Feb 2026 Phase 6 work through the many v1.18.25
publication/preparation snapshots, April 2026) have been moved to
[`UNIFIED_WORK_PLAN_ARCHIVE_2026_H1.md`](./UNIFIED_WORK_PLAN_ARCHIVE_2026_H1.md)
to keep this file focused on current/recent state. Nothing in the archive
reflects current app state — check the sections above and `CHANGELOG.md`
for that.

The records from June 15 to early November 2026 (v1.18.29 to v1.18.65, the closed todos and
the dated sections) followed on 2026-11-15, into
[`UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md`](./UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md).

## 📖 Documentation

### For Developers

**MANDATORY READ (10 min total):**
1. [`docs/AGENT_POLICY_ENFORCEMENT.md`](../AGENT_POLICY_ENFORCEMENT.md) - Non-negotiable policies
2. [`docs/AGENT_QUICK_START.md`](../AGENT_QUICK_START.md) - 5-minute onboarding
3. This file - Current work status

**Key References:**
- [`README.md`](../../README.md) - Project overview
- [`DOCUMENTATION_INDEX.md`](../DOCUMENTATION_INDEX.md) - Doc navigation
- [`docs/development/DEVELOPER_GUIDE_COMPLETE.md`](../development/DEVELOPER_GUIDE_COMPLETE.md) - Complete developer guide

### Archive

- [`UNIFIED_WORK_PLAN_ARCHIVE_2026_H1.md`](./UNIFIED_WORK_PLAN_ARCHIVE_2026_H1.md) - Feb–Aug 2026 history (Phase 6 work through the v1.18.25 release cycle)
- [`UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md`](./UNIFIED_WORK_PLAN_ARCHIVE_2026_H2.md) - June to November 2026: v1.18.29 to v1.18.65, the closed todos and the dated sections, as they stood in this plan

---

## ⚙️ Critical Policies (Read Before Starting Work)

### Testing

❌ **NEVER**: `cd src/backend && pytest -q` (crashes VS Code)
✅ **ALWAYS**: `.\infra\scripts\testing\RUN_TESTS_BATCH.ps1`

### Deployment

❌ **NEVER**: Custom deployment procedures
✅ **ALWAYS**: `.\infra\scripts\dev\NATIVE.ps1 -Start` (dev) or `.\infra\scripts\dev\DOCKER.ps1 -Start` (prod)

### Planning

❌ **NEVER**: Create new backlog docs or planning docs
✅ **ALWAYS**: Update this file (UNIFIED_WORK_PLAN.md)

### Pre-Commit

❌ **NEVER**: Commit without validation
✅ **ALWAYS**: Run `.\infra\scripts\ops\COMMIT_READY.ps1 -Quick` first

### Work Verification

❌ **NEVER**: Start new work without checking git status
✅ **ALWAYS**: Run `git status` and check this plan first

---

## 🔄 How to Use This Document

### Daily Workflow

1. Check the status line and most recent section at top
2. Update with completed work before moving to next task
3. Run `git status` to verify clean state

### Before Commit

1. Run `.\infra\scripts\ops\COMMIT_READY.ps1 -Quick`
2. Verify all tests passing
3. Update this document with completed items
4. Commit with clear semantic message

### When Starting New Phase

1. Archive completed phase to `UNIFIED_WORK_PLAN_ARCHIVE_*.md`
2. Update "Current Status" with new phase
3. Create detailed timeline for new phase
4. Mark features complete as you finish them

---

## 📞 Contact & References

**For Questions:**
- See [`CONTRIBUTING.md`](../../CONTRIBUTING.md)
- Reference [`docs/AGENT_POLICY_ENFORCEMENT.md`](../AGENT_POLICY_ENFORCEMENT.md) for policies
- Check [`DOCUMENTATION_INDEX.md`](../DOCUMENTATION_INDEX.md) for navigation

**Repository:**
- GitHub: https://github.com/bs1gr/AUT_MIEEK_SMS
- Branch: `main`

---

*See the top of this document for current version/status — this footer no longer duplicates it to avoid drifting out of sync (it previously sat unmaintained for 2.5+ months).*
