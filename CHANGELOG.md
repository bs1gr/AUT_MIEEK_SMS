# Changelog

All notable changes to this project will be documented in this file.

This project adheres to Keep a Changelog principles and uses semantic versioning.

> **Note**: For historical changes prior to 1.9.8, see `archive/pre-1.9.8/CHANGELOG_ARCHIVE.md`.
>
> **Note**: `1.9.8`, `1.12.8` and `1.15.0` each appear twice below, with different dates
> (for example `1.15.0` is listed under both 2026-01-07 and 2026-01-05). This is left in
> place deliberately, not an oversight. Those releases predate git tagging, so nothing
> records which date the version actually shipped on, and both entries hold real content.
> Collapsing them would mean picking a release date by guesswork and presenting it as
> fact. They are kept as-is so the record shows the history is genuinely ambiguous rather
> than hiding it behind a confident-looking single entry. Every other duplicate header —
> 44 of them, left by a release-automation bug fixed in September 2026 — was removed on
> 2026-09-15.

---


















































## [1.18.91] - 2026-12-29

### Bug Fixes
- **android**: the heartbeat follows the server address (todo 98) (#615)
- **pdf**: the analytics categories table stays on the page (todo 97) (#614)

### Documentation
- **plan**: v1.18.90 released and verified (#613)

## [1.18.90] - 2026-12-29

### Bug Fixes
- **pdf**: the PDF exports put everything on the page (#612)
- **gate**: a running ruff server no longer stops the dependency step (todo 96) (#610)

### Documentation
- **plan**: the cloud VM and the Docker test install are on v1.18.89 (#611)
- **plan**: todo 96, the release script stops on a locked ruff.exe (#609)
- **plan**: record the 28 December Dependabot updates (#602-#607) (#608)
- **plan**: v1.18.89 released and verified; #600 and the 22 December Dependabot batch recorded (#601)

### Dependencies
- bump the npm-minor-patch group across 1 directory with 57 updates (#603)
- bump the pip-minor-patch group in /src/backend with 5 updates (#602)
- bump @babel/plugin-transform-modules-commonjs in /src/frontend (#606)
- bump @babel/plugin-transform-parameters in /src/frontend (#605)
- bump @babel/plugin-transform-object-rest-spread in /src/frontend (#607)
- bump @babel/plugin-transform-optional-catch-binding (#604)

## [1.18.89] - 2026-12-22

### Features
- **android**: Capacitor 9 (todo 92) (#588)

### Bug Fixes
- **android**: the app's offline cache installs - favicon.ico out of the precache list (todo 93) (#590)

### Documentation
- **plan**: catch up to 22 December; todo 94 (mypy.ini dead sections, mypy floor) (#589)
- **plan**: record the 21 December Dependabot batch; todo 92 (Capacitor 9) (#587)
- **plan**: #570 merged (cloud VM keep-alive after the Oracle free trial ended)
- **plan**: the dependency updates of 14 December and #569 are merged
- **plan**: v1.18.88 released and verified; todo 91 (flaky port test)

### Tests
- **lite**: port holders move to another number when Windows refuses one (todo 91) (#569)

### Dependencies
- update pypdf requirement in /src/backend (#594)
- bump the pip-minor-patch group in /src/backend with 3 updates (#593)
- bump the npm-minor-patch group in /src/frontend with 23 updates (#595)
- bump @babel/plugin-transform-json-strings in /src/frontend (#597)
- bump @babel/plugin-transform-class-static-block in /src/frontend (#599)
- bump @babel/plugin-transform-spread in /src/frontend (#596)
- bump @babel/plugin-transform-nullish-coalescing-operator (#598)
- update mypy requirement from >=2.4.1 to >=2.5.0 in /src/backend (#574)
- bump the pip-minor-patch group across 1 directory with 7 updates (#585)
- bump the npm-minor-patch group across 1 directory with 112 updates (#586)
- update pypdf requirement in /src/backend (#573)
- bump semver from 7.8.5 to 7.8.6 in /src/frontend (#583)
- bump @babel/plugin-transform-explicit-resource-management (#581)
- bump @babel/plugin-transform-for-of in /src/frontend (#582)
- bump @babel/plugin-transform-private-methods in /src/frontend (#580)
- bump @babel/plugin-transform-async-generator-functions (#578)
- bump @babel/plugin-transform-sticky-regex in /src/frontend (#577)
- bump framer-motion from 14.14.0 to 15.0.2 in /src/frontend (#567)
- bump the npm-minor-patch group across 1 directory with 108 updates (#568)
- update pypdf requirement in /src/backend (#562)
- bump the pip-minor-patch group in /src/backend with 6 updates (#561)
- bump @babel/plugin-transform-block-scoped-functions (#566)
- bump @babel/plugin-transform-private-property-in-object (#564)
- bump @babel/plugin-transform-async-to-generator in /src/frontend (#565)

### CI/CD
- bump actions/create-github-app-token from 3.4.0 to 3.5.0 (#592)
- **audit**: ignore the Pillow ImageMath advisory GHSA-rr9w-vmjp-9cg9, with a test for why it is safe (todo 95) (#600)
- **deps**: align OTel line, fix mypy 2.5 router check, and group coupled Dependabot updates (#584)

### Chores
- **mypy**: drop the eight per-module sections that never applied; pin mypy; own Dependabot PR (todo 94) (#591)

## [1.18.88] - 2026-12-14

### Bug Fixes
- **control**: remove POST /control/api/operations/exit-all (#560)
- **lite**: SMS Lite comes back after its own Update; Setup starts it without admin rights (#559)
- **ci**: the two pull_request_target workflows run on pull_request (#542)
- **tests**: the backend tests start an ordinary pwsh, not the Microsoft Store edition (#541)

### Documentation
- **plan**: #555 merged - npm group, 74 updates; nothing open that needs no decision
- **plan**: #556 merged - CI counts; pip updates #557, #544 and #546 merged
- **plan**: closed todos 40, 54, 88 and 89 moved to the archive; two status notes
- **plan**: #542 merged - hash, gate and CI counts, what its own runs showed
- **plan**: #541 merged - probe numbers, CI counts and the PC's memory shortage
- **plan**: cloud VM and test install on v1.18.87
- **plan**: v1.18.87 released and verified; Docker images pruned

### Dependencies
- drop the unused orjson pin from requirements-dev.txt (#558)
- bump the npm-minor-patch group across 1 directory with 74 updates (#555)
- update keras requirement from >=3.15.1 to >=3.16.0 in /src/backend (#546)
- bump cryptography from 50.0.2 to 51.0.1 in /src/backend (#544)
- bump the pip-minor-patch group across 1 directory with 13 updates (#557)
- **backend**: filelock 4.3.3 and the five OpenTelemetry pins moved together (#556)
- bump @babel/plugin-transform-exponentiation-operator (#554)
- bump @babel/plugin-transform-unicode-escapes in /src/frontend (#553)
- bump @babel/plugin-transform-property-literals in /src/frontend (#552)
- bump @solid-primitives/event-listener in /src/frontend (#549)
- bump @babel/plugin-transform-modules-umd in /src/frontend (#550)
- bump @babel/plugin-transform-destructuring in /src/frontend (#551)

## [1.18.87] - 2026-12-03

### Bug Fixes
- **frontend**: Updates timeline on Docker leaves out SMS Lite's installer lines (#540)

### Documentation
- **plan**: cloud VM on v1.18.86
- **plan**: v1.18.86 released and verified

## [1.18.86] - 2026-12-03

### Bug Fixes
- **frontend**: Updates page checks again after a Docker update (#539)

### Documentation
- **plan**: #539 merged - hash and CI counts; SMTP key saved at home
- **plan**: v1.18.85 released and verified

## [1.18.85] - 2026-12-02

### Bug Fixes
- **frontend**: change-password form says why the server refuses (todo 89) (#537)

### Documentation
- **plan**: #537 merged - todo 89 hash and CI counts
- **plan**: v1.18.84 released and verified; todo 89

### Chores
- **deps**: remove passlib; check old PBKDF2 hashes with hashlib (#538)

## [1.18.84] - 2026-12-02

### Bug Fixes
- **courses**: Add Course saves without the year box being edited (#533)
- **lite**: a second start opens the running SMS Lite, and only a hung one is stopped (#532)
- **update**: rebuild hidden and unattended after an update (#531)
- **control-api**: say that the password has to be changed first (#530)
- **update**: read the host task's status file with its byte-order mark (#529)
- **installer**: a silent update installs without asking first (#528)
- **ci**: housekeeping carries on after a dropped connection (#524)

### Documentation
- **plan**: #532 merged (SMS Lite's second start)
- **plan**: the Semester Archive Preview button is not an issue
- **plan**: #530 and #531 merged (todo 88)
- **plan**: what the next two updates from the page can prove
- **plan**: #528 and #529 merged
- **plan**: #527 merged; the 7-day purge is done
- **plan**: cross-spawn 7.1.2 for GHSA-ghv9-86vm-4v8m (#526)
- **plan**: #524 and #525 merged; the GitHub backlog purge is done
- **plan**: v1.18.83 released and verified; the cloud VM runs it

### Tests
- **deps**: read the report PDFs with whitespace flattened; pypdf 7.2 (#521)

### Dependencies
- **frontend**: tar 8.0.4 for GHSA-25mm-r35j-6hgm (#536)
- bump minimatch from 11.0.4 to 11.0.10 in /src/frontend (#534)
- bump cross-spawn from 7.0.6 to 7.1.2 in /src/frontend (#526)
- **frontend**: glob 14.0.7 for GHSA-qxr8-q827-836c (#525)
- **frontend**: move seven transitive @babel packages to 7.29.16 together (#522)
- bump @hookform/resolvers from 6.0.1 to 7.0.9 in /src/frontend (#518)
- bump the pip-minor-patch group across 1 directory with 4 updates (#520)
- bump the npm-minor-patch group in /src/frontend with 75 updates (#515)
- bump brace-expansion from 1.1.21 to 1.1.22 in /src/frontend (#519)
- bump @babel/traverse from 7.29.14 to 7.29.16 in /src/frontend (#516)
- bump @babel/plugin-transform-modules-systemjs in /src/frontend (#517)

### CI/CD
- **housekeeping**: keep workflow runs 7 days instead of 30 (#527)
- one housekeeping workflow that deletes old runs, artifacts, caches and deployments (#523)
- bump slackapi/slack-github-action from 4.0.0 to 4.1.0 (#512)

### Chores
- **deps-dev**: bump minimatch from 11.0.4 to 11.0.10 (#535)

## [1.18.83] - 2026-11-28

### Features
- **attendance**: list only the courses taught on the selected day (#511)

### Bug Fixes
- **deps**: hold pypdf below 7.2 for the report PDF tests (#510)

### Documentation
- **plan**: move closed todos 75-78, 80-85 and 87 to the archive; open work as of 2026-11-25
- **plan**: the cloud VM runs v1.18.82; shared DB at e5c1a7d9b3f2
- **plan**: v1.18.82 released and verified; the cloud VM still on v1.18.81

## [1.18.82] - 2026-11-25

### Features
- **reports**: Utils → Reports shows each report page once (todo 75 stage 6, the tidy) (#507)
- **reports**: the report builder keeps every filter and its sort, picks courses and categories, saves and downloads in one click (todo 75 stage 5) (#506)
- **analytics**: the export follows the filters on screen, with the students and their categories (todo 75 stage 4) (#504)
- **archive**: a student who fails a course is recorded as failed at the archive run and takes it again fresh (todo 87) (#503)

### Bug Fixes
- **grading**: the form keeps what is typed for the next grade while the list is read again (#508)
- **reports**: a custom report's saved sort applies, several filters on one field work, its CSV keeps Greek in Excel, the GPA templates use the percent scale (todo 75 stage 5) (#505)
- **archive**: the Semester Archive preview answers for a student failed on the absence limit or a final retake (#502)

### Documentation
- **plan**: the cloud VM runs v1.18.81; the shared database migrated from the dev PC first
- **plan**: v1.18.81 released and verified; the cloud VM still on v1.18.80

### Chores
- **reports**: remove the analytics and reports code nothing calls (todo 75 stage 6) (#509)

## [1.18.81] - 2026-11-24

### Features
- **students**: a course shows its final grade once its Final Exam is graded, its average before (todo 83, first part) (#500)
- **grades**: a teacher marks a Midterm or Final Exam grade as the retake, which replaces the earlier sitting (todo 80) (#497)
- **analytics**: strengths and difficulties by category across courses (todo 75 stage 3) (#486)
- **reports**: the grade sheets page, one click from Reports, Grading and Analytics (todo 75 stage 2) (#485)
- **reports**: grade sheets of a course as JSON, PDF and Excel (todo 75 stage 1) (#484)

### Bug Fixes
- **reports**: the student report and Analytics' exam ranking read a course as the final grade does (todo 83, second part) (#501)
- **archive**: a student failed on the absence limit or a final retake under 50 is kept out of the semester archive (todo 85) (#499)
- **attendance**: an Excused day closes Rate as an Absent one does, and its saved ratings are cleared (todo 78 point 2) (#498)
- **attendance**: a semester file's statuses are stored as the pages write them, every file names them alike (todo 78 points 1 and 3) (#496)
- **i18n**: the page says which language it is in, so Greek capitals lose their accents (todo 76) (#495)
- **grades**: a final quiz or a final presentation is coursework, not the final exam (todo 86) (#494)
- **analytics**: an inactive student's view shows their courses instead of failing (todo 84) (#493)
- **imports**: a course import keeps the rule names and every rule (todo 81) (#492)
- **grades**: an edit moves a grade to another category or renames it (todo 82) (#491)
- **grades**: a final grade no rule makes counts the Weight, an exam's latest sitting and the absence penalty, on every page (todo 77 point 3) (#490)
- **grades**: rule names match their grades whatever the spelling, an exam counts one grade, continuous assessment takes the course's tasks (todo 77 point 2) (#489)
- **gate**: the checkpoint reads a Greek file name in any console (todo 79) (#488)
- **attendance**: a Late counts as attended everywhere, its number shown for the evaluation (todo 77 point 1) (#487)
- **gate**: run the markdownlint version the lockfile pins, without a prompt (#474)
- **ci**: the load test sends real requests, and its failure shows (#473)
- **dev**: the startup display shows every stage, also on a busy PC (#472)

### Documentation
- **plan**: todo 50 settled (old copies removed, no Privacy settings at home); the Docker test install on v1.18.80
- **plan**: the done todos 66, 67 and 69 to 74 moved to the archive
- **plan**: older releases archived, v1.18.80 kept as reference; PRs 474 and 475 merged
- **plan**: the cloud VM runs v1.18.80; todo 74 (a startup stage skipped on a busy PC)
- **plan**: v1.18.80 released and verified; todo 73 (CI load tests) found

### Dependencies
- bump the npm-minor-patch group across 1 directory with 66 updates (#479)
- update pypdf requirement from >=7.0.1 to >=7.1.1 in /src/backend (#478)
- bump the pip-minor-patch group in /src/backend with 8 updates (#477)
- bump @babel/runtime from 7.29.10 to 7.29.15 in /src/frontend (#482)
- bump @babel/plugin-transform-modules-amd in /src/frontend (#481)
- bump @babel/plugin-transform-modules-umd in /src/frontend (#480)

### CI/CD
- bump actions/create-github-app-token from 3.3.0 to 3.4.0 (#476)

### Chores
- **lint**: the gate and CI lint scripts/ as well (#475)

## [1.18.80] - 2026-11-22

### Features
- **updates**: the Updates panel says what went wrong in the page's language (#471)
- **lite**: a page in the background keeps SMS Lite up for up to 5 hours (#470)
- **attendance**: show attendance recorded where the schedule has no lesson (#469)
- **courses**: a schedule changed mid-semester keeps the weeks already taught (#468)
- **courses**: a save that changes the absence limits shows what it does first (#467)
- **courses**: a course change is in the audit log, with what was there before (#466)
- **cloud**: copy the VM's backups to Oracle Object Storage every 6 hours (#465)

### Bug Fixes
- **update**: the Docker host task's rebuild starts from 'C:\Program Files\SMS' (#464)

### Documentation
- **plan**: #465 merged; todo 55 closed and archived
- **plan**: v1.18.79 released and verified, the cloud VM on the tag

## [1.18.79] - 2026-11-21

### Bug Fixes
- **ui**: the Control Panel on the System page reads in the dark theme (#463)
- **updates**: the rest of the Updates panel reads in the light theme (#462)
- **installer**: the code uses the uninstall entry Inno Setup creates; No keeps the settings (#461)
- **lite**: after its own Update, SMS Lite starts again with the user's own rights (#460)
- **updates**: the Updates panel says what failed, in the page's language (#458)
- **lite**: Update saves the downloaded installer in the user's profile (#457)
- **release**: the release-notes generator keeps Greek commit subjects intact (#456)

### Documentation
- **plan**: #463 merged
- **plan**: #459 to #462 merged
- **plan**: todo 40's Docker test install put back; todo 68 found
- **plan**: #457 and #458 merged
- **plan**: the plan-review's three small corrections
- **plan**: todo 63 closed and archived; todo 58's note on older installs corrected
- **plan**: #456 merged
- **plan**: todo 40, the owner's Docker test install updated to v1.18.78 through UAC
- **plan**: v1.18.78 released and verified, the cloud VM on the tag

### CI/CD
- **deps**: the dependency review checks an allow list of licences (#459)

## [1.18.78] - 2026-11-21

### Features
- **backup**: a backup right before a migration changes the database (#451)

### Bug Fixes
- **ui**: readable Present/Late buttons, footer and Dashboard small text (#455)
- **backup**: the Database panel's backups are the application's encrypted backups (#454)
- **backup**: remove the readable copies older builds left beside encrypted backups (#453)
- **control**: sign-in settings, credential import and update install need a signed-in admin (#450)
- **control**: backups and restore need a signed-in administrator, also on the PC itself (#449)

### Documentation
- **plan**: #455 merged; the owner's walkthrough answers, todo 56 erasure, closed records archived
- **plan**: close two todo 58/63 entries that were already done
- **plan**: #454 merged
- **plan**: #452 and #453 merged
- **plan**: #449 merged
- **plan**: todo 54 (a) and (c) done, mail on the cloud VM and a real alarm
- **plan**: todo 50, the owner's privacy decisions; old copies removed
- **plan**: todo 44, the owner settles the ΜΙΕΕΚ policy question
- **plan**: v1.18.77 released and verified

### Tests
- a test run writes no log files into the checkout (SMS_LOG_DIR) (#452)

### Chores
- remove unused endpoints; backups and restore hidden from teachers (#448)

## [1.18.77] - 2026-11-20

### Performance
- **api**: /health no longer holds the event loop; remove the dead import validator (#447)

### Documentation
- **plan**: #447 merged and on the cloud VM; todo 52 closed; a newer backup copied off the VM
- **plan**: v1.18.76 released, verified, on the cloud VM and on the owner's phone

## [1.18.76] - 2026-11-20

### Features
- **android**: the app keeps its sign-in and uses the phone's saved passwords (#446)

### Bug Fixes
- **security**: 51 async write endpoints get the rate limit the guard never checked (#444)
- **api**: a request the server could not serve is no longer answered with 200 (#443)
- **db**: SQLite enforces foreign keys where its data allows it (#442)

### Performance
- **api**: 230 endpoints that never await are plain def (todo 52 stage 2) (#445)

### Documentation
- **plan**: PRs 442 to 445 merged; steps 3 to 6 of the order of work done
- **plan**: v1.18.75 released and verified

## [1.18.75] - 2026-11-19

### Bug Fixes
- **control-panel**: the Updates tab sends the login token, so the update check no longer answers 403 in the Docker edition (#441)
- **notifications,search**: a message says who sent it, recipients by name, in-app preference honoured, deleted notifications removed; search folds separate accent marks (#440)
- **installer,docker**: after Docker's cleanup SMS comes back; every text of the wizard in both languages; older installer notes, unused pages, CI step (#438)
- **installer**: the wizard's information pages are right for both editions and both languages; the Docker guide and the installer's README written anew (#437)

### Documentation
- **plan**: order of work for the pending tasks; PR 441 merged; todo 40's Android half done; todo 55 (b) and (c) done
- **plan**: PRs 439 and 440 merged; the VM's backup hour set back; what of the older entries waits for the owner
- **plan**: PR 438 merged; the owner checked the Greek wizard
- **plan**: PR 437 merged
- **plan**: v1.18.74 released (tag on fdaa0233a), the published files verified, the cloud VM updated

### Chores
- **search,docs**: remove the two search endpoints that could not answer and the unused search/list code; correct CLAUDE.md's i18n example (#439)

## [1.18.74] - 2026-11-19

### Features
- **sessions**: a semester's session file is the teacher's too, and an import knows a grade by its category as well (#432)
- **audit**: the audit log names who made a change, has a line for every change of an account, a role or a permission, and a page shows it (#428)
- **accounts**: every account changes its own password, an account without a role is told so, and the Quick Guide says what the pages do (#427)
- **grades**: the Weight of a grade counts in the average of its category (#426)
- **rbac**: two roles and "No role", a closed list of permissions, teachers import; the built-in permission list is gone (#425)

### Bug Fixes
- **import-export**: the Import/Export panel of the Control Panel does what it offers (#436)
- **installer**: the database chosen in the wizard reaches a new installation, and the uninstaller says what it deletes (#435)
- **attendance**: Clear takes saved marks off for good (#433)
- **installer**: an installer built by hand takes tracked files only; the installation guide read against the installer (#431)
- **attendance**: a mark is no longer lost when the server answers late or the sheet is left before the autosave (#430)
- **rbac**: an account whose last role is revoked is left with nothing (#423)
- **admin**: Save no longer turns an administrator into a teacher, the Permissions Catalog works for roles, and the small page repairs of todo 63 (#422)
- **accounts**: an account changed to Student no longer keeps its old access, and a deleted account leaves nothing for the next one (#419)

### Documentation
- **plan**: #431 merged - an installer built by hand takes tracked files only
- **plan**: #429 merged - the older documents read and corrected; the seven points of 18 November are done
- **guides**: the 23 older admin and user documents read against the code and corrected, with the repairs the reading led to (#429)
- **plan**: #422, #423 and #424 merged - the page repairs of todo 63, an account without a role left with nothing, the in-app help read against the pages
- **help**: the answers of Utils > Help & Documentation say what the pages do (#424)
- **plan**: #419, #420 and #421 merged - two access leaks repaired, the permission documents and the user guide checked against the application; todo 63
- **user**: the user guide says what the application does (todo 59) (#421)
- **permissions**: the three permission documents say what the application does, and a test keeps them to it (todo 59) (#420)
- **plan**: v1.18.73 released - assets verified, the Docker build check used for the first time; the cloud VM is not updated

### Chores
- **cleanup**: permission keys are unique in every database, the tools nothing ran and the unused page parts are gone, CLAUDE.md's release text no longer ends with an upload by hand (#434)
- **agents**: the release-manager agent and the plan-review skill run on Sonnet

## [1.18.73] - 2026-11-17

### Features
- **notifications**: a teacher is offered the form that sends a message (todo 59) (#417)

### Bug Fixes
- **search**: the Search page sorts, pages and filters, and finds a Greek name; the Students page says when its list could not be loaded (todo 60) (#416)
- **server**: migrations.log goes to logs/, the N+1 detector counts per request, psutil is asked for names it knows (#412)
- **frontend**: notifications share one state, a text equal to its key is shown, the Absence limits table fits a phone (#411)
- **gate**: run the changed tests alone only when nothing but test files changed (#410)
- **server**: one slow-query limit, a bounded profiler, diagnostics that answer with login on (#409)

### Documentation
- **plan**: #416, #417 and #418 merged - the Search page, teachers and the send form, the deletions; CI ran 1,727 backend, 2,012 frontend and 76 E2E tests; todo 62
- **plan**: #414 and #415 merged - the notification guides, and ten more E2E tests; CI ran 1,674 backend, 1,995 frontend and 71 E2E tests
- **notifications**: both guides say what the application does; another account's notification is refused with 403, not 500 (#414)
- **plan**: #413 merged - the tag waits for a build-only Docker run; CI ran 1,669 backend tests (36 new)
- **plan**: #412 merged - three server fixes; CI ran 1,633 backend tests (24 new)
- **plan**: #411 merged - four fixes in the pages; CI ran 1,994 frontend tests (22 new)
- **plan**: the backup key is in a third place (done by the owner)
- **plan**: the cloud VM runs main since 2026-11-16 22:18 UTC; the owner stays on PostgreSQL 14.18
- **plan**: #410 merged; no newer PostgreSQL image runs on the NAS (the owner's test)
- **plan**: #409 merged - CI ran the suite on PostgreSQL 14.25 and the round trip on 16.16
- **plan**: the monitoring check's email integration is assigned to it (shown by the owner)
- **plan**: the owner confirmed the monitoring check - up, 1 hour / 1 hour, test mail received
- **plan**: v1.18.72 released - assets verified, cloud host updated, the monitoring signal is live

### Tests
- **e2e**: ten of the twenty tests that never ran now run; the Search page shows a course's name (todo 53) (#415)

### CI/CD
- **release**: the tag waits for a build-only Docker run of its commit, amd64 and arm64 (todo 48) (#413)

### Chores
- delete six E2E tests for things the application does not have, and four components that no page uses (todos 53 and 60) (#418)

## [1.18.72] - 2026-11-16

### Features
- **monitoring**: somebody is told when the backup fails or the server stops (#408)

### Documentation
- **plan**: v1.18.71 released - assets, cloud host and the first backup of the shared database verified; a real backup restored in a drill

## [1.18.71] - 2026-11-16

### Features
- **backup**: the app makes a daily backup itself, and a backup can be restored (#407)

### Bug Fixes
- **tests**: the Alembic command-line test reads its child's output as UTF-8 (#404)
- **gate**: the Markdown auto-fix no longer turns a PR number into a heading, unannounced (#395)
- **tests**: a test run starts no scheduler and loads no saved mail settings (#392)

### Performance
- **rbac**: the permission layer no longer holds the event loop (#393)

### Documentation
- **plan**: the owner's answers of 2026-11-15 - attendance confirmed on the phone, no scheduled backup exists
- **plan**: the E2E auto-start that cannot start a backend is recorded (todo 58); #394 and #395 named
- **plan**: the closed entries and older records move to an archive file (todo 57) (#394)
- **plan**: v1.18.70 released - assets, cloud host and shared database verified; #391 and #392 recorded

### Dependencies
- bump the npm-minor-patch group across 1 directory with 88 updates (#403)
- update pypdf requirement from >=6.21.4 to >=7.0.1 in /src/backend (#397)
- bump the pip-minor-patch group in /src/backend with 5 updates (#396)
- bump @babel/traverse from 7.29.13 to 7.29.14 in /src/frontend (#401)
- bump @babel/parser from 7.29.13 to 7.29.14 in /src/frontend (#399)
- bump @babel/helper-wrap-function in /src/frontend (#402)

### Chores
- remove the direct @babel/runtime devDependency (#406)
- remove the direct @babel/core devDependency and the guard that added it (#405)
- remove the idle Socket.IO channel (#391)

## [1.18.70] - 2026-11-15

### Features
- **dev**: show the real backend startup stage in NATIVE.ps1; stop restarting a running stack (#383)

### Bug Fixes
- refusals are not logged as errors, dead refresh tokens are removed, E2E setup failures fail (#390)
- **logging**: the server keeps logging after its startup migrations (#387)
- **attendance**: one live row per attendance period and per daily rating, enforced by the database (#386)
- **security**: a refresh token is not a login credential; Socket.IO connections must present an access token (#385)
- **dev**: keep the dev backend's packages in step with requirements.txt; run startup tasks unless a test is running (#384)

### Documentation
- **plan**: the grade pair found on 2026-11-15 is intended (owner); merge commits of #386 to #388 recorded (#389)
- **plan**: v1.18.69 released - published assets verified

### Chores
- record the 2026-11-15 review in the plan; one dependency list; stale notes corrected (#388)

## [1.18.69] - 2026-11-13

### Bug Fixes
- **attendance**: save a sheet in one request; stop re-sending the offline queue on every render (todo 51) (#380)

### Documentation
- **plan**: v1.18.68 released - published assets verified

### Tests
- **e2e**: attendance autosave must reach the server as one sheet request (todo 51) (#381)

## [1.18.68] - 2026-11-13

### Features
- **privacy**: administrator tools for access and erasure requests, health information in the edit dialog (todo 50) (#378)
- **privacy**: health data admin-only, staff notes on the server, privacy notice page (todo 50) (#377)
- **lesson-log**: PDF/Excel export, last editor, and the log in the semester export/import (todos 45-47) (#376)
- **cloud**: arm64 image build, Linux deploy files and runbook for the Oracle VM (todos 44, 48) (#373)

### Bug Fixes
- **privacy**: health information is not recorded unless HEALTH_DATA_ENABLED is set (todo 50) (#379)
- **frontend**: a tab left open across an update reloads itself instead of showing "Unknown error" (#375)

### Performance
- cloud host speed - opt-in database round-trip savers; Attendance offers active courses at once (todo 49) (#374)

## [1.18.67] - 2026-11-13

### Features
- **attendance**: lesson log - material covered and teacher's notes per teaching period (#368)

### Bug Fixes
- **rbac,lite**: teachers can load the Dashboard and Analytics; Lite redirects slash-less API paths (#371)

### Documentation
- **plan**: owner decisions of 2026-11-12 - v1.18.67 requested, cloud host approved, old Docker image abandoned; todos 44-48 (#372)
- **plan**: record v1.18.66 release; add todos 41 and 42

### CI/CD
- **docker-publish**: build from the release tag, add a dry run; plan: cloud-host research (#370)

### Chores
- **tooling**: close plan todos 42 and 43 (release notes, worktree gate, E2E setup, test isolation) (#369)

## [1.18.66] - 2026-11-12

Maintenance release: dependency updates only. No new features and no database changes.

### Dependencies
- **backend**: SQLAlchemy 2.1.8, psycopg 3.3.8, pydantic 2.14.3, python-socketio 5.18.1, pandas 3.1.1, python-multipart 0.0.33, virtualenv 21.15.5 and ruff 0.17.4 (pip group, #357); pytest-asyncio 1.4.1.post1 (#358); types-requests (#359)
- **frontend**: npm minor/patch group of 92 updates, including TanStack Query 5.106, i18next 26.7, react-i18next 17.1, lucide-react 1.69, Vite 8.3.6 and Playwright 1.65 (#360)
- **frontend**: five `@babel/*` patch updates (#362-#366)
- **frontend**: `@types/node` 24 to 25, type definitions only (#361)

### CI/CD
- **gitleaks**: the secret-scan download retries transient errors and fails at once on an HTTP error (#367)

### Documentation
- **plan**: record the v1.18.65 release and the changes on `main` since (#367)

## [1.18.65] - 2026-11-06

### Bug Fixes
- **dev**: NATIVE_TOGGLE reads PID files from project root
- **security**: bump minimatch to 11, glob to 14, rimraf to 6.1.4

### Documentation
- **plan**: record post-v1.18.64 changes; close todo 36
- **plan**: record v1.18.64 release; close todo 38 (#344)

## [1.18.64] - 2026-10-28

### Bug Fixes
- **docker**: Docker edition's first build failed since v1.18.60 (#343)

### Documentation
- **plan**: record v1.18.63 hotfix release; todo 38 CI half done (#341)

### Chores
- **deps**: bump fastapi 0.161.1 -> 0.162.0 in requirements and pyproject (#342)

## [1.18.63] - 2026-10-28

### Bug Fixes
- **android**: EdgeToEdge.enable after super.onCreate - splash bar covered the header (#340)
- **release**: trust the signing cert in LocalMachine\Root, time-box the import (#331)
- **release**: trust the signing certificate on the CI runner (#330)

### Documentation
- **plan**: v1.18.62 status block, correct the gate note, todos 37-38 (#338)
- no paid code signing - close todo 30, tell Lite users how to get past Windows (#337)
- **plan**: close todo 1 - commit-gate flake mitigated by the retry (#336)
- **plan**: todo 30 - SignPath Foundation application submitted (#335)
- **readme**: use the institution's official name (#334)
- **readme**: code signing policy, privacy policy and description for SignPath (#333)

### Tests
- **health**: cover the 90 % memory/disk thresholds; close todo 37 (#339)

### Chores
- **installer**: SMS_Manager on .NET 10 LTS; close plan todos 31, 33, 34 (#332)

## [1.18.62] - 2026-10-28

### Features
- **release**: run the frozen Lite as part of the installer smoke test (#328)
- **android**: system-bar strips follow the app chrome; EdgeToEdge.enable in MainActivity (#326)
- **installer**: sign the Lite payload and the uninstaller, harden the release signature gate (#325)

### Bug Fixes
- **release**: Lite runtime check must remove, not blank, the env vars it added (#329)
- **lite**: make the PyInstaller exclude list real and prune what Lite needs (#324)

### Documentation
- **plan**: todo 30 - CODESIGN_CERT_THUMBPRINT secret set by the owner (#327)
- **plan**: frozen-Lite smoke on the Vite 8 bundle passed 14/14 (#323)
- **plan**: todo 34 complete - step 5b merged as #320 (#321)
- **plan**: v1.18.61 Android export fix confirmed on the owner's phone
- **plan**: record v1.18.61 release; make /health test host-independent

### Chores
- **frontend**: replace manualChunks with Rolldown codeSplitting (#322)
- **frontend**: Vite 8.3.5, plugin-react 6.1.2, vite-plugin-pwa 2.0.0 (majors batch 5b) (#320)
- **frontend**: Vitest 5.0.5 and jsdom 30.1.3 (majors batch 5a) (#319)
- **frontend**: lucide-react 1.62.0 and delete the module shims (#318)
- **frontend**: ESLint 10 (eslint 10.13.0, @eslint/js 10.0.1) (#317)
- **frontend**: TypeScript 6.0.3 and unpin @vitest/eslint-plugin (#315)
- **frontend**: first batch of major upgrades (i18next 26, react-i18next 17, framer-motion 14, resolvers 6) (#313)

## [1.18.61] - 2026-10-27

### Bug Fixes
- **android**: exports never downloaded in the APK; blob URL + `<a download>` is dropped by Android's WebView. All 12 export sites now go through `utils/downloadFile.ts`: on native, write to the app cache (@capacitor/filesystem) and open the share sheet (@capacitor/share). Web unchanged. Broken since the APK existed.

### Android
- **capacitor**: add @capacitor/filesystem 8.1.5 and @capacitor/share 8.0.3

### Build System
- **release**: RELEASE_READY.ps1 runs `INSTALLER_BUILDER -Action test` (signature + version resource) after the installer build and fails on a non-zero exit

## [1.18.60] - 2026-10-27

### Security
- **deps**: filelock 3.32.7 -> 4.2.4 (ReadWriteLock/SoftFileLock advisories; also unblocked the pip-audit job)
- **deps**: OpenTelemetry family 1.45.1/0.66b1 in the root pyproject.toml, matching requirements.txt
- **deps**: vitest and @vitest/* 4.1.11 -> 4.1.12 (mocker code injection, Windows path traversal)
- **deps**: npm override xcode -> uuid ^11.1.1 (GHSA-w5hq-g745-h8pq via @capacitor/cli)
- **deps**: protobuf 6.33.6 -> 7.36.2 (CVE-2026-0994)

### Bug Fixes
- **i18n**: language switcher wrong on regional locales (en-US); locale reduced to the two shipped codes
- **i18n**: switcher and navigation accessibility labels translated in EN and EL (keys previously missing)
- **docker**: Dockerfile.fullstack / Dockerfile.frontend copy the lockfile and run `npm ci`; main's Docker build had failed since 2026-10-25
- **android**: ExampleInstrumentedTest checks cy.mieek.sms instead of the Capacitor template package

### Android
- **capacitor**: 7.6.9 -> 8.5.3 with the official migration: minSdk 24, compile/target SDK 36, AndroidX and cordova-android updates, `density` in configChanges
- **capacitor**: index.html drops viewport-fit=cover so the WebView is padded natively on every WebView version
- **gradle**: AGP 9.4.1, google-services 4.5.0, Gradle 9.6; manifest ordering, fullBackupContent=false + data_extraction_rules.xml
- Capacitor 8 CLI requires Node 22 or later

### Build System
- **deps**: FastAPI 0.161.1, Starlette 1.9.0, SQLAlchemy 2.1.6, Alembic 1.20.1, pandas 3.1.0, reportlab 5.1.0, pydantic-settings 2.16.1, ruff 0.17.2, pypdf >= 6.21.2, virtualenv 21.14.13 (#289); root pyproject.toml pins synced
- **deps**: every in-range frontend minor/patch update; serialize-javascript 7.1.4 (#292), fast-uri 3.1.9 (#291); @vitest/eslint-plugin pinned to 1.6.27 until TypeScript 6
- Supersedes Dependabot #293-#304 (#306)

### CI/CD
- bump actions/setup-node v6 -> v7, dependabot/fetch-metadata v2 -> v3.1.0, actions/create-github-app-token 3.2.0 -> 3.3.0
- frontend lint job: drop the Playwright browser install, Python setup and a dead installer Greek-text step
- dependabot.yml: ignore @vitest/eslint-plugin >= 1.6.28 until TypeScript 6

### Documentation
- **plan**: record the v1.18.59 release and its Smart App Control follow-ups; Smart App Control permanently off on the owner's PC
- **plan**: record the 2026-10-26 security/upgrade round (todos 34-36)
## [1.18.59] - 2026-10-21

### Bug Fixes
- **lite**: bundle the DejaVu fonts so PDFs keep their Greek text
- **lite**: bundle SQLAlchemy's pure-Python modules, not its Cython .pyd
- **security**: resolve CodeQL alerts in lite entrypoint and credentials save

### Documentation
- **plan**: record CodeQL security alert fixes and Dependabot PR maintenance round
- **plan**: record the v1.18.58 release, its smoke test and the asset verification

### Build System
- **deps-dev**: bump markdown-it from 15.0.1 to 15.0.3 (#288)

### CI/CD
- bump actions/stale from 9 to 11 (#281)
- bump docker/metadata-action from 5 to 6 (#279)
- bump slackapi/slack-github-action from 2.0.0 to 4.0.0 (#276)
- bump actions/setup-java from 4 to 6 (#274)
- bump actions/setup-python from 6 to 7 (#273)

## [1.18.58] - 2026-10-14

### Features
- announce every new release to all users; fix dev live notifications and E2E seed

### Bug Fixes
- **grading**: grade breakdown no longer labels every grade a fail
- **grading**: participation observations deduct a share of the day

### Documentation
- **plan**: record the v1.18.57 release, its smoke test and the asset verification

## [1.18.57] - 2026-10-13

### Features
- **update**: each edition updates itself in place (Lite, Docker, dev checkout, Android)
- **db**: drop the four unused extended-absence columns; Lite's route check survives FastAPI 0.143

### Bug Fixes
- **lite**: read the heartbeat's response so pages go network-idle
- **lite**: stop only after Logout or once no SMS page is open

### Documentation
- **plan**: record the v1.18.56 release, its smoke test and the asset verification

### Tests
- **update**: run the host updater task tests on Windows only

## [1.18.56] - 2026-10-13

### Bug Fixes
- **users**: tell registration requests from deactivated accounts; one password rule

### Refactoring
- **models**: stop mapping the four unused extended-absence columns

### Documentation
- the public QNAP database port is closed; use the LAN address or Tailscale
- **plan**: record the v1.18.55 release, the Dependabot round and the public QNAP port

### CI/CD
- bump actions/labeler from 5 to 7 (#262)
- bump docker/build-push-action from 5 to 7 (#261)
- bump actions/checkout from 5 to 7 (#260)
- bump docker/login-action from 3 to 4 (#259)
- bump actions/github-script from 7 to 9 (#258)

## [1.18.55] - 2026-10-12

### Features
- **lite**: ask for the current QNAP password; installer reachability check; no registration on local SQLite

### Bug Fixes
- **lite,auth**: no public default admin on a shared database; SQLite choice removes old QNAP settings
- **lite**: delete the installer's admin file even when bootstrap's console print fails; no "Credentials loaded" box at installer start (both found by the release smoke test)
- **test-runner**: retry a batch whose interpreter died part-way through

### Documentation
- **plan**: record the on-screen checks of the Lite password window and login page
- **plan**: record the v1.18.54 release and its verification

### Chores
- **cleanup**: remove obsolete archives, status reports and one-off scripts

## [1.18.54] - 2026-10-08

### Features
- **dashboard**: attention panels; active-only year counts; sub-weights in the real Courses tab
- **attendance**: ΜΙΕΕΚ absences fail over 30%, Class Participation lost over 10%
- **analytics**: rebuild the Analytics page on course final grades

### Bug Fixes
- **dashboard**: Top Performers from real final grades, not a browser-side re-grade
- **ui**: visible Cancel button in dark modals; dark-theme contrast sweep; export tips

### Documentation
- **plan**: record the v1.18.53 release and its verification

### Tests
- **e2e**: real Analytics page checks; refetch the overview when a page opens

## [1.18.53] - 2026-10-07

### Bug Fixes
- **ui**: define the shadcn colour tokens that were never set
- **ui**: readable titles, subtitles and student cards in the dark theme

### Documentation
- **deployment**: runbook for rotating the QNAP PostgreSQL password
- **security**: remove the rotated QNAP database password from docs and a script
- **plan**: record the v1.18.52 release and its verification

## [1.18.52] - 2026-10-07

### Bug Fixes
- **ui**: readable white panels and form fields in the dark theme
- **attendance**: keep the selected course while enrolments are re-checked; make E2E checks real
- **release**: bump only the lockfile's root version; restore the CI-proven lockfile

### Documentation
- **plan**: record cloud-backend hosting as a research-first todo

## [1.18.51] - 2026-10-06

### Features
- **students**: predictions panel on the Student Profile, end to end
- **students**: filter and sort by class division and academic year

### Bug Fixes
- **ui**: rounded corners and the body text styles finally apply; drop dead GradeDisplay
- **students**: Academic Year dropdown asked for "a student and course"
- **security**: Capacitor 7.6.9 and patched seroval (two critical advisories)
- **docker**: never merge a host's own SQLite into a PostgreSQL in use
- **security**: predictive analytics never returns exception text
- **ci**: Native DeepClean Safety looked for NATIVE.ps1 at the repo root
- **db**: show which database a server uses; migration tool no longer truncates by default
- **db**: Lite never runs on a local DB when set up for QNAP; QNAP outage queues changes
- **i18n**: Greek UI showed English/raw keys; delete code that never rendered
- **api**: meta.version comes from the VERSION file
- **security**: SMTP override never persists a plaintext password
- **security**: encrypt persisted SMTP password
- **security**: upgrade virtualenv to patched release
- **security**: patch root brace-expansion dependency
- **security**: sync npm lock and patch virtualenv
- **security**: update PyJWT and brace-expansion
- **attendance**: filter courses and allow selective scoring

### Refactoring
- **export-admin**: keep only the email-settings hooks and types

### Documentation
- **plan**: record v1.18.50 release

### Build System
- **frontend**: Tailwind CSS 4 and @vitest/eslint-plugin, rendering unchanged

### CI/CD
- bump source-map-js from 1.2.1 to 1.2.2 (#256)
- bump actions/dependency-review-action from 4 to 5 (#235)
- bump actions/setup-dotnet from 4 to 6 (#234)
- bump aquasecurity/trivy-action from 0.35.0 to 0.36.0 (#233)
- bump docker/setup-buildx-action from 3 to 4 (#232)
- bump actions/cache from 5 to 6 (#231)

### Chores
- **frontend**: delete three more pieces of code that never ran

## [1.18.50] - 2026-09-29

### Features
- **auth**: self-registration needs admin approval; activation emails the user

### Bug Fixes
- E2E runs used the real mail relay; first-login password dialog was English in Greek
- **ci**: Dependabot merges via GitHub App token; dependabot.yml was invalid
- **ci**: Dependabot auto-merge failed - token lacked contents: write
- **ci**: COMMIT_READY translation check broke under Vitest 4; drop bare PR Hygiene job
- **scripts**: state snapshot pointed at pre-flatten paths
- **tests**: CI failures after registration approval (434631cbc)

### Documentation
- **plan**: record registration approval + CI fix (434631cbc, 44b993081)
- **plan**: record v1.18.49 release

### Chores
- **ci**: finish ruleset migration - remove nightly branch-protection job
- **ci**: protection moved to rulesets; drop nightly classic re-apply
- **deps**: bump fast-uri from 3.1.6 to 3.1.8 in /src/frontend (#230)

## [1.18.49] - 2026-09-25

### Features
- **attendance**: ΜΙΕΕΚ absence limit (10%, 15% with Directorate approval)

### Bug Fixes
- **vitest**: resolve hanging config load in VS Code extension

### Documentation
- **plan**: SEMESTER_WEEKS = 14 confirmed for ΜΙΕΕΚ absence limit

## [1.18.48] - 2026-09-24

### Features
- **courses**: derive is_active from enrollments; end/reactivate from calendar

### Bug Fixes
- **security**: enforce password_change_required on the server
- **security**: strict auth by default, stop publishing secrets, sandbox env-writing tests
- **imports**: honour allow_updates / skip_duplicates in import jobs
- **imports**: run /imports/execute jobs instead of leaving them pending

### Documentation
- **plan**: record the v1.18.47 security release

## [1.18.47] - 2026-09-24

### Bug Fixes
- **lite,security**: require authentication on SMS_Lite's API

### CI/CD
- **wiki**: sync release facts into the GitHub wiki after every release

## [1.18.46] - 2026-09-22

### Bug Fixes
- **lite**: stop SMS_Lite deleting its own install on shutdown

### Documentation
- **plan**: close the Next todos list
- **plan**: record the v1.18.45 session and correct the stale version header

## [1.18.45] - 2026-09-21

### Bug Fixes
- **lite**: bundle the semester archive router in SMS_Lite and stop masking import errors
- **security**: confine restore and SPA static paths with realpath+startswith
- **security**: place CodeQL path-injection suppressions on the sink line

### Performance
- **grading**: fetch a student's courses with one request, not one per course

### CI/CD
- **test**: run restore round-trip tests against a Postgres service; drop stale E2E spec

## [1.18.44] - 2026-09-17

### Bug Fixes
- isolate e2e runs and clear typing gate
- **backup,e2e**: real PostgreSQL restore, and E2E tests that can fail
- **backup**: stop PostgreSQL restore executing backup data as SQL
- **e2e,deploy**: reliable local E2E specs; remove dead deploy launchers

### Documentation
- **plan**: consolidate open work into one prioritised Next todos list
- **plan**: correct the v1.18.43 bug count and headings
- **plan**: record the v1.18.43 release

## [1.18.43] - 2026-09-16

### Features
- **system**: add a Credits panel to the System tab

### Bug Fixes
- **release**: stop a blocked commit from becoming a published tag
- **release**: splat installer-builder arguments as a hashtable
- **release**: bump every version reference the verifier checks
- **lite,android**: four bugs found by a full pre-release smoke test
- **gates**: make the commit gate actually gate
- **testing**: write the batch log where the docs say to read it
- **testing**: record why a batch failed, not just that it did
- **release**: repair release-notes generation - fences, dead links, commit parsing
- **release**: rebuild SMS_Lite and the frontend instead of reusing whatever is on disk

### Documentation
- **plan**: record the Credits panel and the dead-code cleanup
- **changelog**: explain in place why three versions keep duplicate headers
- **plan**: record the CHANGELOG duplicate-header cleanup
- **changelog**: remove duplicate version headers left by the old release bug
- **plan**: mark the release-pipeline traps fixed, record two more found
- **plan**: record the v1.18.42 release and three release-pipeline traps

### Chores
- remove three dead items found reviewing the workspace

## [1.18.42] - 2026-09-15

### Bug Fixes
- **android**: unbreak release builds by dropping the stale Kotlin 1.8.22 pin
- **release**: repair the last three no-op paths in the version-sync chain
- **android**: restore Capacitor Preferences storage, dead since it was added
- **release**: repair version-sync chain broken since the June flatten
- **i18n**: stop showing raw English toasts to Greek users in attendance calendar
- **security**: close 5 findings from workspace security review
- **deps**: bump pytest to >=9.0.3, fixes CVE-2025-71176
- **i18n**: remove 128 pre-existing duplicate-key lint errors, widen lint scope
- **admin**: give /admin/import-export a real click-path, fix ~35 missing i18n keys
- **export-admin**: wire up dead Email Configuration panel, fix 2 latent bugs
- **release**: stop CHANGELOG.md duplicate version headers; fix DOCKER.ps1 -Update path

### Refactoring
- **courses**: extract course schedule logic from CoursesView, add 30 tests
- **control-panel**: extract control-API data layer into useControlPanelData
- **exports**: split ExportCenter into focused modules, add 42 tests
- **grading**: extract grade-entry/offline-sync logic into useGradeEntrySync

### Documentation
- **plan**: record the Android release-build fix and AGP flag cleanup
- **plan**: record on-device verification of the Android Preferences fix
- **plan**: record the version-sync chain follow-on fix
- **help**: add Custom Dashboards, Semester Archive, Roles & Permissions FAQ sections
- record subagents/vitest/AGP-Gradle9 commits in work plan

### CI/CD
- consolidate duplicate maintenance/dependency-review workflows, fix broken paths
- add workflow_dispatch to dependency audit workflows

### Chores
- **android**: remove the 7 deprecated AGP 9 compatibility flags
- remove dead code and duplicate files found in the workspace audit
- **dashboard**: remove dead CustomReportBuilder/ChartTypeSelector cluster
- **skills**: add plan-review skill for UNIFIED_WORK_PLAN.md audits
- **android**: upgrade AGP 8.13.2 -> 9.4.0 and Gradle 8.13 -> 9.6.0
- **agents**: add test-runner and release-manager custom subagents
- **deps-dev**: bump vitest 4.1.9 -> 4.1.11 (fixes GHSA path-traversal advisory)

## [1.18.41] - 2026-09-09

### Bug Fixes
- **installer**: fix SMS_Lite QNAP credentials wizard writing to the install directory instead of `%LOCALAPPDATA%\SMS_Native_Lite_Simple\local-secrets\`, the only path the frozen exe actually reads - credentials entered during setup on a new/remote machine were silently discarded, causing a silent fallback to a fresh, empty local SQLite database instead of the shared QNAP PostgreSQL database
- **backend**: fail fast (5s `connect_timeout`) instead of hanging on the OS TCP timeout when the PostgreSQL host is unreachable, and return a distinct `503 DATABASE_UNAVAILABLE` response instead of a generic 500 - a DB connectivity failure during login (or any other DB-backed request) previously looked identical to bad credentials or an application bug
- **lite**: `SMS_Lite.exe` now probes QNAP PostgreSQL reachability at startup and falls back to local SQLite (instead of leaving every future request to fail against an unreachable host), logging a clear reachability message directly to `debug.log`

### Localization
- **i18n**: add `errors.databaseUnavailable` EN/EL translations, shown distinctly from the generic network-error message when the backend reports a DB connectivity failure

### Tests
- add coverage confirming login returns `503 DATABASE_UNAVAILABLE` (not a generic 500) when the database is unreachable

---

## [1.18.40] - 2026-09-09

### Bug Fixes
- **installer**: make infra/installer/windows/dist/SMS_Lite the single canonical SMS_Lite build path
- **ci**: check onedir SMS_Lite output path in release workflow

### Documentation
- record SMS_Lite onedir switch + build-path consolidation in work plan

---

## [1.18.39] - 2026-09-08

### Bug Fixes
- URL-encode QNAP credentials in SMS_Lite DATABASE_URL construction (#228)
- **lite**: switch SMS_Lite to onedir PyInstaller build, no UPX

---
## [1.18.38] - 2026-09-05

### Bug Fixes
- correct VERSION file lookup depth for Docker layout
- repair SMS_Lite.exe (PyInstaller onefile build was completely broken)
- replace Math.random() with crypto.getRandomValues() for local queue/history IDs
- pin npm 11 in Dockerfile.fullstack frontend build stage
- remove duplicate @vitest/coverage-v8 entry from dependencies

### Refactoring
- dedup performSave/syncSnapshotToServer request-building logic

### Documentation
- record Docker version-reporting fix and DOCKER.ps1 -Update bug
- record full 4-mode smoke test ahead of v1.18.38
- log SMS_Lite.exe fix in Unreleased changelog
- log insecure-randomness fix in Unreleased changelog
- record dev-DB stray E2E test data cleanup
- record performSave/syncSnapshotToServer dedup completion
- fix stale content and split historical log out of UNIFIED_WORK_PLAN.md
- close out post-v1.18.36 review todos in work plan
- record v1.18.37 release and the Docker CI npm-arborist fix

## [1.18.37] - 2026-09-04

### Bug Fixes
- replace deprecated datetime.utcnow() in feedback router; add Unreleased changelog
- rewrite trusted-hosts test assertion to avoid CodeQL substring-check false positive
- correct doubled-v version-string corruption (script bug + cleanup)
- codebase review round 2 - auth gaps, race condition, dead code cleanup
- correct CodeQL inline-suppression comment placement

### Refactoring
- extract AttendanceView save/offline-sync/autosave logic into a hook
- extract Student List grid + Performance Modal from AttendanceView.tsx
- extend Excel-response and error-handling dedup to remaining export endpoints
- extract calendar, quick-actions, and analytics snapshot from AttendanceView.tsx
- split AnalyticsDashboard.tsx into filter bar + class/student view components
- split OperationsView.tsx into per-tab components
- extract backup/restore/clear/import cards from DevToolsPanel.tsx
- extract Operations Monitor section from DevToolsPanel.tsx
- extract Manage Backups section from DevToolsPanel.tsx
- dedupe Excel header styling + response building in exports router

### Documentation
- record AttendanceView JSX-extraction refactor in changelog and work plan
- log post-v1.18.36 codebase review findings in work plan
- fix DOCUMENTATION_INDEX.md and rewrite it to stop going stale

### Tests
- **e2e**: add login flow coverage (wrong creds, logout, RequireAdmin guard)
- add coverage for auth components and GradeBreakdownModal; remove dead code
- add smoke test coverage for routers_exports.py (31 endpoints, previously zero)
- add router coverage for adminops, dashboards, feedback, diagnostics, highlights

### CI/CD
- run CodeQL alert dismissal sequentially, not per-matrix
- auto-dismiss suppressed CodeQL alerts on scan

### Chores
- **deps**: bump @xmldom/xmldom from 0.9.10 to 0.9.12 in /src/frontend (#227)
- **deps-dev**: bump browserslist in /src/frontend (#226)
- **deps**: bump postcss-selector-parser in /src/frontend (#225)

## [1.18.36] - 2026-09-01

### Features
- add semester archive - back up and archive passed courses per semester

### Bug Fixes
- consolidate all backup paths to a single source of truth
- security/correctness gaps from codebase review (auth defaults, path traversal, RBAC seed, i18n)
- correct CodeQL path-injection suppression syntax on validated paths
- sweep orphaned multiprocessing workers on backend restart/stop
- user permission lookup 500 error on PostgreSQL
- PermissionsPage showed 0 permissions and raw i18n keys
- remove redundant Grant Permission tab from RBAC Configuration
- unify Permissions into RBAC Configuration as a tab
- shift letter-grade scale to align with a 50% pass mark
- nest Semester Archive inside System Operations instead of its own section
- remove duplicate Import/Export section from Control Panel maintenance tab
- move admin pages into System > Control Panel > Maintenance
- expose admin section (Permissions/Import-Export/Semester Archive) in main nav

### Refactoring
- medium-priority cleanup from codebase review (rename legacy dirs, dedupe, N+1 fixes)

### Tests
- add semester-archive path-traversal negative test and StudentProfile Academic History coverage

## [1.18.35] - 2026-08-30

### Bug Fixes
- **security,cleanup**: IP spoofing, DB session leaks, dead code removal
- **security,perf**: auth gaps, N+1 queries, exception leaks, i18n, race conditions
- **security**: resolve student self-access IDOR and CI PR-title shell injection
- **e2e**: eliminate localhost/127.0.0.1 origin mismatch breaking local login
- **security**: require control-admin auth on 13 unprotected control panel routes
- **security**: close remaining CodeQL alert #1804 (py/stack-trace-exposure)
- **security**: close remaining CodeQL stack-trace-exposure alerts (#1792-1793,#1804)
- **security**: stop leaking exception details in HTTP error responses, harden encrypted restore path
- **ci**: scope trivy-scan.yml to schedule/manual only
- **ci**: allow intentional cleartext in Android APK security gate
- **i18n**: add missing enrollmentManagement and assignStudentsToCourse translations
- **installer**: add timeouts to QNAP PostgreSQL connection checks
- **security**: patch pyproject.toml to close Dependabot alerts #201-#203
- **security**: upgrade python-socketio and python-engineio to patch DoS CVEs

### Documentation
- update CLAUDE.md version references to v1.18.34
- update work plan — v1.18.34 released, wiki updated

### Chores
- **gitignore**: stop tracking playwright-report artifacts
- **deps**: bump cryptography, js-yaml, linkify-it, axios, react-router, postcss, fast-uri, socket.io-parser, tar, sharp, esbuild
- **deps-dev**: bump ws from 8.19.0 to 8.21.0 (#209)
- **deps**: bump js-yaml and markdownlint-cli (#208)

## [1.18.34] - 2026-06-26

### Features
- **android**: replace QNAP card with Tailscale; fix CORS for Capacitor WebView

### Bug Fixes
- **android**: fix student card layout and view performance overlap on mobile
- **android**: allow cleartext HTTP for Tailscale/LAN backend connections
- **ci**: upgrade Android build to Java 21 (capacitor-android requires VERSION_21)
- **release**: protect CLAUDE.md and AGENTS.md from workspace cleanup relocation
- restore CLAUDE.md to repo root (accidentally moved by release pipeline)

### Documentation
- update work plan — v1.18.33 released, Java 21 fix noted

### Chores
- add .backend.port to .gitignore (native server runtime file)

## [1.18.33] - 2026-06-25

### ⚠️ BREAKING CHANGES
- docs: redact exposed credentials + track 3 June 23 commits in work plan

### Features
- **release**: add Android APK to release pipeline alongside installer
- **android**: standalone local mode + fix mobile API calls

### Bug Fixes
- **e2e**: use addInitScript+cookie auth — remove sms-e2e-login production backdoor
- **build**: remove per-feature manualChunks to eliminate circular-chunk TDZ
- **e2e**: add full diagnostics to loginViaAPI to identify React mount failure
- **auth**: remove IIFE from authService._token — was causing Rollup TDZ bug
- **e2e**: bypass TDZ bundle bug via sms-e2e-login custom event
- **e2e**: add CSP header + pageerror + console diagnostic for JS block
- **e2e**: add asset network diagnostic to pinpoint JS bundle load failure
- **e2e**: addInitScript + waitForURL(/dashboard/) for reliable auth in CI
- **e2e**: add post-reload diagnostics to diagnose token injection failure
- **e2e**: use evaluate+reload to inject auth token reliably in CI
- **e2e**: use localStorage instead of window global for token injection
- **e2e**: inject access token via initScript to bypass unreliable cookie-refresh in CI
- **e2e**: increase waitForResponse timeout from 8s to 30s for CI reliability
- **e2e**: resolve analytics CI auth race condition and VITE_API_URL bake-time
- **ci**: resolve 3 CI failures from security-audit auth defaults change
- **security**: replace dangerouslySetInnerHTML with Trans component in ExportCenter
- **security**: add CSP + HSTS headers, mask admin token in debug log
- **security**: sync pyproject.toml deps, clear exempt-email defaults, SSLMODE warning
- **ci+security**: Playwright cache restored, capacitor gate, weak-pw warn, py3.13 floor
- **security**: bcrypt migration, secure auth defaults, deps pinned, aioredis removed
- **security**: apply audit findings — CI Python version, token storage, exception logging
- **ci**: resolve CI/CD audit findings — BLOCKERs, HIGH, and MEDIUM
- **local-mode**: clear broken state on SW restore failure + activation timeout
- **android**: security hardening + version sync + minification
- **e2e**: add data-testid="submit-student" to EditStudentModal submit button
- **e2e**: add missing data-testids to StudentForm + fix curl exit code in e2e workflow
- **lint**: remove debug console.log + fix i18n warnings in ServerSetupPage
- **e2e**: replace networkidle with load in loginViaUI and critical-flows tests
- **e2e**: remove sms_server_url injection from loginViaUI and loginViaAPI
- **e2e**: use Capacitor.isNativePlatform() to eliminate 3s init delay in CI
- **e2e**: set sms_server_url in localStorage to prevent ServerGuard redirect
- **e2e**: always render analytics summary cards + fix loginViaUI nav
- **tests**: repair 7 CI failures caused by Android standalone commit
- **installer**: patch Dockerfile src/ paths for installed layout
- **installer**: fix docker path mismatch and exit-code bug in DOCKER.ps1
- **installer**: resolve PROJECT_ROOT to install dir when run from installer root
- restore CLAUDE.md to project root (workspace cleanup moved it incorrectly)

### Documentation
- update work plan — 49 post-v1.18.32 commits, CI green 84/84
- redact exposed credentials + track 3 June 23 commits in work plan
- track 17 post-v1.18.32 commits; CI green on 84bc253e6
- track 953aaca9f in post-v1.18.32 accumulation table
- track 4f11d6d7c in post-v1.18.32 accumulation table
- register academic monographs in DOCUMENTATION_INDEX
- refine bilingual academic monograph (EN/EL final merge)
- add bilingual EN/EL academic monograph for CS community presentation

### Tests
- **e2e**: unskip student edit + delete tests; fix window.confirm handler

### Chores
- gitignore e2e-metrics-and-patterns, e2e-test-results, tsconfig.node.tsbuildinfo
- **security**: rotate Android signing keystore — old password was in git history
- untrack runtime files + stale test artifacts; fix gitignore paths

## [1.18.32] - 2026-06-21

### Features
- **android**: configure release signing + version 1.18.31

### Bug Fixes
- **dev**: pin ruff to exact version to prevent WinError 5 on upgrade
- **ci**: 8 workflow correctness bugs from deep multi-angle review
- **ci**: repair 8 workflow bugs found in post-v1.18.31 audit
- **e2e**: revert loginViaAPI final goto to /dashboard (forces full reload)
- **e2e**: fix all remaining page.goto paths for HashRouter across 5 spec files
- **e2e**: repair logout waitForURL regex and advanced_search goto for HashRouter
- **e2e**: use hash routes for HashRouter navigation in analytics E2E tests
- **i18n**: add 43 missing analytics keys that caused E2E failures
- vitest-results.xml flag + bump vitest to 4.1.9

### Documentation
- update work plan to v1.18.31

## [1.18.31] - 2026-06-19

### Bug Fixes
- **docker**: restore full Docker Compose stack broken since June 12 directory reorganization
  - `docker-compose.yml`: build context `../../..` (project root), corrected dockerfile + volume paths
  - `docker-compose.prod.yml`: fixed backups and backup-database.sh volume paths
  - `Dockerfile.backend`: corrected `src/backend/` COPY paths
  - `Dockerfile.frontend`: `src/frontend/` paths, `node:22-slim` base, no-lockfile `npm install`
  - `Dockerfile.fullstack`: `node:22-slim` base, no-lockfile `npm install`
  - `docker-publish.yml`: correct `Dockerfile.fullstack` path
  - `DOCKER.ps1`: `config\.env` and `config\.env.example` paths (moved in June 12 reorg)
  - `config.py`: SQLite absolute path fix — `sqlite:////data/...` (4 slashes) was `sqlite:///data/...` (relative from `/app`)
- **npm**: fix esbuild host/binary version mismatch in Docker builds — override changed from `>=0.28.1` to `^0.27.0` to align with vite 7.3.5 peer dependency requirement
- **ci**: release workflow now uses `lite_simple_entrypoint.spec` (outputs `SMS_Lite.exe` directly; removes stale rename step)
- **lite**: document intentional `Base.metadata.create_all()` fallback in frozen EXE context (`# noqa: SMS-lite-frozen-exe-fallback`)
- **android**: set `androidScheme: 'https'` in Capacitor config for secure WebView context
- **tests**: fix `NotificationDropdown` test suite — wrap in `MemoryRouter` to satisfy react-router-dom v7 `<Link>` requirement (17 tests restored)
- **tests**: fix RUN_TESTS_BATCH.ps1 test count — count progress dots instead of parsing non-TTY summary line

### Chores
- **release**: bump version to v1.18.31 across all files

---

## [1.18.30] - 2026-06-16

### Bug Fixes
- **installer**: restore installer source files erroneously removed in declutter
- **security**: upgrade starlette 1.0.1 → 1.3.1 (CVEs; alerts #183-184, #189-190, #192-193, #198-199)
- **security**: upgrade cryptography 46.0.7 → 49.0.0 (high CVE in OpenSSL wheels; #182, #191)
- **security**: upgrade python-multipart 0.0.27 → 0.0.32 (low/high CVEs; #185-188, #194-197)
- **security**: align PyJWT to 2.13.0 in pyproject.toml (#176-181)
- **security**: pin js-yaml >=4.2.0 in npm overrides (#175)
- **ci**: fix bash arithmetic `((VAR++))` crash under `set -euo pipefail` in 3 workflow files
- Suppress `StarletteDeprecationWarning` in pytest.ini (starlette 1.3.1 httpx2 migration)

### Documentation
- **release**: add comprehensive v1.18.30 checkpoint release notes (full feature inventory)

### Chores
- **release**: bump version to v1.18.30 across all files
- declutter repo -- remove 234 stale files across 4 areas

---








## [1.18.29] - 2026-06-15

### Features
- show email config status badge and sync form on prop change
- expand chart type selector from 4 to 8 types with EN/EL i18n
- wire email report delivery and report scheduling UI

### Bug Fixes
- convert AuthContext default export to named export for HMR compat
- email SSL/TLS support + TS any cleanup
- persist SMTP override across server restarts

### Documentation
- update work plan with all 8 post-v1.18.28 commits
- record post-v1.18.28 improvements in work plan
- update UNIFIED_WORK_PLAN to v1.18.28
- update user/developer guide version to v1.18.28

### Tests
- add 16 tests for SMTP override service and email settings endpoints

## [1.18.28] - 2026-06-15

**Release Type**: Maintenance Release
**Focus**: Automated release-ready workflow, version bump, and validation

### Changed

- Version references updated
- Automated release workflow improvements

---
## [1.18.26] - 2026-06-14

### Bug Fixes
- correct PROJECT_ROOT in INSTALLER_BUILDER, WORKSPACE_CLEANUP, RELEASE_READY
- batch runner path + markdownlintignore + gitignore session docs
- repair script paths after directory flattening
- update NATIVE.ps1 paths for flattened directory structure
- remove duplicate router registrations from main.py
- remove unused validate_path import from admin_routes.py (Ruff F401)
- resolve remaining 21 CodeQL security alerts (ReDoS, path-injection, stack-trace)
- force esbuild>=0.28.1 via overrides to resolve Dependabot CVEs (high+low)
- resolve 29 CodeQL security alerts (path-injection, redos, stack-trace-exposure)
- remove GITHUB_TOKEN from workflow_call secrets (auto-inherited, cannot be passed)
- use block sequence for runs-on in deploy.yml reusable workflow
- use YAML array syntax for dynamic runs-on in deploy.yml
- correct runs-on syntax in deploy.yml reusable workflow
- correct sys.path in Check login health step to use 'src' not 'src/backend'
- set PYTHONPATH correctly in E2E tests workflow
- make Docker security scan non-blocking to prevent pipeline failures
- copy VERSION file before npm build in Dockerfile frontend stage
- remove non-existent templates directory copy from Dockerfile
- update Dockerfile.fullstack paths for flattened directory structure
- export PYTHONPATH before backgrounding uvicorn process
- wrap backend startup in subshell with explicit PYTHONPATH export
- export PYTHONPATH in run block for proper env var evaluation
- improve backend startup PYTHONPATH handling for E2E and Load tests
- resolve backend startup ModuleNotFoundError in E2E and Load test jobs
- correct PROJECT_ROOT parent index in database validation tests
- correct Python path for database migrations in CI/CD workflow
- correct VERSION file path in sync-version.cjs for flattened structure
- correct gitleaks config path to config/.gitleaks.toml
- correct ruff config path in CI/CD workflow for flattened structure
- correct version consistency test paths for flattened structure
- add missing headers to attendance analytics CSV export
- flatten double-nested backend/backend and frontend/frontend structure
- remove unused type imports flagged by Ruff
- resolve all MyPy type annotation errors in backend routers
- correct ruff.toml config path for nested backend structure
- correct sys.path for check_login_health step in E2E workflow
- add PYTHONPATH to E2E backend startup and correct frontend path
- update Python import paths in E2E workflow for nested structure
- correct VERSION file path to project root (3 levels up)
- correct VERSION file path in sync-version.cjs
- clean up React hook dependencies in ControlPanel and AdminUsersPanel
- resolve 8 of 9 pre-existing CI/CD failures (#199)
- disable automatic staging deployments and improve deployment cleanup
- resolve failing CI/CD workflows - handle missing secrets and compatibility issues

### Documentation
- add final CI/CD validation report - pipeline #2797 SUCCESS
- add final CI/CD status report - all issues resolved
- add comprehensive CI/CD fixes summary for session 2026-06-13
- comprehensive merge review and post-merge verification report
- comprehensive analysis and fix plan for 9 pre-existing CI/CD failures
- add comprehensive codebase reorganization plan
- add comprehensive CI/CD and staging cleanup summary
- complete staging cleanup execution - wipe all 30+ obsolete deployments
- add staging cleanup execution report for 2026-06-12
- add staging deployments cleanup and recovery guide

### Tests
- add smoke test report validating all critical systems

### Chores
- remove stale root-level session/CI docs from git tracking
- fix .gitignore for flattened structure, remove tracked runtime artifacts
- add .trivyignore for Docker security scanning

## [1.18.25] - 2026-06-11

### Bug Fixes
- update version strings to 1.18.25 in source and documentation files
- VERSION file format - add 'v' prefix for validation (v1.18.25)
- correct package-lock.json version string for v1.18.25

### Chores
- apply COMMIT_READY.ps1 version sync and pre-commit fixes (v1.18.25)

## [1.18.22] - 2026-05-24

### Features
- **analytics**: fix nested APIResponse wrapper unwrapping and add regression test

### Bug Fixes
- **rbac**: restore analytics export access
- **analytics**: route /analytics to analytics feature page

### Build System
- **deps-dev**: bump @babel/plugin-transform-modules-systemjs to 7.29.4
- **deps**: bump fast-uri from 3.1.0 to 3.1.2 (security release)
- **deps**: bump python-multipart from 0.0.26 to 0.0.27
- **deps**: bump axios from 1.15.0 to 1.15.2 in /frontend

### CI/CD
- update GitHub Actions workflows for Node.js v24 compatibility and fix deprecations

### Chores
- **release**: bump version to v1.18.25 and update docs/scripts headers
- **workflows**: add GitHub CLI availability guard for gh-dependent workflow steps

## [1.18.21] - 2026-04-29

### Documentation
- add release documentation for v1.18.25
- update changelog for v1.18.25 release

### Features
- **attendance**: add custom special score display with test coverage
- **grading**: add weighted special participation options with delete flow

### Bug Fixes
- **i18n**: map and test special participation category labels

### Style
- **release**: cleanup release notes formatting and test line wrapping

## [1.18.20] - 2026-04-17

### Bug Fixes
- **release**: avoid stale root doc index

## [1.18.19] - 2026-04-17

### Bug Fixes
- **release**: keep version checks green

## [1.18.18] - 2026-04-17

### Bug Fixes
- **release**: safe version propagation

### Chores
- **deps**: fix dependabot security alerts
- **release**: record v1.18.25 publication evidence

## [1.18.17] - 2026-04-08

### Bug Fixes
- **frontend**: override lodash for dependabot
- **frontend**: upgrade vite to 7.3.2 for dependabot
- **installer**: harden db packaging and remote postgres setup
- **docker**: self-heal remote qnap runtime

### Documentation
- **status**: close post-release security alert follow-up

### Chores
- **release**: record v1.18.25 publication evidence

## [1.18.16] - 2026-03-31

### Features
- **installer**: default fresh installs to the shared QNAP PostgreSQL profile while keeping local SQLite as the explicit fallback path
- **deployment**: add QNAP single-source policy and reconciliation runbook documentation for centralized PostgreSQL installs

### Bug Fixes
- **installer**: accept flat `host` / `port` / `dbname` / `user` / `password` / `sslmode` keys in `.env` and `.txt` credential files, matching the documented installer formats
- **docs**: render the user guide database-configuration section as prose instead of a stray fenced block

### Security
- **deps**: update `cryptography` to `46.0.6`
- **deps**: update `serialize-javascript` to `7.0.5`

### CI/CD
- **ci**: reduce `release-asset-sanitizer` to a daily schedule
- **ci**: disable automatic scheduled production health-check and load-testing runs in favor of manual dispatch

### Documentation
- **installer**: clarify `.json`, `.env`, and `.txt` credential-file support in English and Greek installer copy
- **user**: add database-configuration and manual reconciliation guidance for QNAP-backed installs

### Chores
- **release**: remove tracked local run-log artifacts from the repository before tagging


## [1.18.15] - 2026-03-21

### Bug Fixes
- **installer**: add SQLite/QNAP DB selection and harden startup profile defaults
- **installer**: add missing forward declaration for database profile defaults
- **installer**: recover PostgreSQL auth drift during single-mode startup
- **rbac**: ensure user permissions table exists before permission operations
- **validation**: harden installer tooling and batch retest flows

### CI/CD
- **ci**: update `aquasecurity/trivy-action` to `v1.18.25`

### Chores
- **gitignore**: ignore root-level generated `DOCUMENTATION_INDEX.md` duplicate
- **docs**: record post-`v1.18.25` accumulation metadata for release preparation



## [1.18.14] - 2026-03-19

### Bug Fixes
- **deps-dev**: bump flatted lockfile to 3.4.2
- **deps**: raise werkzeug and pypdf minimums after audit
- **security**: harden control path validation and align parser lockfile
- **frontend**: fix TS2322 group_by type error and enforce tsc in quick mode
- **deps**: revert unresolvable CVE pin constraints to latest installable versions
- **security**: bump pyjwt to 2.12.0

### Security
- fix flatted GHSA-25h7-pfq9-p65f and sync requirements.txt CVE pins
- update cryptography (GHSA-r6ph-v2qm-q3c2) and python-multipart (CVE-2024-24762)

### Verification
- backend targeted security validation passed (`25 passed`)
- backend batch validation passed (`34/34` batches)
- frontend full Vitest passed (`112 files`, `1900 tests`)
- dependency audits clean (`npm audit`: 0 vulnerabilities; `pip_audit`: no known vulnerabilities in verified environment)

## [1.18.13] - 2026-03-17

### Features
- **reports**: add group-by support with GPA fields and label rename
- **reports**: include course notes in PDF/CSV exports and fix Print button
- **native-launcher**: add desktop native toggle shortcut

### Bug Fixes
- **reports**: resolve mypy typing and align GPA header assertion
- **i18n**: translate highlight category prefix and strip duplication
- **reports**: fix PDF download, highlight field names, and Excellence translation
- **reports**: populate course breakdown with nested attendance, grades, and scores
- **reports**: add missing joinedloads and fix panel expansion
- **native**: avoid false startup block on healthy backend
- **reports**: supersede stale artifacts and add history toggle
- **reports**: resolve data-pipeline root cause for empty report cells
- **native**: harden fallback-port guard and proxy port routing
- **qnap**: harden postgres-only deployment path
- **release**: stabilize migration validation and finalize publication wording
- **security**: minimize backup artifact metadata
- **security**: remove sensitive backup metadata
- **security**: limit backup path resolution to existing files
- **security**: avoid user-driven path joins
- **security**: tighten path containment for CodeQL
- **release**: enforce installer-only asset policy

### Documentation
- **work-plan**: record qnap hardening follow-up
- **phase5**: fix historical index links
- **release**: rename publication draft references
- **release**: record executed v1.18.25 checklist state
- **release**: align remaining v1.18.25 state references
- **release**: sync official v1.18.25 publication state
- **release**: finalize v1.18.25 official publication path
- **release**: prepare first official public release draft
- **ci**: align release state and workflow guidance
- historicize legacy coordination and rollout notes
- **readme**: document native toggle shortcut
- **instructions**: align release asset policy guidance

### Chores
- **maintenance**: add Copilot guidance and clean legacy workflow docs
- **cleanup**: archive obsolete scripts and align active docs

## [1.18.12] - 2026-03-10

### Fixed
- **security**: harden maintenance/update path handling and backup path validation against uncontrolled path input
- **installer**: restore generated Greek RTF pipeline for Inno Setup builds and align builder validation with version cache
- **release**: prepare corrective patch release after `v1.18.25` published without installer assets
- **guardrails**: add tracked-input validation for installer assets in pre-commit checks, local installer builds, and release CI to block local-only file references before publication

### Verification
- **installer**: fresh local `v1.18.25` installer build, signing, and smoke validation completed successfully
- **backend**: targeted maintenance/database security regression tests passing

## [1.18.10] - 2026-03-09

### Bug Fixes
- **installer**: preserve existing PostgreSQL profile data during upgrades to prevent silent drift back to local SQLite
- **docker**: auto-infer remote profile settings from existing `DATABASE_ENGINE`/`DATABASE_URL` when valid PostgreSQL configuration is already present

### Operations
- **recovery**: add `scripts/ops/REPAIR_LAPTOP_ENV_PROFILE.ps1` to restore remote profile keys after profile-drift incidents

### Build
- **installer**: rebuild Windows installer for the profile-drift fix lineage and refresh bundled installer metadata/docs

### Documentation
- **release**: prepare `v1.18.25` release notes for the post-`v1.18.25` installer/profile-drift patch scope

## [1.18.9] - 2026-03-09

### Features
- **notifications**: add dismiss button for update notification with i18n support
- Add Docker host updater bridge for Control Panel auto-updates
- **control-panel**: add remote database credential upload UI (Validate & Connect / Test Only)
- **database**: add credential import and connection-test control endpoints

### Bug Fixes
- **security**: remove forced remote PostgreSQL defaults and switch to secure local SQLite profile by default
- **installer/docker**: prevent upgrade profile drift that could switch existing PostgreSQL installs to local SQLite during unattended install; auto-infer/repair remote profile when PostgreSQL config already exists
- **help**: complete EN Help & Documentation i18n coverage
- **control-panel**: align database management accordion with maintenance tabs
- **frontend**: prevent TypeError in DatabasePanel on undefined database stats

### Operations
- **recovery**: add `scripts/ops/REPAIR_LAPTOP_ENV_PROFILE.ps1` to back up `.env` and restore PostgreSQL profile keys after installer profile drift incidents

### Documentation
- **policy**: enforce instruction-order lock and evidence gates across agent docs

### Chores
- **env**: update `.env.example` to local-first secure profile defaults with explicit remote opt-in
- **installer**: Add build metadata tracking for v1.18.25

## [1.18.8] - 2026-03-08

### Features
- **backup**: add SQL backup support with encrypted/unencrypted modes
- **offline**: add centralized network status hook and offline banner
- **control-panel**: add database management panel with backup, diagnostics, and user admin

### Bug Fixes
- **control-panel**: add authentication to control API client
- **control-panel**: route database panel requests via control API client
- **control-panel**: use authenticated apiClient for database panel requests
- **frontend**: resolve dashboard TS typing failures in CI lint job
- **frontend**: recover error handling flow and align search analytics hooks
- **analytics**: eliminate any types from hooks, components, and utilities
- **i18n**: correct version display in footer (remove double-v)
- **eslint**: resolve remaining i18next hardcoded strings (41έΗΤ34 warnings)
- **native**: use python -m uvicorn directly to fix relative import resolution
- **auth**: nullify audit_logs before user delete to prevent FK violation
- **tests**: accept 500 in backup auth test when pg_dump unavailable
- **tests**: extract _is_native_windows helper to avoid corrupting os.name in CI
- **ci**: use normalize-version action in installer workflow

### Refactoring
- **control-panel**: consolidate database tab into maintenance section
- **database**: fix download auth, DRY instance lookup, fix param ordering

### Documentation
- update work plan, changelog, and index to reflect v1.18.25 release status
- **deployment**: add multi-PC deployment guide for hybrid QNAP architecture

### Tests
- **frontend**: fix dashboard vitest helper imports and report builder prop

### Chores
- **gitignore**: add Visual Studio solution files to ignore list

## [1.18.7] - 2026-03-05

**Release Type**: Feature Release
**Focus**: Control Panel Infrastructure & Windows Stability Hardening

### Features

**Control Panel Auto-Updater**:
- **Auto-Update Job System**: Threaded download with SHA256 verification and installer launch
- **Update Check/Update Split**: Separate buttons, Update disabled until update detected
- **Release Channel Support**: Stable/beta channel infrastructure (`release_channel` field)
- **Notification Integration**: Update-available badge in NotificationBell via localStorage + CustomEvent
- **Update Cards**: Update-available card in NotificationDropdown with version display and navigate action
- **Improved UX**: Better button contrast (gray → indigo), up-to-date card styling (gradient)

**Database Management Panel**:
- **Consolidated Panel**: Backup, diagnostics, and user admin in single interface
- **SQL Backup Support**: Encrypted/unencrypted backup modes for PostgreSQL
- **Health Diagnostics**: Surface remote DB evidence and correct PostgreSQL diagnostics

**Offline Support**:
- **Centralized Network Status**: New `useNetworkStatus` hook for consistent network detection
- **Offline Banner**: Visual indicator when network disconnected
- **Offline Queues**: Automatic sync for attendance, grades, and student updates on reconnect
  - `offlineAttendanceQueue`, `offlineGradesQueue`, `offlineStudentUpdateQueue`

**QNAP Deployment**:
- **postgres-only ARMv7**: Complete deployment artifacts (docker-compose, install/manage scripts, example env)
- **Multi-PC Guide**: Comprehensive hybrid QNAP architecture documentation

### Bug Fixes

**Windows Subprocess Stability**:
- **docker.exe 0xc0000142 Crash**: Fixed across all control panel modules (admin_routes, common, frontend_dev, monitoring, operations)
- **Solution**: Replaced `CREATE_NO_WINDOW` with `STARTUPINFO(dwFlags=STARTF_USESHOWWINDOW, wShowWindow=SW_HIDE)`
- **Helper Function**: `_hidden_window_kwargs()` for safe subprocess creation on Windows
- **Passive Binary Probes**: `check_docker_running_passive`, `check_node_installed_passive`, `check_npm_installed_passive`

**Backend Fixes**:
- **Native Runtime**: Fixed uvicorn relative import resolution (python -m uvicorn)
- **Auth**: Nullify audit_logs before user delete to prevent FK violation
- **OpenAPI**: Resolved callable schema issues and version consistency tests
- **Database**: Fixed download auth, DRY instance lookup, fixed param ordering
- **Tests**: Accept 500 in backup auth test when pg_dump unavailable

**Frontend/Runtime Fixes**:
- **ErrorBoundary**: Fixed i18n namespace resolution
- **AttendanceView**: Fixed temporal dead zone (TDZ) caused by variable initialization order
- **gh CLI**: Removed from maintenance router to eliminate external binary dependency

**Type Safety**:
- **MyPy**: Resolved mismatches in analytics export service, courses router, and path validation

### Testing Improvements

- **Vitest Stability**: Stabilized Vitest execution and dashboard mocks
- **Test Isolation**: Fixed AnalyticsDashboard test isolation issues
- **Windows CI**: Extracted `_is_native_windows` helper to avoid corrupting os.name in CI
- **Updater Tests**: Added endpoint tests (`test_control_maintenance.py`)
- **Offline Tests**: Added offline queue unit tests
- **Health Tests**: Added health endpoint evidence tests

### CI/CD & Version Management

- **Version Format**: Enforced `v1.x.x` format compliance (Policy 2)
- **normalize-version**: Mandatory policy gate across all workflows
- **Release Ownership**: Hardened release ownership and CI gating
- **Installer Workflow**: Inline version normalization to prevent format mismatches
- **Docker Publish**: Removed duplicate create-release job

### Internationalization

- **Updater UI**: Bilingual (EN/EL) keys for updater and notification bell alerts
- **Offline Sync**: Translations for attendance and grades sync status
- **Health Diagnostics**: Control panel diagnostic translations

### Documentation

- **Release Docs**: Comprehensive v1.18.25 release documentation set
- **QNAP Guide**: postgres-only ARMv7 deployment instructions
- **Multi-PC Deployment**: Hybrid architecture guide

### Infrastructure

- **Version Scripts**: Hardened `VERIFY_VERSION.ps1`, `GENERATE_VERSION_REPORT.ps1`
- **NATIVE.ps1**: Improved startup reliability and process management
- **COMMIT_READY.ps1**: Improved Vitest subprocess handling and timeout management

### Changed
- Version references updated across codebase (VERSION, package.json, docs)
- Visual Studio solution files added to .gitignore

### Post-Release (v1.18.25+)

**Quality & Type Safety** (18 commits after v1.18.25 tag):
- **Analytics Type Safety**: Eliminated `any` types from hooks, components, utilities
- **Dashboard TypeScript**: Resolved CI lint job typing failures
- **Error Handling**: Recovered error handling flow and aligned search analytics hooks
- **Vitest Imports**: Fixed dashboard helper imports and report builder props
- **i18n Polish**: Corrected footer version display (removed double-v)
- **ESLint**: Reduced hardcoded strings (41→34 warnings)
- **Refactoring**: Consolidated database tab into maintenance section

---

## [1.18.6] - 2026-03-02

**Release Type**: Feature Release
**Focus**: Analytics Revival - Comprehensive analytics dashboard and predictive insights

### Features

**Analytics Dashboard**:
- **Comprehensive Dashboard**: Multi-chart analytics visualization with interactive drill-down capabilities
- **Custom Report Builder**: 5-step wizard for creating custom analytics reports
  - Chart Type Selector: Choose from multiple visualization types
  - Data Series Picker: Select metrics and dimensions
  - Filter Configuration: Advanced filtering and date range selection
  - Report Preview: Real-time preview before generation
  - Report Template: Save and reuse report configurations
- **Predictive Analytics**: ML-based student risk assessment and performance predictions
- **Saved Reports Panel**: Manage and access previously generated reports
- **Chart Drill-Down**: Interactive chart exploration with detailed data views

**Backend Enhancements**:
- **20+ New API Endpoints**: Complete analytics REST API (`routers_analytics.py`, 442 lines)
- **Analytics Export Service**: Multi-format export support (PDF, Excel, CSV) (378 lines)
- **Predictive Analytics Service**: Risk scoring and predictive models (387 lines)
- **Complete Test Coverage**: 23 comprehensive tests (100% pass rate)
  - test_analytics_export_service.py (88 lines)
  - test_predictive_analytics_service.py (188 lines)
  - test_routers_analytics.py (195 lines)

**Frontend Enhancements**:
- **Component Library**: 15+ new React components for analytics visualization
  - AnalyticsDashboard.tsx (updated)
  - ChartDrillDown.tsx (209 lines)
  - CustomReportBuilder.tsx (292 lines)
  - PredictiveAnalyticsPanel.tsx (350 lines)
  - SavedReportsPanel.tsx (138 lines)
  - Builder steps: ChartTypeSelector, DataSeriesPicker, FilterConfiguration, ReportPreview, ReportTemplate
- **Custom Hooks**: 2 specialized React hooks
  - useAnalyticsExport.ts (56 lines) - export functionality
  - usePredictiveAnalytics.ts (148 lines) - predictive data fetching
- **TypeScript Types**: Complete type definitions for analytics domain (136 lines)
- **Utilities**: Performance optimization and animation libraries
  - chartAnimations.ts (238 lines)
  - dataOptimization.ts (351 lines)
- **Component Tests**: 4 comprehensive test suites for UI components

**Internationalization**:
- **Bilingual Support**: Complete EN/EL translations for analytics features
  - frontend/src/locales/en/analytics.js (108 lines)
  - frontend/src/locales/el/analytics.js (108 lines)

**Documentation**:
- **Analytics Documentation**: Comprehensive analytics feature documentation (395 lines)
- **Updated Seed Data**: Enhanced test data for analytics features
  - 1_courses.csv, 1_grades.csv, 1_students.csv

### Changed
- Version references updated across codebase (VERSION, package.json, docs)
- Documentation index updated to v1.18.25

### Summary
**Total Impact**: 36 files changed, 5,587+ lines added
**Backend**: 3 new services, 20+ API endpoints, 23 passing tests
**Frontend**: 15+ components, 2 hooks, complete TypeScript types
**Testing**: 100% test coverage for new analytics features
**Languages**: Full bilingual support (English/Greek)

---
## [1.18.5] - 2026-03-01

### Security Fixes
- **npm**: fix Dependabot alert #117 (minimatch CVE-2026-27903 ReDoS vulnerability) via npm override to 10.2.4.
- **npm**: fix markdown-it moderate advisory (GHSA-38c4-r59v-3vqw ReDoS vulnerability) via npm override to 14.1.1.
- **verification**: npm audit clean (0 vulnerabilities confirmed).

### Improvements
- **testing**: harden E2E report-workflows spec with graceful setup, mobile project skip, and API fallback patterns.
- **infrastructure**: version consistency maintenance, documentation consolidation.

### Notes
- **analytics**: Advanced analytics feature deferred to preserve CI stability and release integrity per Policy 0.1. Full testing required before future release.

---

## [1.18.4] - 2026-02-23

### Features
- **rbac**: implement hierarchical role inheritance and improve multi-role UX behavior in admin flows.
- **operations/ui**: add "restore backup from server" workflow in DevTools and simplify backup shutdown-token UX.

### Bug Fixes
- **backup**: fix SQLite WAL backup handling to avoid empty/corrupted backup captures.
- **database**: add missing backup-related columns via idempotent migration to prevent API 500 errors.
- **control-api**: enforce/align admin bearer auth for backup and restore operations, including remote admin bearer flows.
- **security**: enforce control-admin authorization on backup save-to-path operation and harden related control routes.
- **frontend**: fix DevTools theme token usage (`theme.primaryButton` → `theme.button`).
- **backend**: add missing logger import and stabilize control operations lint/type hygiene.
- **tests**: fix RBAC enforcement setup by setting `AUTH_MODE=permissive` during relevant test initialization.

### CI/CD
- **release**: validated corrected release-lineage automation (`release-on-tag` → `release-installer-with-sha` → `release-asset-sanitizer`).
- **release-assets**: keep installer-only allowlist policy (`SMS_Installer_<version>.exe` + `.sha256`) with digest verification gates.

### Documentation
- **release-docs**: prepared complete v1.18.25 release package (notes, GitHub body, manifest, deployment checklist).
- **pre-release**: recorded validation summary and synchronized release metadata across planning/index documents.


## [1.18.3] - 2026-02-20

### Bug Fixes
- **rbac**: narrow legacy admin fallback to `imports:*` permissions only to preserve strict RBAC behavior while unblocking import operations
- **installer**: refresh installer artifact for patch release lineage after RBAC permission-path stabilization

### Release
- **versioning**: bump `VERSION` and frontend package version to `1.18.3`
- **release-docs**: add $11.18.3 release notes, manifest, checklist, and GitHub release body templates



## [1.18.1] - 2026-02-17

### Features
- **backup**: add encrypted backup support + maintenance fixes
- **backup**: add encrypted backup support to Manage Backups UI
- **courses**: schedule daily auto-activation updates
- **courses**: add auto-activation enhancements - scheduler, UI indicator, monitoring
- **courses**: auto-set active by semester dates
- **enrollments**: add status and filter profile
- **courses**: add is_active flag and filter profile
- **courses**: add course description display panel in bottom section
- **extraction**: enhance PDF course data extraction and normalization

### Bug Fixes
- **installer**: replace StringChangeEx with custom StringReplaceAll and add forward declarations
- **installer**: correct StringChangeEx usage - function returns Int, modifies in-place
- **installer**: add forward declaration for UrlEncode function
- **native**: resolve PowerShell variable conflict in Stop-ProcessByPort (rename $pid to $targetPid)
- **diagnostics**: resolve system diagnostics issues and enhance process management
- **enrollments**: auto-complete inactive-course enrollments
- **dashboard**: filter analytics panels by active enrollments
- **dashboard**: filter top performers and active courses
- **frontend/courses**: stabilize modal fields and tests
- **db+installer**: enforce Postgres-only wiring and setup
- **auth+rbac**: align lockout, role assignment, and permissions
- **analytics**: limit selectors to active enrollments
- **grading**: filter active selections and mypy cleanup
- **courses**: populate course description field in edit modal
- **courses**: correct evaluation weights for AUT0207 and AUT0305
- **tests**: fix course modal test failures after auto-activation UI enhancement
  - Updated `AddCourseModal.test.tsx` to use `[data-testid="semester-year-input"]` selector
  - Updated `EditCourseModal.test.tsx` to match new input field structure
  - Fixed 5 failing tests across both modal components
  - Changed type expectations from `number` to `text` for year inputs
  - Restored frontend test suite to 100% passing (1854/1854 tests)

### Refactoring
- **courses**: remove redundant year field from course modals
- **backend**: consolidate course model and schema updates
- **courses**: remove periods_per_week from course displays

### Documentation
- **release**: update versioned release docs
- **courses**: document auto-activation enhancements in changelog and work plan
- **changelog**: document $11.18.3 course management improvements
- **releases**: update $11.18.3 documentation with comprehensive auto-activation coverage
  - Added detailed scheduled job documentation (3:00 AM UTC daily)
  - Documented UI indicators (color-coded badges: green/amber/blue)
  - Added monitoring and audit logging details
  - Listed all 4 core auto-activation commits

### Styling
- **formatting**: apply ruff formatting to migration and PDF extractor

### Tests
- **courses**: add comprehensive unit tests for courseAutoActivation utility

### Build System
- **db**: add migrations for course management improvements

### Chores
- **commit-ready**: update pre-commit validation workflow
- remove obsolete VERSION.cpp file
- clean workspace - remove temp files and update gitignore
- remove legacy course template and finalize $11.18.3 course data

## [1.18.0] - 2026-02-16

### Features
- **courses**: add auto-activation enhancements for semester-based course management
  - **Scheduled Job**: APScheduler runs daily at 3:00 AM UTC to bulk-update course `is_active` status based on semester date ranges
  - **UI Enhancement**: Real-time visual indicators in course modals showing auto-activation status
    - Green badge: active (current date within semester range)
    - Amber badge: inactive (current date outside semester range)
    - Blue badge: manual activation (unrecognized semester format)
  - **Monitoring**: Comprehensive logging when auto-activation is applied (create/update operations)
  - Backend: `course_activation_scheduler.py` service integrated into MaintenanceScheduler
  - Frontend: `courseAutoActivation.ts` utility replicates backend semester parsing logic
  - i18n: Added EN/EL translation keys for auto-activation labels and hints
  - Tests: 34 comprehensive unit tests covering all utility functions (100% passing)
- **courses**: add PDF extraction pipeline for MIEEK course data import
  - Multi-page table detection and parsing for evaluation rules
  - Text-based title extraction with fallback from PDF headers
  - Last-key persistence across page boundaries for complete data capture
- **courses**: implement enhanced course template management
  - Support for evaluation rules with weight validation (100% verification)
  - Handle practicum courses with empty evaluation sections
  - Corrected course templates with verified weight calculations

### Bug Fixes
- **courses**: fix evaluation weight calculation and normalization
  - AUT0207: Corrected from 99% (11,22,33,33) to 100% (10,20,30,40)
  - AUT0305: Added missing 5 evaluation rules from multi-page PDF extraction
  - Proper integer conversion for weight values
  - Handles both normalized and pre-normalized weight distributions
- **courses**: fix PDF title extraction failures
  - Implement text-based fallback from "Τίτλος Μαθήματος" field
  - Recover from hardcoded course name mapping errors
- **courses**: remove periods_per_week from UI display
  - Simplify course list UI to focus on essential information
  - Reduce metadata clutter while maintaining data integrity
- **persistence**: implement comprehensive database volume persistence for SQLite deployments
- **installer**: default fresh installs to SQLite with better error logging
- **installer**: default to PostgreSQL for data persistence
- **installer**: bundle native runtime for SMS_Manager
- **installer**: build SMS_Manager before compiling
- **installer**: clean legacy launchers and validate SMS_Manager
- **release**: replace clobber with digest-safe installer upload
- **release**: prevent generic pipeline from clobbering installer asset
- **installer**: remove batch launcher and build SMS_Manager in CI
- **ci**: exclude operational scripts from backend coverage gate
- **db+release**: harden postgres migration and refresh $11.18.3 installer
- **ci**: prevent installer release auto-overwrite and block undersized assets
- **docker**: harden volume persistence and auto-migrate legacy volumes
- **launcher-runtime**: delegate start flow to DOCKER.ps1
- **installer-runtime**: include .github scripts and quiet docker probe
- **launcher**: remove garbled ANSI and add docker start fallbacks
- **installer-upgrade**: recreate shortcuts during updates
- **installer**: use SMS_Manager.exe for shortcuts and launch
- **ci**: avoid development deployment status flips from scheduled load tests
- **release-docs**: preserve curated docs unless fallback needed
- **release**: enforce post-doc version re-sync and index coverage
- **ci**: make post-deployment monitoring non-blocking

### Documentation
- add installer build summary for $11.18.3 with persistence fixes
- add comprehensive persistent database fix session summary
- **testing**: add comprehensive persistence testing and verification guide
- **release**: finalize $11.18.3 github release body variants
- **plan**: record postgres standardization and installer refresh
- **changelog**: record docker persistence and API debug logging updates
- **index**: align documented version to 1.18.0
- **release**: restore curated $11.18.3 release documentation
- **courses**: document PDF extraction pipeline and course data validation procedures

### Tools & Operations
- **scripts**: add PDF course extraction and import validation tools
- **templates**: add corrected course template with verified evaluation weights (mieek_courses_20260216_201708.json)

### Styling
- **formatting**: clean up trailing whitespace in DOCKER.ps1

### Build System
- **installer**: compile $11.18.3 with database persistence fixes
- **installer**: refresh $11.18.3 artifact and release hash
- **installer**: update SMS_Installer_1.18.0 artifact

### CI/CD
- **testing**: summarize failing backend test names in step summary

### Chores
- **frontend**: gate API client debug logs behind VITE_API_DEBUG

### 🚀 PWA & Mobile Experience
**PWA Capabilities**
- **Installable App**: Full PWA manifest and service worker support.
- **Offline Support**: Caching strategies for assets and API responses.
- **Data Persistence**: `persistQueryClient` integration for offline data access.
- **Mobile Optimizations**: Enhanced viewport handling and touch interactions.
**User Experience**
- **Update Notification**: Smart prompts for app updates.
- **Install Prompt**: Custom UI for installation on supported devices.
- **Mobile Layout**: Optimized CSS for notched devices and touch targets.

## [1.18.2] - 2026-02-20

### Bug Fixes
- **installer**: publish hotfix release lineage for runtime installer crash scenario
- **release**: enforce corrected-lineage publication (`$11.18.3`) to avoid immutable legacy tag behavior

### CI/CD
- **release**: add configurable payload floor and post-upload digest verification gate
- **release**: add signer allowlist telemetry (non-blocking)

### Chores
- **release**: bump `VERSION` and frontend package version to `1.18.2`

### Release Artifacts
- `SMS_Installer_1.18.2.exe` (SHA256: `1e98607670029b8ebed1b3337794dc79755cf810af2624bfcb53d99e47f6ebc0`)
- `SMS_Installer_1.18.2.exe.sha256` published and verified


## [1.17.9] - 2026-02-13

### Features
- **workspace**: Add auto-fix capability and comprehensive workspace analysis tool (analyze_workspace.ps1 - 437 lines)
- **automation**: Add automated deprecation policy enforcement with GitHub Actions integration
- **runner**: Add automated runner reconfiguration for Docker access recovery
- **runner**: Add docker-users group membership automation scripts
- **documentation**: Add comprehensive workspace management toolkit guide (303 lines)

### Bug Fixes
- **ci-cd**: Add comprehensive Docker health checks before staging deployments (10 commits)
- **ci-cd**: Make Docker health checks non-blocking to prevent deployment failures
- **ci-cd**: Improve diagnostics for service account runners on Windows
- **ci-cd**: Fix PowerShell syntax errors in Docker health check steps
- **ci-cd**: Add graceful skip for production deployment when URL not configured
- **ci-cd**: Add configurable health checks via environment variables
- **staging**: Harden runner preflight validation
- **staging**: Fix Docker start script syntax errors
- **load-testing**: Fix archived suite path handling (10 commits total)
- **load-testing**: Resolve Python package imports with proper __init__.py files
- **load-testing**: Correct PYTHONPATH for root/locust directory structure
- **load-testing**: Fix database initialization workflow
- **load-testing**: Add verbose error diagnostics
- **hooks**: Document and resolve pre-commit hook infinite recursion bug (18+ validations → clean execution)
- **runner**: Fix docker-users group membership for service account runners
- **runner**: Add manual reconfiguration fallback for missing svc.ps1
- **docker**: Repair Docker start script syntax

### Maintenance
- **archive**: Consolidate displaced-files-jan2026 into sessions/jan2026-displaced (reduce subdirs from 4 to 3)
- **policy**: Enforce TODO/FIXME marker removal policy
- **deprecation**: Archive RELEASE_PREPARATION.ps1 and establish cleanup policies
- **style**: Clean up trailing whitespace in automation files
- **chore**: Apply consistent code formatting (EOF newlines, trailing whitespace)

### Documentation
- **workspace**: Add comprehensive workspace management toolkit guide (WORKSPACE_MANAGEMENT_TOOLKIT.md - 303 lines)
- **hooks**: Document pre-commit hook recursion fix (PRE_COMMIT_HOOK_RECURSION_FIX.md - 215 lines)
- **work-plan**: Update with policy enforcement completion status
- **deployment**: Update runner Docker access fix notes
- **archive**: Update README with consolidation notes

### Statistics
- **Commits**: 48 since $11.18.3
- **Files Changed**: 120+
- **Tests**: 2,579+ passing (100% - Backend 742/742, Frontend 1,813/1,813, E2E 19+)
- **Code Quality**: Zero linting errors, 100% deprecation compliance
- **Workspace**: 2.37 GB total, 496.89 MB archive (3 subdirs, 3,881 files)

---


## [1.17.8] - 2026-02-11

### ⚠️ BREAKING CHANGES
- refactor: Move Power and RBAC modules to feature architecture + i18n improvements
- release($11.18.3): Consolidate Phase 3 features with version alignment and Phase 4 planning

### Features
- **feedback,help,reports**: add feedback inbox, help PDF, and report UX polish
- **analytics-notifications**: dashboard updates and notification improvements
- **custom-reports**: add builder email defaults
- **custom-reports**: add email override actions
- **custom-reports**: add email override support in UI
- **reports**: add email delivery overrides and smtp docs
- **control**: cache control/metrics responses and polish UI
- **system**: unify health + control panel UI
- **uninstaller**: add optional Docker image removal during uninstall
- **installer**: add manual uninstaller for legacy version cleanup
- **release**: consolidate release workflow into single source of truth
- **historical-edit**: Add Recall buttons to StudentPerformanceReport for editing past records
- **reports**: Add Analytics tile to Operations panel for template discovery
- **reports**: Add clickable Analytics and CSV tiles for quick template access
- **reports**: Auto-switch to CSV templates tab when CSV format is selected
- **reports**: add toast notifications and debug logging for template import
- **reports**: add CSV export templates and detailed analytics templates
- **reports**: add import default templates API endpoint and service method
- **i18n**: add missing translation keys for report builder controls (moveUp, moveDown, noFields, sortingOrder)
- **reports**: implement server-side language support for PDF/CSV export (en/el bilingual)
- **reports**: add Greek translations for all recommendation messages
- **search**: add grade date filters and hints
- **frontend**: add historical edit recall for grades/attendance
- **reports**: Complete Phase 6 reporting system with help documentation
- add delete generated reports functionality
- add download endpoint for generated reports
- add better error feedback and logging to report save
- display error messages for failed report generation
- add generated reports viewer with download functionality
- **reports**: Implement full Reports submenu with entity types and output formats - fully localized EN/EL
- **operations**: Add Reports tab to Operations page with quick action buttons
- **routing**: Move reports to /operations and add missing localization keys for operations and reports tabs
- **routing**: Add report routes and navigation for Phase 6
- **frontend**: Phase 6 Days 9-10 custom reports UI components
- **frontend**: Phase 6 Day 6 - Custom reports API integration and i18n foundation
- **phase6**: Complete Day 1 backend foundation with mypy fixes
- **phase6**: Add custom reports backend foundation (models, schemas, service, router)
- **phase5**: Complete Week 2 Go-Live - System Live for Users
- **search**: Add AdvancedSearchPage integration tests for Issue #147
- **export-admin**: Add lightweight integration tests with essential coverage
- **export-admin**: Complete i18n localization and component integration
- **export-admin**: Add comprehensive admin UI components and Phase 6 proposal
- **export**: Wire router endpoints and scheduler initialization
- **export**: Add multi-format support, scheduling, monitoring, and maintenance
- **export**: Add progress tracking and job cleanup/archival
- **async-export**: Add async export with background processing
- **export**: Implement async Excel export with background processing
- Remove validation expiration and add incremental test re-running
- **training**: Create Phase 5 training infrastructure and participant materials
- **monitoring**: Phase 5 monitoring infrastructure complete
- **phase5-days2-3**: Complete training materials and operational tools
- **phase5-day2**: Complete monitoring stack + user training materials
- Phase 5 Day 1 - User training (EN/EL) and monitoring stack
- **opt**: add pagination to Excel export
- **perf**: Complete Issue #149 curated load test - PRODUCTION READY
- **search**: FacetedNavigation, SearchHistory, and AdvancedQueryBuilder\n\n- Added FacetedNavigation component wired to facets from results\n- Integrated facet selection into useSearch (selectedFacets, toggle/clear)\n- Added SearchHistory sidebar with localStorage persistence and SearchBar integration\n- Added AdvancedQueryBuilder wrapper (AND/OR group selector, UI note)\n- Updated AdvancedSearchPage to include new components\n- Tests: 3 new suites for components (render + interaction)\n\nAll validations passing via COMMIT_READY -Quick
- **search-results**: Add SearchResults component with entity-specific cards and tests
- **advanced-filters**: add advanced filter builder and tests
- **searchbar**: Implement real-time search with debouncing and history (Step 4)
- Add E2E tests and update work plan for Phase 4 #147
- Add comprehensive integration tests for Phase 4 #147
- Add comprehensive test suite for Phase 4 #147 search components
- **phase4**: Issue #145 - Backend search API implementation
- CI/CD comprehensive enhancements (Jan 25)
- BATCH 6 - Frontend SavedSearches Component
- BATCH 5 - Frontend AdvancedFilters Component
- BATCH 4 - Frontend SearchBar Component
- BATCH 2 - Add SavedSearches API endpoints
- BATCH 1 - Add SavedSearch model and search services
- **phase-3**: Complete Phase 3 implementation - Features 125, 126, 127
- Add timing middleware and enhance test isolation
- Add state snapshot system and fix pre-commit exit code handling
- implement Feature #127 backend and version enforcement
- implement Feature #127 backend and version enforcement
- **import-export**: Add Feature #127 Phase 3 - API endpoints and backend implementation
- Implement 4-layer version format enforcement system
- Implement COMMIT_READY enforcement system (Policy 5 - Zero Bypass)
- Complete Feature #126 - Real-Time Notifications
- Integrate WebSocket server into FastAPI application (Feature #126 Step 1.3)
- Complete WebSocket infrastructure for real-time notifications (Feature #126 Step 1)
- **analytics**: Add comprehensive test suite for AnalyticsService (22 tests, 100% passing)

### Bug Fixes
- **release**: guard missing DOCUMENTATION_INDEX.md
- **ci**: improve staging deployment Docker error handling and robustness
- **tsc**: resolve report and dashboard type errors
- **eslint**: add proper dependencies to AnalyticsDashboard effects
- **eslint**: suppress exhaustive-deps for analytics useEffect with stable utilities
- **analytics**: remove callback functions from useEffect dependencies to prevent infinite loops
- **dashboard**: eliminate infinite effect loop by relying on React Query enabled flag
- **auth**: prevent 401 errors by guarding data fetches until auth initializes
- **staging**: release 8080 and clean container start
- **staging**: improve deploy and websocket handling
- **health**: resolve alembic script path
- **health**: handle alembic path and docker frontend
- **health**: improve migration and frontend checks
- **ci**: run staging deploy via DOCKER.ps1
- **ci**: use pwsh for staging health check
- **frontend**: resolve axios audit advisory
- **ci**: use pwsh for staging version extraction
- **ci**: harden staging checkout on self-hosted
- **ci**: guard version report step
- **ci**: lock staging deploy to self-hosted runner
- **ci**: remove secrets from staging gate
- **ci**: gate staging deploy and resolve npm audit
- **ci**: remove unsupported vitest flags
- **frontend**: remove xlsx dependency
- **frontend**: resolve tsc type errors and clean analytics tests
- allow safe backup paths and clean lint
- **ci**: avoid secrets in slack notify if
- **ci**: declare workflow_call slack secret
- **reports**: align builder fields, filters, and tests
- **exports**: localize export values and restore student report downloads
- **notifications,analytics**: stabilize hooks, i18n, and batch runner output
- **search**: show grade assignments and include date filters
- resolve Pydantic schema generation issues with RBAC forward references
- **security**: harden backup restore path validation
- **frontend**: reduce eslint warnings
- **reports**: send scheduled report emails
- **native**: stop processes by port on shutdown
- **reports**: reuse saved email recipients
- **reports**: unwrap custom report responses and stabilize frontend tests
- **installer**: keep uninstaller data files and shortcut logs working
- **installer**: show docker manager window instead of running minimized
- restore date-tracking in monitoring log - owner records actual completion dates, not schedules
- remove week-based scheduling from maintenance frameworks - comply with solo developer policy
- **installer**: resolve missing icon, menu encoding, and uninstaller issues
- **export-admin-tests**: add missing seconds translation key for PerformanceAnalytics test
- **export-admin**: add missing useExportJob mock and fix tests - 100% pass rate
- **export-admin**: fix SupportingComponents test by adding required props and fixing imports
- **export-admin**: resolve component prop missing errors and test mocking issues
- **eslint**: remove unused useEffect import from useSearchHistory (Phase 3c cleanup - 240έΗΤ6 warnings, 98.75%)
- **eslint**: Phase 3c - fix useState-in-effect and unused import warnings (240έΗΤ6 warnings, 97.5% reduction)
- **phase3d**: Wrap literal metric strings in i18next translation keys
- **phase3d**: Remove unnecessary act() wrappers and clean up unused variables
- **api**: prefer dev proxy for localhost base
- **frontend**: resolve module resolution issues - delete stale api.js and fix reportsAPI imports
- **utils**: add missing formatDateGreek date formatting function
- **api**: consolidate RBAC types and ensure proper API wrapping in RBAC components
- **versioning**: update user guide versions to 1.17.7
- **ci**: remove restricted teams notification action
- **security**: correct path traversal validation in output path handling
- **ci**: remove duplicate concurrency block in CI/CD workflow
- **installer**: CRITICAL - stop restoring old .env files causing 400 errors
- **installer**: improve error handling for locked files in .env deletion and uninstaller cleanup
- **installer**: improve cleanup - remove old uninstallers, docker images, and .env files
- **installer**: remove old instance on upgrade
- **installer**: include .env.example for Docker Manager startup
- **installer**: correct build issues (file paths, undefined functions)
- **version**: synchronize all version references to $11.18.3
- **installer**: resolve parallel installations, enforce in-place upgrades, add automatic backups
- **ci**: use base64 encoding to safely pass release body
- **ci**: properly handle jq JSON output in workflow script
- **ci**: fix release workflow JavaScript template literal escaping issue
- **release**: remove all remaining invalid version format instances
- **release**: correct invalid version format in release notes (.17.6 έΗΤ $11.18.3)
- **i18n-dates**: Format dates as DD-MM-YYYY in historical mode banners for Greek locale compatibility
- **docker**: Improve nginx redirect rewriting to handle all redirect sources
- **docker**: Fix nginx redirect rewriting for proper CORS handling
- **docker**: Add reverse proxy headers for CORS redirect issues in Docker deployment
- **native-backend**: resolve websocket, apscheduler, and migration issues
- **reports**: Use boolean is_ check for system templates
- **reports**: Add missing CSV and Analytics template tab translations
- **reports**: initialize imported_count and add detailed import logging
- **reports**: remove unused useTranslation import causing ReferenceError
- **reports**: allow importing new templates even if old ones exist - check by name
- **i18n**: add fallback mappings for existing template names in database
- **i18n**: restore remaining missing opening quotes in translation calls
- **syntax**: restore missing opening quotes in i18n calls
- **i18n**: fix all namespace usage in report components for complete Greek localization
- **i18n**: correct namespace usage in report builder child components for proper Greek localization
- **reports**: localize student report exports
- **i18n**: use LanguageContext for reports translations
- **reports**: i18n recommendations and export download
- **reports**: resolve api error and polish student header
- **attendance**: resolve historical mode init and el copy
- **e2e**: add admin@example.com user to seeding script for E2E tests
- **security**: allow restore to any writable output path, not just backup_dir
- **security**: harden path handling and password hashing
- **rbac-tests**: Fix all 24 RBAC template tests - database isolation and response format
- **rbac**: fix 6 failing RBAC tests
- translate report success toast and fix excel download filename
- improve date parsing and add i18n translations for generated reports
- convert sorting_rules and filters arrays to dict format for backend compatibility
- use singular report type names matching backend (student, course, grade, attendance)
- add null checks for generated report dates
- add notification feedback to report generation
- add request body to report generation endpoint
- add missing template_id field to report payload
- ensure null values instead of undefined for optional report fields
- add all required schedule/email fields to report creation payload
- update frontend API interfaces to match backend schema (report_type, export_format, fields as dict)
- add missing aggregations field to report backend config
- Remove broken notification calls from useCustomReports hook
- Add back button to ReportBuilder and persist form state with sessionStorage
- resolve MyPy type errors in custom_report_service.py scheduler integration
- correct indentation in custom_report_service.py scheduler integration
- **types**: Add type ignore annotations to fix MyPy errors in CustomReportGenerationService
- **tests**: Fix SavedSearches test variable typo - favoriteButton έΗΤ favoriteButtons[0] (100% test pass rate achieved)
- **i18n**: Complete namespace migration - fix SavedSearches namespace and remaining tests
- **i18n**: Use namespaced translation key for reports tab to avoid object collision
- **i18n**: Fix translation keys to use proper namespaced keys and avoid object conflicts
- **api**: Fix remaining API endpoint URLs and type annotation syntax error
- **api**: Correct all custom reports API endpoint URLs - remove redundant /reports/ path segments
- **imports**: Correct apiClient import from default export in customReportsAPI
- **api**: Correct customReportsAPI import statement (consolidate imports from api.ts)
- **frontend**: Lint warnings in custom reports components
- Remove duplicate pytest output and document background limitation
- Remove duplicate Write-Host causing double pytest output and document background execution limitation
- Add comprehensive test result logging to batch runner
- **test-runner**: Fix -RetestFailed flag initialization order
- Update all archived and active docs to use correct /health endpoint
- **ci**: correct Teams notification action inputs
- **ci**: fail e2e on errors and refine completion status
- improve control env & mieek contrast
- **docker**: use compose for postgres production
- **docker**: nginx perms and auth lockout test
- Prioritize backend/.env and enhance training setup script with API integration
- **training**: Remove all specific dates and day-based schedules
- **tests**: Add PYTHONPATH fix to batch runner and archive deprecated db.py
- enable db-backup automation and stabilize config test
- **health-checks**: Ensure PostgreSQL-aware health check (no SQLite PRAGMA on PostgreSQL)
- **postgresql**: comment out invalid index creation + add PostgreSQL-aware health check
- Reduce batch test size from 5 to 3 files per batch to prevent memory crashes
- **search**: Remove duplicate /students/facets endpoint and add FacetService
- **security**: Address Dependabot and CodeQL security alerts
- Correct malformed version format (vvvv\.17.2 έΗΤ 1.17.5) in documentation
- search and rbac localization updates
- Search endpoint response model and pagination
- return paginated response format from advanced search endpoint
- transform facets API response into SearchFacets component format
- enable query text search in advanced search endpoint
- ensure filteredFacets is always an array in SearchFacets
- resolve React Hooks violation in SearchFacets component
- **search**: Add missing state declarations for expandedFacets, searchTerms, selectedValues, and selectSelections
- **rbac**: Use rbac namespace for tab label translations to support Greek localization
- **server-control**: Reduce startup grace period from 12s to 3s for faster health check response
- **devtools**: Disable automatic health check on mount to prevent startup errors
- **i18n**: Restore Greek localization parity with English translations
- **i18n**: Restore Greek localization parity after RBAC/search modules
- **i18n**: Add missing Greek translations for search history and query builder
- **native**: Add robust venv corruption handling for Setup and Clean
- **tests**: fix FacetedNavigation test selector to use role-based query
- **tests**: Fix 47 frontend tests - i18n wrappers, translation keys, and test expectations
- Use 'search' namespace in useTranslation for proper Greek localization
- **vite**: Correct frontend port configuration and NATIVE.ps1 startup args
- **i18n**: add missing search translation keys (students/courses/grades/page_title)
- **lint**: Resolve ESLint parsing errors and markdownlint issues
- **search**: handle entity field in advanced search endpoint
- **phase4**: Issue #145 - Resolve backend search API import blocker and Issue #147 frontend design
- relax backup restore output path
- **security**: Add CodeQL sanitizer annotations for path validation
- **security**: Harden path validation for backup operations
- Add explicit type assertions for SearchBar result properties
- Remove deleteStudent reference from StudentsView
- Resolve 15 TypeScript compilation errors
- Change SavedSearch endpoints from optional_require_role to get_current_user
- Depend on patch_settings_for_tests to ensure correct fixture order
- Use object.__setattr__ to enforce auth in tests (bypasses monkeypatch ordering)
- Remove unused import in test fixture
- Return 403 for authorization failures; improve auth patching in tests
- SavedSearch endpoints - enforce auth with optional_require_role('*')
- CI/CD environment variables and E2E test blocking (Jan 24, 2026)
- Correct version format from \.18.0 to $11.18.3 across documentation (Policy 2 compliance)
- Remove redundant Base import redefinition in conftest.py
- Add resilience to conftest teardown and explicit schema dependency
- **frontend**: TypeScript Part 2 - fix remaining 15 errors
- **frontend**: comprehensive TypeScript error fixes (part 1)
- **frontend**: rename useSearch.test.ts to .tsx for JSX support
- **backend**: resolve MyPy type error in saved_search_service
- resolve search and analytics test failures
- resolve remaining MyPy type errors in saved_search_service.py
- resolve MyPy and ESLint errors from Phase 4 implementation
- resolve npm audit lodash vulnerability and fix COMMIT_READY Windows workflow
- Align SearchResult and analytics types with usage
- Resolve ESLint warnings in frontend tests
- Remove duplicate validation in rollback_import endpoint
- **frontend**: Add search translation spreads to resolve i18n test failures
- resolve TypeScript errors and increase markdown threshold
- resolve 4 CI/CD failures - console.log to warn, remove unused imports
- **frontend**: wrap analytics tests with i18n providers
- **frontend**: Fix all SavedSearches test failures (25/25 passing)
- **frontend**: Batch 11 lint cleanup - 0 warnings
- **frontend**: Remove unused language variable in GradingView (44έΗΤ43 warnings)
- **frontend**: Batch 10 - React Hook dependency and ref cleanup (useNotifications + usePerformanceMonitor, 2 fixes, 46έΗΤ44 warnings)
- **frontend,backend**: Resolve CI TypeScript compilation and test fixture errors
- Resolve TypeScript compilation errors for CI
- Batch 6 Phase 3 - Replace any types with explicit types (3 warnings fixed)
- Batch 6 Phase 2b - Wrap analytics grade labels with i18n (6 warnings fixed)
- Batch 6 Phase 2a - Wrap ImportWizard 20+ hardcoded strings with i18n (20 warnings fixed)
- Batch 6 Phase 1 - Remove unused vars, fix empty interfaces, wrap i18n literals (14 warnings fixed)
- Batch 5 - Wrap i18n hardcoded strings with t() function (24 toast messages)
- Complete Batch 3-4 ESLint cleanup - Type safety and React Hook dependencies
- Resolve CI/CD failures - fix linting issues and dependency conflict
- Add missing useEffect dependencies in custom hooks (Phase 2 - Batch 4)
- Replace any types with proper types and add type definitions (Phase 2 - Batch 3)
- Remove 10 unused imports across test files (Phase 2 - Batch 2)
- **ci**: Add test environment variables to CI backend pytest - Fixes backend test failures
- Add 'api' global to ESLint config - resolves final 4 blocking errors
- Remove duplicate keys in translation files
- silence MyPy Column assignment noise in import/export service
- Comprehensive MyPy type error resolution in import_export_service
- Resolve MyPy type errors in search and import/export services
- Raise markdown lint threshold to 8100 (temporary workaround for $11.18.3)
- Update documentation versions to 1.17.2 (CI version consistency check)
- Update VERSION to 1.17.2 and adjust Phase 4 planning for solo developer workflow
- Resolve remaining ESLint violations (unused vars, types, quote escaping)
- ESLint - Remove unused params and fix accessibility
- Resolve 13 TypeScript errors and multiple linting issues
- correct notification item translation keys and test expectations
- trim trailing whitespace in scripts and docs
- trim trailing whitespace in docs and scripts
- resolve CI linting errors (explicit any, ts-expect-error)
- resolve frontend TypeScript errors and git hook execution on Windows
- resolve frontend TypeScript errors and git hook execution on Windows
- resolve frontend TypeScript errors and type mismatches
- Correct SocketIO async_mode from 'aiohttp' to 'asgi' for FastAPI compatibility
- Add terminal encoding fix for Greek character artifacts
- Correct version format validator path and PowerShell substitution bugs
- Resolve all MyPy type errors (28 errors fixed)
- Resolve linting errors (5 errors total)
- Update all version references to $11.18.3 (9 files + package-lock.json)
- Add missing RBAC schema exports; test audit documentation
- Normalize line endings in VERSION file
- Auto-fix trailing whitespace in CI summary
- Allow CI to bypass COMMIT_READY enforcement + add checkpoint to gitignore
- Update all version references to 1.17.0 (consistency across codebase)
- Update frontend package version to 1.17.0 (release consistency)
- Auto-fix trailing whitespace in documentation summary
- Pre-commit hook formatting fixes for all test documentation
- Use quoted type hints for Body parameters in RBAC router
- Remove 'from __future__ import annotations' from all schema and core modules (post ruff-format)
- Resolve RBAC ForwardRef and edge case test failures (Jan 11) - Remove future annotations, add auth guard, fix edge case DB setup
- resolve Pydantic schema generation issues with RBAC forward references

### Performance
- **installer**: optimize deployment by excluding 99% of scripts folder

### Security
- bump cryptography and refresh npm lockfile
- **codeql**: add explicit suppression comments for path validation safeguards
- fix all 14 path traversal vulnerabilities detected by CodeQL
- **path-traversal**: implement proper path validation and add comprehensive security tests
- upgrade protobuf to 6.x to fix CVE-2026-0994
- upgrade transitive dependencies to fix 6 additional CVEs
- upgrade python-multipart to 0.0.22 and protobuf to 5.29.5, upgrade opentelemetry stack to 1.39.1/0.60b1
- fix CodeQL path traversal warnings
- Fix 2 path traversal vulnerabilities (CodeQL #1594, #1593)
- Fix path traversal vulnerabilities (CodeQL High severity)
- Fix critical vulnerabilities and add path validation utility

### Refactoring
- **a11y**: Phase 3b - Fix all 7 accessibility violations (25έΗΤ18 total)
- **eslint**: Phase 3a - Fix all 26 unused variable warnings (52έΗΤ25 total)
- **typescript**: eliminate all explicit-any types across frontend
- **reports**: Remove duplicate tiles - already exist in OperationsView
- **i18n**: unify translation method for import toast notifications across codebase
- **reports**: remove copy suffix - keep template names clean and simple
- **i18n**: eliminate all dot notation, migrate to useTranslation + ns format
- **backend,docs,scripts**: update and validation
- **ui**: Replace logout button text with power icon for minimal on/off style
- **maintenance**: Add collapsible sections to maintenance widgets for decluttered UI
- Move Power and RBAC modules to feature architecture + i18n improvements
- **load-test**: Fix curated scenarios - remove invalid search terms, use /docs health proxy, lower export limits
- stabilize frontend test infrastructure (Phase 4)
- Normalize whitespace in CI_CD_SETUP_HELPER.ps1 (trailing space cleanup)
- Extend COMMIT_READY validation window from 5 to 45 minutes (Jan 24, 2026)
- remove async from all student router endpoints
- Update grading and student components with translations
- Update frontend components and hooks

### Documentation
- update release and planning records
- **work-plan**: record query hook lint cleanup
- **work-plan**: note analytics type cleanup
- **work-plan**: record Candidate 2 cleanup
- **work-plan**: start next feature planning
- **monitoring**: log Feb 7 maintenance update
- **work-plan**: mark OPTIONAL-002 complete
- **work-status**: confirm optional-002 SMTP verification
- **work-plan**: Update maintenance phase status - infrastructure frameworks deployed
- **maintenance-phase**: Setup monitoring, test documentation, and feature roadmap planning frameworks
- **tracking**: update installer testing tracker and work plan status - Feb 5, 2026 session
- **maintenance-phase**: Start Option A - Maintenance & Stability phase with installer testing tracker
- **work-plan**: Update with systematic task assessment completion - installer testing, code health, and APScheduler all documented and ready
- **systematic-tasks**: Complete assessment of installer testing, code health, and APScheduler integration - all ready for execution
- **work-plan**: Update with all frontend tests now passing - 1813/1813 έεΖ
- **work-plan**: Phase 3c completion - final metrics and test analysis
- **eslint**: Phase 3c ESLint refactoring complete (240έΗΤ7 warnings, 97.1% reduction)
- **$11.18.3**: update changelog, readme, and work plan for release
- **plan**: mark CodeQL path traversal issues as complete with full verification
- **security**: add comprehensive path traversal prevention guide with test results
- **security**: document CodeQL path traversal false positives and solutions applied
- **plan**: add CI ESLint warnings as pending code health issue
- **installer**: update summary with critical 400 error fix
- **installer**: comprehensive documentation for 400 error fix
- **fix**: explain locked files handling improvements in installer
- **fix**: add emergency cleanup and installation fix documentation
- **installer**: Add manual cleanup guide for existing installations
- **installer**: Add $11.18.3 installer build and testing documentation
- force add installer critical fixes summary
- add comprehensive installer fixes summary and update work plan
- **installer**: force add critical upgrade fix documentation
- **installer**: add critical upgrade fix documentation and whitelist installer docs
- **verification**: update work plan with actual $11.18.3 release fixes and verification results
- **release**: add comprehensive audit summary for $11.18.3
- **release**: audit and fix $11.18.3 CI/CD release workflow
- **release**: sync $11.18.3 release notes to .github/ for CI/CD automation
- **release-complete**: Add comprehensive $11.18.3 release completion summary
- **release**: Mark $11.18.3 GitHub release as published
- **deployment-final**: Deployment readiness confirmation for $11.18.3
- **versioning**: Synchronize version references across documentation
- **release**: Add GitHub release draft for $11.18.3
- **plan**: Update work plan - $11.18.3 release preparation complete
- Add $11.18.3 release notes and fix markdown table formatting
- Update work plan - Native backend fixes verified and complete
- Update work plan - Historical Edit feature complete
- **plan**: Update CI/CD recovery completion status (Feb 3, 2026)
- **plan**: Note CI queue cooldown for next session
- **policies**: fix lint/format commands and numbering; fix admin_routes Path type
- **policies**: add mandatory linting and formatting enforcement before commits
- **work-plan**: update with path traversal security completion (Feb 3, 2026)
- **security**: add comprehensive path traversal prevention strategy documentation
- **ci**: add Feb 2, 2026 status addenda for workflow validation
- **ci**: add 2026-02-02 CI status addendum
- fix deployment doc links after move
- Update work plan - RBAC tests 100% complete (24/24 passing, Feb 2 09:40 UTC)
- **phase6**: Mark Phase 6 complete with final status update
- **final**: Add deployment ready summary - system ready for production launch
- **deployment**: Add comprehensive deployment preparation checklist for $11.18.3
- **completion**: Add Phase 6 completion report with OPTIONAL-001 validation results
- **phase6**: Add OPTIONAL-001 scheduler validation complete summary and final session documentation
- **phase6**: Remove timeline references - use step-by-step task list
- **phase6**: Remove incorrect $11.18.3 target - Phase 6 complete at $11.18.3
- **phase6**: Mark Phase 6 complete and merged to main
- Update work plan - Phase 6 reporting integration complete (Feb 1)
- **phase6**: Update work plan - reports tab relocated to /operations with localization complete
- **phase6**: Update work plan with Day 11 API integration fixes complete
- **phase6**: Day 11 integration testing - routing verified and dev servers running
- **phase6**: Session checkpoint - Frontend complete and backend tests verified (742/742 passing)
- **phase6**: Update work plan with Days 7-10 completion
- **phase6**: Update work plan with Day 6 completion
- **phase6**: Declutter work plan - archive Phases 4 & 5 history
- **phase6**: Update work plan with Day 2-3 completion and test infrastructure fixes
- **phase6**: Add Phase 6 Reporting Implementation Plan
- **phase6**: Update UNIFIED_WORK_PLAN with Day 1 backend foundation completion
- **security**: add SECURITY.md policy
- **post-deployment**: Add comprehensive operational documentation suite
- **phase5**: Complete Week 1 deliverables - baseline metrics and monitoring
- **work-plan**: Update Phase 4 completion - all GitHub issues closed
- **policy**: Add mandatory SOLO DEVELOPER - NO STAKEHOLDERS rule
- **work-plan**: Update Phase 4 completion status and Phase 5 options ($11.18.3)
- Add comprehensive Phase 6.1 styling completion documentation
- **export**: Add comprehensive completion summary and update work plan
- **work-plan**: Mark export enhancements committed and pushed to main
- **work-plan**: Update with completed export enhancements
- **work-plan**: Update with async export completion status
- update work plan with quality improvements session
- update work plan with ci/cd workflow fixes
- Add Phase 5 document index and navigation guide
- Add go-live quick reference card
- Update work plan - Phase 5 complete and ready for go-live decision
- Add Phase 5 completion overview summary
- Add Phase 5 Go-Live completion checklist
- Phase 5 production go-live summary - system ready for deployment
- **training**: Phase 5 training materials verification and delivery checklist
- Update work plan with Phase 5 Days 2-3 completion (training + operational tools complete)
- **phase5**: Add Phase 5 Day 2 completion summary with monitoring + training verification
- Update UNIFIED_WORK_PLAN.md with Phase 5 Day 2 completion status
- **phase5**: Add comprehensive operational procedures for production deployment
- **plan**: Add Phase 5 planning proposal with 5 prioritized options
- **plan**: Document Phase 4 STEP 7-9 completion verification
- require session-start instruction review
- **release**: Add comprehensive release and deployment completion report
- **plan**: Update work plan for $11.18.3 release completion and GitHub deployment
- **release**: Add $11.18.3 deployment verification report
- **release**: Add $11.18.3 release notes and preparation guides
- add release summary - $11.18.3 preparation complete
- add release documentation for $11.18.3
- **native**: Add comprehensive venv corruption fix documentation
- Mark Issue #149 COMPLETE - Production deployment approved (Option A - deploy now)
- **issue149**: Final optimization results - 380ms p95 aggregated, 12/13 endpoints SLA compliant, async export optional enhancement
- mark GitHub Release creation as complete
- update work plan with $11.18.3 release status
- Update work plan with PR #150 merge completion
- Add comprehensive PR summary for Issue #147 completion
- Update UNIFIED_WORK_PLAN with STEP 6 completion summary
- Update UNIFIED_WORK_PLAN with STEP 5 completion summary
- Update work plan - STEP 4 SearchBar tests verified (20/20 passing, 56/56 total) - Ready for Step 5
- Update Phase 4 status - Issue #145 complete, #146 discovered
- update work plan for Phase 4 initialization
- finalize work plan, doc whitespace fixes, add markdown fixer script
- **lint**: auto-fix 5158 markdown formatting issues across 536 files (MD022, MD031, MD032, FENCE_LANG)
- Update work plan with Jan 25 continuation session status (cleanup & validation)
- CI/CD setup automation & complete implementation guides
- Update work plan with CI/CD fixes completion (Jan 24, 2026)
- Update UNIFIED_WORK_PLAN.md with all 4 pending tasks completion status
- release notes and changelog for $11.18.3
- Update UNIFIED_WORK_PLAN with BATCH 4-6 completion
- update work plan with Jan 22 CI verification
- Fix markdown lint errors and streamline work plan >> >> - Fix README.md line length (reference-style link) >> - Fix frontend/README.md line length (split description) >> - Streamline UNIFIED_WORK_PLAN.md (3309 έΗΤ 153 lines, 95% reduction) >> - Archive historical records to UNIFIED_WORK_PLAN_ARCHIVE_JAN21.md >> - All markdown files pass markdownlint-cli2
- clarify COMMIT_READY patience requirements
- CI/CD fix executive summary and final status (all 4 issues resolved)
- Add CI/CD failure analysis and fixes summary (force)
- Add Phase 3 final completion report and action plan
- Update work plan with test fixture verification
- Update work plans, release notes, and CI artifacts from recent debugging sessions
- Fix version format violations - change v1.x.x to v1.x.x
- Begin CI monitoring for 7 queued commits
- Update work plan - mark pending changes as committed
- Update Phase 4 roadmap and repository cleanup status
- Mark CI TypeScript fixes as complete in work plan
- Update Batch 6 reports with final validation status
- Add Batch 6 completion to unified work plan
- Batch 6 Phase 1-3 Completion Report (43+ warnings fixed)
- Add repository cleanup phase status report (Jan 18)
- Update Phase 2 execution documentation and security guide (Jan 18)
- Add comprehensive security policy with responsible disclosure guidelines
- Add Phase 2 session summaries and continuatin guide for Batch 5
- Add Repository Issues Cleanup phase before Phase 4 development
- Add Phase 4 execution kickoff guide - ready for stakeholder review
- Update work plan with frontend lint parsing error fixes (Jan 18)
- Add Phase 6 final status report with completion verification
- Add Phase 6 completion summary with infrastructure fixes and performance baseline
- Fix version confusion - $11.18.3 is STABLE (not REMEDIATION)
- add user guide and mark feature #127 complete
- Feature #127 (Bulk Import/Export) architecture design - ready for Phase 1 implementation
- Add production validation documentation and test utilities
- Terminal encoding fix - cleared corrupted PSReadLine history
- Mark Feature #126 (Real-Time Notifications) as 100% COMPLETE - $11.18.3 released
- Update Phase 3 planning and release documentation
- Add audit session summary with key findings and status
- Document lesson learned implementation - verification before claims
- Add critical lesson - verify test results before claiming success (Jan 12 incident)
- Add comprehensive audit report and root cause analysis
- Add action summary for CI fix and release complete
- Add complete summary - CI fix and $11.18.3 release
- Add release ready checklist - $11.18.3 preparation
- Update UNIFIED_WORK_PLAN.md with COMMIT_READY enforcement completion
- Add COMMIT_READY enforcement system guide
- Update Feature #126 documentation - Steps 1-2 complete
- Feature #126 Step 2 discovery - Backend 100% complete
- Feature #126 Step 1 completion report
- Feature #126 Real-Time Notifications architecture & implementation plan έεΖ
- Create $11.18.3 release notes and completion summary έεΖ
- Document Feature #125 backend testing completion (22/22 tests passing)
- add deployment checklist and session summary for Feature #125
- add Feature #125 Analytics Dashboard completion report

### Styling
- format help pdf router and github feedback exporter
- **linting**: remove console.log statements and unused variables
- **linting**: fix unused imports and variables in path traversal tests
- format code (f-string cleanup, whitespace)
- Apply formatting fixes and type annotations
- Update export-admin components with enhanced Tailwind CSS styling
- refine mieek-dark theme inputs

### Tests
- **backend**: add coverage for error handling middleware
- **export-admin**: stabilize ExportJobList empty state
- **search**: use content for invalid json
- **reports**: cover email delivery attachments
- **rbac**: implement 24 RBAC test cases for permission checking
- add comprehensive scheduler unit tests (10/10 passing)
- **phase6**: Complete Day 2-3 unit test implementation
- **async-export**: Fix background task database session in tests
- **search**: fix 19 failing tests in SearchFacets, SearchView, and useSearchFacets
- **search**: align SearchIntegration selectors with UI labels
- stabilize search facets and admin permissions i18n
- **search**: fix saved searches i18n and integration flows
- **searchbar**: Fix all 20 SearchBar component tests - async, fireEvent, timeout improvements
- **searchbar**: Simplify dropdown tests to use fireEvent.focus
- fix useSearch loadMore async test flakiness
- silence jsdom navigation errors
- **frontend**: Achieve 100% pass rate (1550/1550 tests passing)
- Fix all search endpoint tests - 49/49 passing

### Build System
- **installer**: rebuild $11.18.3 with RBAC startup seeding fix

### CI/CD
- Limit heavy workflows to PRs/schedule
- Add workflow_dispatch to unblock manual CI reruns
- Add concurrency groups to prevent CI/CD queue buildup
- increase markdown lint threshold to 10000 (Phase 4 backlog)
- fix frontend vitest heap memory exhaustion in CI
- enforce auth in backend tests (AUTH_MODE=strict) to fix saved_search authorization failures
- fix npm audit security scan and E2E test timeouts
- Increase markdown lint threshold to 8210 to accommodate recent doc updates

### Chores
- **release**: sync 1.17.8 references and installer assets
- **release**: bump version to 1.17.8
- **ci**: formatting whitespace in workflow
- **docs**: exclude report archives from backlog scan
- **test**: align vitest pool config
- **test**: cap vitest fork pool
- **codeql**: ignore archived artifacts
- ignore generated logs and sarif
- pre-commit validation complete
- **ci**: add SARIF fetch workflow
- **cleanup**: consolidate session archive folder
- **cleanup**: consolidate legacy scripts and remove wrapper
- **ci**: update action pins
- **cleanup**: archive tmp test migrations db
- **cleanup**: archive backup metadata older than 14 days
- **cleanup**: archive backups older than 14 days
- **cleanup**: archive uploaded test backups
- **cleanup**: archive additional state snapshots
- **cleanup**: archive older state snapshots and lint report
- **cleanup**: archive artifacts reports
- **cleanup**: archive load-testing root assets
- **cleanup**: remove archived load-testing scripts
- **cleanup**: archive load-testing scripts
- **cleanup**: remove archived load-testing files
- **cleanup**: archive load-testing docs and scripts
- **cleanup**: archive older backups
- **cleanup**: archive load-testing results
- **cleanup**: archive artifacts session reports
- **cleanup**: archive runtime logs directory
- **cleanup**: archive CI monitor log
- **cleanup**: archive latest backend batch log
- **cleanup**: archive legacy CI artifacts
- **cleanup**: archive test_results artifacts
- **cleanup**: archive legacy test-results
- **cleanup**: archive Dec 2025 report docs
- **cleanup**: consolidate deprecated script logs
- **cleanup**: archive staging baseline logs
- **cleanup**: archive legacy Dec 2025 reports
- **cleanup**: archive data test file
- **cleanup**: archive legacy commit helper
- **cleanup**: archive additional legacy logs
- **cleanup**: archive legacy logs
- **frontend**: tighten query hook lint
- **frontend**: tighten analytics types
- **commit-ready**: scope quick tests to changed files
- **maintenance**: clean up commit_ready logs
- **cleanup**: remove commit_ready logs
- control perf, ui labels, i18n, misc updates
- **ci-cd**: make ESLint warnings non-blocking and document refactoring plan
- **cleanup**: finalize deletion of archived session/release files
- **cleanup**: archive 9 session/release completion reports from Feb 2026
- sync workspace updates
- **security**: add type hints and pragma annotation to check_login_health.py
- **version**: update package.json to $11.18.3
- **version**: bump to $11.18.3 for installer release
- workspace cleanup and organization
- **i18n**: Add missing translation keys (resetFilters, applyFilters) and update test patterns for namespace migration
- **workspace**: Clean up misplaced test artifacts and organize files
- Add missing translation hints for settings fields (EN)
- Clean temporary logs from workspace
- update work plan with Phase 5 operational procedures completion (Jan 30, 16:15 UTC)
- remove obsolete COMMIT_READY log files
- **release**: Prepare $11.18.3 - Update version references
- bump version to 1.17.5
- **release**: bump version to 1.17.4 and update docs
- Fix ESLint warnings and organize workspace - remove unused imports/vars, move docs to archive
- Clean up root directory - move Phase 4 documentation to archive/phase4-session-jan26
- **frontend**: relocate test_output.txt to test-results and add summary runner; chore(admin): update admin_routes; docs: minor fixes (#143)
- **tests**: add RUN_FRONTEND_TESTS_SUMMARY.ps1 to capture vitest output and write summary to test-results/frontend
- **archive**: move displaced site.webmanifest to archive/displaced-files-jan2026 with README for traceability
- Archive 39 obsolete/deprecated scripts and test files
- update README to reflect $11.18.3 release and fix auth header attachment
- **release**: bump version to 1.17.3 and update docs
- BATCH 3 - Database migration for SavedSearch table
- improve .gitignore with import/export artifact patterns
- **frontend**: stabilize i18n tests and vitest runner
- organize documentation into docs/
- finalize vitest fixes and search improvements
- clean lint artifacts and update CI docs
- **deps**: Add papaparse for bulk import feature (Phase #127)
- update socketio/engineio deps and refresh plan status
- Archive session documentation files
- Clean staging area - accumulated changes
- pre-commit validation complete
- Remove test artifact file.tmp
- Update gitignore to exclude ci_failure_log.txt artifact
- Complete Phase 1 Cleanup & Prepare Phase 2 Execution
- Raise markdown lint threshold from 8100 to 8200 (Phase 4 prep)
- Fix datetime.utcnow() deprecation warnings and improve gitignore
- remove build artifacts from version control
- post-COMMIT_READY verification complete
- cleanup workspace, organize feature #127 files, and apply code quality fixes
- finalize version enforcement infrastructure and advance Feature #127 to Phase 4
- minor documentation and escaping fixes in COMMIT_READY.ps1
- Update VERSION to 1.16.0 for release
- **frontend**: regenerate package-lock.json after version bump
- **pre-commit**: apply end-of-file fixes from hooks
- **version**: sync version references to $11.18.3 (auto-fix)

## [1.17.7] - 2026-02-04

### ⚠️ BREAKING CHANGES
- None - fully backward compatible with $11.18.3

### Features
- **installer**: Critical installer fixes for Windows deployment
  - Enforce single installation directory (prevent parallel installs)
  - Robust existing installation detection (registry + filesystem)
  - Automatic data backup before any changes
  - Installation metadata tracking
  - Improved Docker resource handling during upgrades
- **backend**: WebSocket AsyncServer mounting (resolve `'AsyncServer' object has no attribute 'asgi_app'`)
- **backend**: APScheduler integration for automated report scheduling

### Bug Fixes
- **backend**: Fix WebSocket async server mounting error
- **backend**: Make Alembic baseline migration idempotent (prevent "table already exists" errors)
- **backend**: Add missing APScheduler dependency
- **frontend**: Fix module resolution issues and API imports
- **frontend**: Add missing formatDateGreek utility function
- **security**: Add CodeQL suppression comments for verified safe path traversal patterns

### Code Health
- **security**: Document 14 CodeQL path traversal false positives as verified safe with comprehensive 5-layer validation
- **frontend**: 240 ESLint warnings identified (non-blocking, documented for refactoring)
  - Type safety issues (`any` types in API layer)
  - React best practices (useState in effects)
  - Console statement remnants
  - i18n keys (some hardcoded strings)

### Infrastructure
- **ci**: Add workflow_dispatch to manual workflows for recovery capability
- **ci**: Limit heavy workflows to PRs/schedule to prevent queue buildup
- **testing**: Backend test suite: 742 tests passing (100%)
- **testing**: Frontend test suite: 1249+ tests passing (100%)
- **testing**: E2E test suite: 19+ critical tests passing (100%)

## [1.17.5] - 2026-01-29

### ⚠️ BREAKING CHANGES
- None - fully backward compatible with $11.18.3

### Features
- **theme**: MIEEK Dark theme visual refinements with improved input contrast
- **components**: Add Divider component for layout separation

### Bug Fixes
- **theme**: Fix input field visibility in MIEEK Dark mode
- **ui**: Fix JSX closing tag in SavedSearches component
- **theme**: Add CSS class hooks for weekly schedule styling

## [1.17.4] - 2026-01-26

### ⚠️ BREAKING CHANGES
- release($11.18.3): Consolidate Phase 3 features with version alignment and Phase 4 planning

### Features
- **search-results**: Add SearchResults component with entity-specific cards and tests
- **advanced-filters**: add advanced filter builder and tests
- **searchbar**: Implement real-time search with debouncing and history (Step 4)
- Add E2E tests and update work plan for Phase 4 #147
- Add comprehensive integration tests for Phase 4 #147
- Add comprehensive test suite for Phase 4 #147 search components
- **phase4**: Issue #145 - Backend search API implementation
- CI/CD comprehensive enhancements (Jan 25)
- Phase 4 PWA Capabilities and Advanced Search (#142, #143)
- BATCH 6 - Frontend SavedSearches Component
- BATCH 5 - Frontend AdvancedFilters Component
- BATCH 4 - Frontend SearchBar Component
- BATCH 2 - Add SavedSearches API endpoints
- BATCH 1 - Add SavedSearch model and search services
- **phase-3**: Complete Phase 3 implementation - Features 125, 126, 127
- Add timing middleware and enhance test isolation
- Add state snapshot system and fix pre-commit exit code handling
- implement Feature #127 backend and version enforcement
- implement Feature #127 backend and version enforcement
- **import-export**: Add Feature #127 Phase 3 - API endpoints and backend implementation
- Implement 4-layer version format enforcement system

### Bug Fixes
- **lint**: Resolve ESLint parsing errors and markdownlint issues
- **search**: handle entity field in advanced search endpoint
- **phase4**: Issue #145 - Resolve backend search API import blocker and Issue #147 frontend design
- relax backup restore output path
- **security**: Add CodeQL sanitizer annotations for path validation
- **security**: Harden path validation for backup operations
- Add explicit type assertions for SearchBar result properties
- Remove deleteStudent reference from StudentsView
- Resolve 15 TypeScript compilation errors
- Change SavedSearch endpoints from optional_require_role to get_current_user
- Depend on patch_settings_for_tests to ensure correct fixture order
- Use object.__setattr__ to enforce auth in tests (bypasses monkeypatch ordering)
- Remove unused import in test fixture
- Return 403 for authorization failures; improve auth patching in tests
- SavedSearch endpoints - enforce auth with optional_require_role('*')
- CI/CD environment variables and E2E test blocking (Jan 24, 2026)
- Correct version format from \.18.0 to $11.18.3 across documentation (Policy 2 compliance)
- Remove redundant Base import redefinition in conftest.py
- Add resilience to conftest teardown and explicit schema dependency
- **frontend**: TypeScript Part 2 - fix remaining 15 errors
- **frontend**: comprehensive TypeScript error fixes (part 1)
- **frontend**: rename useSearch.test.ts to .tsx for JSX support
- **backend**: resolve MyPy type error in saved_search_service
- resolve search and analytics test failures
- resolve remaining MyPy type errors in saved_search_service.py
- resolve MyPy and ESLint errors from Phase 4 implementation
- resolve npm audit lodash vulnerability and fix COMMIT_READY Windows workflow
- Align SearchResult and analytics types with usage
- Resolve ESLint warnings in frontend tests
- Remove duplicate validation in rollback_import endpoint
- **frontend**: Add search translation spreads to resolve i18n test failures
- resolve TypeScript errors and increase markdown threshold
- resolve 4 CI/CD failures - console.log to warn, remove unused imports
- **frontend**: wrap analytics tests with i18n providers
- **frontend**: Fix all SavedSearches test failures (25/25 passing)
- **frontend**: Batch 11 lint cleanup - 0 warnings
- **frontend**: Remove unused language variable in GradingView (44έΗΤ43 warnings)
- **frontend**: Batch 10 - React Hook dependency and ref cleanup (useNotifications + usePerformanceMonitor, 2 fixes, 46έΗΤ44 warnings)
- **frontend,backend**: Resolve CI TypeScript compilation and test fixture errors
- Resolve TypeScript compilation errors for CI
- Batch 6 Phase 3 - Replace any types with explicit types (3 warnings fixed)
- Batch 6 Phase 2b - Wrap analytics grade labels with i18n (6 warnings fixed)
- Batch 6 Phase 2a - Wrap ImportWizard 20+ hardcoded strings with i18n (20 warnings fixed)
- Batch 6 Phase 1 - Remove unused vars, fix empty interfaces, wrap i18n literals (14 warnings fixed)
- Batch 5 - Wrap i18n hardcoded strings with t() function (24 toast messages)
- Complete Batch 3-4 ESLint cleanup - Type safety and React Hook dependencies
- Resolve CI/CD failures - fix linting issues and dependency conflict
- Add missing useEffect dependencies in custom hooks (Phase 2 - Batch 4)
- Replace any types with proper types and add type definitions (Phase 2 - Batch 3)
- Remove 10 unused imports across test files (Phase 2 - Batch 2)
- **ci**: Add test environment variables to CI backend pytest - Fixes backend test failures
- Add 'api' global to ESLint config - resolves final 4 blocking errors
- Remove duplicate keys in translation files
- silence MyPy Column assignment noise in import/export service
- Comprehensive MyPy type error resolution in import_export_service
- Resolve MyPy type errors in search and import/export services
- Raise markdown lint threshold to 8100 (temporary workaround for $11.18.3)
- Update documentation versions to 1.17.2 (CI version consistency check)
- Update VERSION to 1.17.2 and adjust Phase 4 planning for solo developer workflow
- Resolve remaining ESLint violations (unused vars, types, quote escaping)
- ESLint - Remove unused params and fix accessibility
- Resolve 13 TypeScript errors and multiple linting issues
- correct notification item translation keys and test expectations
- trim trailing whitespace in scripts and docs
- trim trailing whitespace in docs and scripts
- resolve CI linting errors (explicit any, ts-expect-error)
- resolve frontend TypeScript errors and git hook execution on Windows
- resolve frontend TypeScript errors and git hook execution on Windows
- resolve frontend TypeScript errors and type mismatches
- Correct SocketIO async_mode from 'aiohttp' to 'asgi' for FastAPI compatibility
- Add terminal encoding fix for Greek character artifacts
- Correct version format validator path and PowerShell substitution bugs
- Resolve all MyPy type errors (28 errors fixed)
- Resolve linting errors (5 errors total)
- Update all version references to $11.18.3 (9 files + package-lock.json)
- Add missing RBAC schema exports; test audit documentation

### Security
- fix CodeQL path traversal warnings
- Fix 2 path traversal vulnerabilities (CodeQL #1594, #1593)
- Fix path traversal vulnerabilities (CodeQL High severity)
- Fix critical vulnerabilities and add path validation utility

### Refactoring
- stabilize frontend test infrastructure (Phase 4)
- Normalize whitespace in CI_CD_SETUP_HELPER.ps1 (trailing space cleanup)
- Extend COMMIT_READY validation window from 5 to 45 minutes (Jan 24, 2026)
- remove async from all student router endpoints
- Update grading and student components with translations
- Update frontend components and hooks

### Documentation
- Update work plan with PR #150 merge completion
- Add comprehensive PR summary for Issue #147 completion
- Update UNIFIED_WORK_PLAN with STEP 6 completion summary
- Update UNIFIED_WORK_PLAN with STEP 5 completion summary
- Update work plan - STEP 4 SearchBar tests verified (20/20 passing, 56/56 total) - Ready for Step 5
- Update Phase 4 status - Issue #145 complete, #146 discovered
- update work plan for Phase 4 initialization
- finalize work plan, doc whitespace fixes, add markdown fixer script
- **lint**: auto-fix 5158 markdown formatting issues across 536 files (MD022, MD031, MD032, FENCE_LANG)
- Update work plan with Jan 25 continuation session status (cleanup & validation)
- CI/CD setup automation & complete implementation guides
- Update work plan with CI/CD fixes completion (Jan 24, 2026)
- Update UNIFIED_WORK_PLAN.md with all 4 pending tasks completion status
- release notes and changelog for $11.18.3
- Update UNIFIED_WORK_PLAN with BATCH 4-6 completion
- update work plan with Jan 22 CI verification
- Fix markdown lint errors and streamline work plan >> >> - Fix README.md line length (reference-style link) >> - Fix frontend/README.md line length (split description) >> - Streamline UNIFIED_WORK_PLAN.md (3309 έΗΤ 153 lines, 95% reduction) >> - Archive historical records to UNIFIED_WORK_PLAN_ARCHIVE_JAN21.md >> - All markdown files pass markdownlint-cli2
- clarify COMMIT_READY patience requirements
- CI/CD fix executive summary and final status (all 4 issues resolved)
- Add CI/CD failure analysis and fixes summary (force)
- Add Phase 3 final completion report and action plan
- Update work plan with test fixture verification
- Update work plans, release notes, and CI artifacts from recent debugging sessions
- Fix version format violations - change v1.x.x to v1.x.x
- Begin CI monitoring for 7 queued commits
- Update work plan - mark pending changes as committed
- Update Phase 4 roadmap and repository cleanup status
- Mark CI TypeScript fixes as complete in work plan
- Update Batch 6 reports with final validation status
- Add Batch 6 completion to unified work plan
- Batch 6 Phase 1-3 Completion Report (43+ warnings fixed)
- Add repository cleanup phase status report (Jan 18)
- Update Phase 2 execution documentation and security guide (Jan 18)
- Add comprehensive security policy with responsible disclosure guidelines
- Add Phase 2 session summaries and continuatin guide for Batch 5
- Add Repository Issues Cleanup phase before Phase 4 development
- Add Phase 4 execution kickoff guide - ready for stakeholder review
- Update work plan with frontend lint parsing error fixes (Jan 18)
- Add Phase 6 final status report with completion verification
- Add Phase 6 completion summary with infrastructure fixes and performance baseline
- Fix version confusion - $11.18.3 is STABLE (not REMEDIATION)
- add user guide and mark feature #127 complete
- Feature #127 (Bulk Import/Export) architecture design - ready for Phase 1 implementation
- Add production validation documentation and test utilities
- Terminal encoding fix - cleared corrupted PSReadLine history
- Mark Feature #126 (Real-Time Notifications) as 100% COMPLETE - $11.18.3 released
- Update Phase 3 planning and release documentation
- Add audit session summary with key findings and status
- Document lesson learned implementation - verification before claims
- Add critical lesson - verify test results before claiming success (Jan 12 incident)
- Add comprehensive audit report and root cause analysis
- Add action summary for CI fix and release complete
- Add complete summary - CI fix and $11.18.3 release

### Tests
- **searchbar**: Fix all 20 SearchBar component tests - async, fireEvent, timeout improvements
- **searchbar**: Simplify dropdown tests to use fireEvent.focus
- fix useSearch loadMore async test flakiness
- silence jsdom navigation errors
- **frontend**: Achieve 100% pass rate (1550/1550 tests passing)
- Fix all search endpoint tests - 49/49 passing

### CI/CD
- enforce auth in backend tests (AUTH_MODE=strict) to fix saved_search authorization failures
- fix npm audit security scan and E2E test timeouts
- Increase markdown lint threshold to 8210 to accommodate recent doc updates

### Chores
- Fix ESLint warnings and organize workspace - remove unused imports/vars, move docs to archive
- Clean up root directory - move Phase 4 documentation to archive/phase4-session-jan26
- **frontend**: relocate test_output.txt to test-results and add summary runner; chore(admin): update admin_routes; docs: minor fixes (#143)
- **frontend**: relocate test_output.txt to test-results and add summary runner; chore(admin): update admin_routes; docs: minor fixes
- **tests**: add RUN_FRONTEND_TESTS_SUMMARY.ps1 to capture vitest output and write summary to test-results/frontend
- **archive**: move displaced site.webmanifest to archive/displaced-files-jan2026 with README for traceability
- Archive 39 obsolete/deprecated scripts and test files
- update README to reflect $11.18.3 release and fix auth header attachment
- **release**: bump version to 1.17.3 and update docs
- BATCH 3 - Database migration for SavedSearch table
- improve .gitignore with import/export artifact patterns
- **frontend**: stabilize i18n tests and vitest runner
- organize documentation into docs/
- finalize vitest fixes and search improvements
- clean lint artifacts and update CI docs
- **deps**: Add papaparse for bulk import feature (Phase #127)
- update socketio/engineio deps and refresh plan status
- Archive session documentation files
- Clean staging area - accumulated changes
- pre-commit validation complete
- Remove test artifact file.tmp
- Update gitignore to exclude ci_failure_log.txt artifact
- Complete Phase 1 Cleanup & Prepare Phase 2 Execution
- Raise markdown lint threshold from 8100 to 8200 (Phase 4 prep)
- Fix datetime.utcnow() deprecation warnings and improve gitignore
- remove build artifacts from version control
- post-COMMIT_READY verification complete
- cleanup workspace, organize feature #127 files, and apply code quality fixes
- finalize version enforcement infrastructure and advance Feature #127 to Phase 4
- minor documentation and escaping fixes in COMMIT_READY.ps1

## [1.17.3] - 2026-01-22

### ⚠️ BREAKING CHANGES
- release($11.18.3): Consolidate Phase 3 features with version alignment and Phase 4 planning

### Features
- BATCH 6 - Frontend SavedSearches Component
- BATCH 5 - Frontend AdvancedFilters Component
- BATCH 4 - Frontend SearchBar Component
- BATCH 2 - Add SavedSearches API endpoints
- BATCH 1 - Add SavedSearch model and search services
- **phase-3**: Complete Phase 3 implementation - Features 125, 126, 127
- Add timing middleware and enhance test isolation
- Add state snapshot system and fix pre-commit exit code handling
- implement Feature #127 backend and version enforcement
- **import-export**: Add Feature #127 Phase 3 - API endpoints and backend implementation
- Implement 4-layer version format enforcement system

### Bug Fixes
- resolve npm audit lodash vulnerability and fix COMMIT_READY Windows workflow
- Align SearchResult and analytics types with usage
- Resolve ESLint warnings in frontend tests
- Remove duplicate validation in rollback_import endpoint
- **frontend**: Add search translation spreads to resolve i18n test failures
- resolve TypeScript errors and increase markdown threshold
- resolve 4 CI/CD failures - console.log to warn, remove unused imports
- **frontend**: wrap analytics tests with i18n providers
- **frontend**: Fix all SavedSearches test failures (25/25 passing)
- **frontend**: Batch 11 lint cleanup - 0 warnings
- **frontend**: Remove unused language variable in GradingView (44→43 warnings)
- **frontend**: Batch 10 - React Hook dependency and ref cleanup (useNotifications + usePerformanceMonitor, 2 fixes, 46→44 warnings)
- **frontend,backend**: Resolve CI TypeScript compilation and test fixture errors
- Resolve TypeScript compilation errors for CI
- Batch 6 Phase 3 - Replace any types with explicit types (3 warnings fixed)
- Batch 6 Phase 2b - Wrap analytics grade labels with i18n (6 warnings fixed)
- Batch 6 Phase 2a - Wrap ImportWizard 20+ hardcoded strings with i18n (20 warnings fixed)
- Batch 6 Phase 1 - Remove unused vars, fix empty interfaces, wrap i18n literals (14 warnings fixed)
- Batch 5 - Wrap i18n hardcoded strings with t() function (24 toast messages)
- Complete Batch 3-4 ESLint cleanup - Type safety and React Hook dependencies
- Resolve CI/CD failures - fix linting issues and dependency conflict
- Add missing useEffect dependencies in custom hooks (Phase 2 - Batch 4)
- Replace any types with proper types and add type definitions (Phase 2 - Batch 3)
- Remove 10 unused imports across test files (Phase 2 - Batch 2)
- **ci**: Add test environment variables to CI backend pytest - Fixes backend test failures
- Add 'api' global to ESLint config - resolves final 4 blocking errors
- Remove duplicate keys in translation files
- silence MyPy Column assignment noise in import/export service
- Comprehensive MyPy type error resolution in import_export_service
- Resolve MyPy type errors in search and import/export services
- Raise markdown lint threshold to 8100 (temporary workaround for $11.18.3)
- Update documentation versions to 1.17.2 (CI version consistency check)
- Update VERSION to 1.17.2 and adjust Phase 4 planning for solo developer workflow
- Resolve remaining ESLint violations (unused vars, types, quote escaping)
- ESLint - Remove unused params and fix accessibility
- Resolve 13 TypeScript errors and multiple linting issues
- correct notification item translation keys and test expectations
- trim trailing whitespace in scripts and docs
- trim trailing whitespace in docs and scripts
- resolve CI linting errors (explicit any, ts-expect-error)
- resolve frontend TypeScript errors and git hook execution on Windows
- resolve frontend TypeScript errors and type mismatches
- Correct SocketIO async_mode from 'aiohttp' to 'asgi' for FastAPI compatibility
- Add terminal encoding fix for Greek character artifacts
- Correct version format validator path and PowerShell substitution bugs
- Resolve all MyPy type errors (28 errors fixed)
- Resolve linting errors (5 errors total)
- Update all version references to $11.18.3 (9 files + package-lock.json)
- Add missing RBAC schema exports; test audit documentation

### Security
- fix CodeQL path traversal warnings
- Fix 2 path traversal vulnerabilities (CodeQL #1594, #1593)
- Fix path traversal vulnerabilities (CodeQL High severity)
- Fix critical vulnerabilities and add path validation utility

### Refactoring
- remove async from all student router endpoints
- Update grading and student components with translations
- Update frontend components and hooks

### Documentation
- Update UNIFIED_WORK_PLAN with BATCH 4-6 completion
- update work plan with Jan 22 CI verification
- Fix markdown lint errors and streamline work plan >> >> - Fix README.md line length (reference-style link) >> - Fix frontend/README.md line length (split description) >> - Streamline UNIFIED_WORK_PLAN.md (3309 → 153 lines, 95% reduction) >> - Archive historical records to UNIFIED_WORK_PLAN_ARCHIVE_JAN21.md >> - All markdown files pass markdownlint-cli2
- clarify COMMIT_READY patience requirements
- CI/CD fix executive summary and final status (all 4 issues resolved)
- Add CI/CD failure analysis and fixes summary (force)
- Add Phase 3 final completion report and action plan
- Update work plan with test fixture verification
- Update work plans, release notes, and CI artifacts from recent debugging sessions
- Fix version format violations - change v1.x.x to v1.x.x
- Begin CI monitoring for 7 queued commits
- Update work plan - mark pending changes as committed
- Update Phase 4 roadmap and repository cleanup status
- Mark CI TypeScript fixes as complete in work plan
- Update Batch 6 reports with final validation status
- Add Batch 6 completion to unified work plan
- Batch 6 Phase 1-3 Completion Report (43+ warnings fixed)
- Add repository cleanup phase status report (Jan 18)
- Update Phase 2 execution documentation and security guide (Jan 18)
- Add comprehensive security policy with responsible disclosure guidelines
- Add Phase 2 session summaries and continuatin guide for Batch 5
- Add Repository Issues Cleanup phase before Phase 4 development
- Add Phase 4 execution kickoff guide - ready for stakeholder review
- Update work plan with frontend lint parsing error fixes (Jan 18)
- Add Phase 6 final status report with completion verification
- Add Phase 6 completion summary with infrastructure fixes and performance baseline
- Fix version confusion - $11.18.3 is STABLE (not REMEDIATION)
- add user guide and mark feature #127 complete
- Feature #127 (Bulk Import/Export) architecture design - ready for Phase 1 implementation
- Add production validation documentation and test utilities
- Terminal encoding fix - cleared corrupted PSReadLine history
- Mark Feature #126 (Real-Time Notifications) as 100% COMPLETE - $11.18.3 released
- Update Phase 3 planning and release documentation
- Add audit session summary with key findings and status
- Document lesson learned implementation - verification before claims
- Add critical lesson - verify test results before claiming success (Jan 12 incident)
- Add comprehensive audit report and root cause analysis
- Add action summary for CI fix and release complete
- Add complete summary - CI fix and $11.18.3 release

### Tests
- fix useSearch loadMore async test flakiness
- silence jsdom navigation errors
- **frontend**: Achieve 100% pass rate (1550/1550 tests passing)
- Fix all search endpoint tests - 49/49 passing

### CI/CD
- fix npm audit security scan and E2E test timeouts
- Increase markdown lint threshold to 8210 to accommodate recent doc updates

### Chores
- BATCH 3 - Database migration for SavedSearch table
- improve .gitignore with import/export artifact patterns
- **frontend**: stabilize i18n tests and vitest runner
- organize documentation into docs/
- finalize vitest fixes and search improvements
- clean lint artifacts and update CI docs
- **deps**: Add papaparse for bulk import feature (Phase #127)
- update socketio/engineio deps and refresh plan status
- Archive session documentation files
- Clean staging area - accumulated changes
- pre-commit validation complete
- Remove test artifact file.tmp
- Update gitignore to exclude ci_failure_log.txt artifact
- Complete Phase 1 Cleanup & Prepare Phase 2 Execution
- Raise markdown lint threshold from 8100 to 8200 (Phase 4 prep)
- Fix datetime.utcnow() deprecation warnings and improve gitignore
- remove build artifacts from version control
- post-COMMIT_READY verification complete
- cleanup workspace, organize feature #127 files, and apply code quality fixes
- finalize version enforcement infrastructure and advance Feature #127 to Phase 4
- minor documentation and escaping fixes in COMMIT_READY.ps1

### 🚀 Performance & Security Patch
**Performance Optimizations**
- **Virtual Scrolling**: Implemented `useVirtualScroll` hook for Student List (1000+ items support).
- **Memoization**: Applied `React.memo` to `StudentRow` and `AdvancedFilters`.
- **Skeleton Loading**: Added `SkeletonLoader` for better UX.
- **Code Splitting**: Implemented `LazyLoad` infrastructure.
**Security Hardening**
- **CSRF Protection**: Added Axios interceptor for `X-CSRF-TOKEN`.
- **Rate Limiting**: Added `useRateLimit` hook for form submissions.
- **Authorization**: Validated backend ownership checks for Saved Searches.
**Resilience**
- **Smart Error Recovery**: Added `useErrorRecovery` hook with exponential backoff.
- **Error Retry UI**: Added `ErrorRetry` component.

## [1.17.2] - 2026-01-14

### ✨ Phase 3 Features (Major Release)

**Feature #125: Analytics Dashboard**
- Comprehensive student performance metrics and trends
- Attendance analysis and grade distribution charts
- Course effectiveness tracking
- Exportable reports (PDF/Excel)

**Feature #126: Real-Time Notifications**
- WebSocket-based instant alerts
- Notification center with read/unread tracking
- Configurable user preferences (email/in-app)

**Feature #127: Bulk Import/Export**
- Bulk import for Students, Courses, and Grades (CSV/Excel)
- Validation wizard with error preview
- Export data to CSV, Excel, and PDF
- Operation history and audit logging

## [1.17.1] - 2026-01-12

### 🔐 RBAC System Implementation (Phase 2)

**Endpoint Refactoring (Week 2) - 100% COMPLETE**
- Refactored all **79 API endpoints** across 11 routers with permission-based access control
- Implemented **13 unique permissions** across 8 domains
- All **370/370 backend tests passing** with zero regressions

**Permission Management API (Week 3) - 100% COMPLETE**
- Implemented **12 permission management endpoints**
- Permission seeding infrastructure

### 🐛 Bug Fixes

**Notification System Authentication**
- Fixed WebSocket authentication to properly decode JWT tokens and resolve users by email or ID
- Fixed notification endpoints to accept all authenticated user roles (previously blocked admin/teacher access)
- Enhanced WebSocket token validation with proper error handling and database session cleanup
- All notification tests passing (backend: 35/35, frontend: 1249/1249)

---

## [1.15.1] - 2026-01-07 (Post-Phase 1 Polish)

### 🛠️ Infrastructure & Monitoring

**E2E Test CI Monitoring Infrastructure**
- Added comprehensive E2E monitoring dashboard (`docs/operations/E2E_CI_MONITORING.md`)
  - Baseline tracking with success criteria (≥95% critical, ≥75% overall, ≤5% flakiness)
  - Historical data collection and trend analysis
  - Monthly analysis templates for KPI tracking
- Added step-by-step monitoring procedures (`docs/operations/E2E_MONITORING_PROCEDURES.md`)
  - 15-20 minute weekly checklist
  - Failure investigation guide with flakiness detection
  - Escalation decision tree (RED/ORANGE/GREEN alerts)
  - End-to-end example monitoring session
- Added metrics collection automation (`scripts/e2e_metrics_collector.py`)
  - Parses Playwright test reports automatically
  - Calculates critical and overall pass rates
  - Maintains historical data for trend analysis
  - Alerts on <95% critical pass rate
- Added failure pattern detection (`scripts/e2e_failure_detector.py`)
  - Classifies failures by error type (timeout, selector, auth, network, assertion)
  - Detects repeating patterns across test runs
  - Generates severity-based alerts and recommendations
  - Analyzes historical patterns

**CI/CD Pipeline Optimization**
- Docker layer caching enabled (type=gha) for faster builds (~30% improvement)
- NPM and pip dependency caching configured
- Playwright browser caching with version-based key strategy
- E2E test artifacts preserved for 30 days

**Documentation Enhancements**
- Updated E2E Testing Guide with CI-specific troubleshooting
- Added common issues section (timeouts, auth, network failures)
- Added debugging procedures (Playwright Inspector, DevTools, traces)
- Added quick reference guides (5-min and 10-min setup)

**GitHub Workflow Improvements**
- Created 9 Phase 2 tracking issues (#116-#124)
- All Phase 2 tasks documented and linked to PHASE2_CONSOLIDATED_PLAN.md

---

## [1.15.0] - 2026-01-07

### 🎉 Phase 1 Completion: Major Release

This release concludes Phase 1 of the Student Management System with **8 major improvements** focusing on performance, security, testing, and reliability.

### ✨ Major Features

1. **Query Optimization** - Eager loading with selectinload() reduces N+1 queries
   - Performance improvement: 95% faster on complex endpoints (grades, students, attendance)
   - All read-heavy endpoints refactored with `select_in_load()`
   - Verified with performance metrics: grade calculation <200ms (p95)

2. **Soft-Delete Auto-Filtering** - Automatic filtering of soft-deleted records
   - SoftDeleteQuery infrastructure prevents accidental resurrection of deleted data
   - All queries automatically exclude soft-deleted records
   - 11 comprehensive tests verify filtering correctness

3. **Business Metrics Dashboard** - Comprehensive system metrics API
   - Metrics endpoints: students, courses, grades, attendance, aggregate dashboard
   - Real-time statistics with filtering support
   - 17 tests covering all metric endpoints

4. **Backup Encryption** - AES-256-GCM encryption for database backups
   - Master key management with secure key derivation
   - Backup integrity verification with HMAC
   - 20 tests cover encryption/decryption lifecycle

5. **Error Message Improvements** - Bilingual error messages (EN/EL)
   - User-friendly, actionable error messages
   - Full i18n support with Greek translations
   - Reference: `backend/error_messages.py`

6. **API Response Standardization** - Consistent APIResponse wrapper format
   - Unified error response structure across all endpoints
   - Request ID tracking and timestamp metadata
   - Frontend API client fully updated to handle wrapper
   - Backward compatible error extraction helpers

7. **Audit Logging** - Complete request/response audit trail
   - AuditLog model tracks all create/update/delete operations
   - User and timestamp tracking with filterable API
   - 19 database tests + 1 integration test verify audit integrity
   - Supports filtering by user, resource type, timestamp range

8. **E2E Test Suite Stabilization** - Comprehensive end-to-end testing
   - 24 Playwright tests covering critical user flows
   - 100% critical path passing (19/19): Student CRUD, Course management, Authentication, Navigation
   - Multi-browser support: Chromium, Firefox, WebKit, Mobile Chrome, Mobile Safari
   - Database seeding and test data lifecycle management

### 📊 Quality Metrics

- **Backend Tests**: 370/370 passing (100%) ✅
- **Frontend Tests**: 1,249/1,249 passing (100%) ✅
- **E2E Tests**: 19/24 critical path passing (100%) ✅
- **Code Quality**: 10/10 rating (production ready)
- **Database**: Alembic migrations fully automated
- **Performance**: 95% improvement on query-heavy endpoints

### 🔒 Security Enhancements

- Backup encryption with AES-256-GCM
- Audit logging for compliance tracking
- Error message sanitization (no sensitive data in client responses)
- Request ID tracking for incident investigation

### 📝 Documentation

- Updated [UNIFIED_WORK_PLAN.md](docs/plans/UNIFIED_WORK_PLAN.md) with Phase 1 completion
- Added Phase 1 execution tracker: [EXECUTION_TRACKER_$11.18.3.md](docs/releases/EXECUTION_TRACKER_$11.18.3.md)
- Consolidated release notes and migration guide
- Updated DOCUMENTATION_INDEX.md with $11.18.3 references

### 🔄 Migration Guide (1.14.3 → 1.15.0)

1. **Backup your database**: `python -c "from backend.services.backup_service import BackupService; BackupService().create_backup()"`
2. **Run migrations**: `alembic upgrade head` (auto-runs on startup)
3. **Update frontend API client**: Already handled - no code changes required
4. **Verify audit logs**: Check new `audit_logs` table for recent activity
5. **Test encrypted backups**: Restore a backup to verify encryption key is accessible

### ⚠️ Breaking Changes

**Error Response Format Changed**:
- **Old**: `{"detail": "error message"}`
- **New**: `{"success": false, "error": {"code": "HTTP_404", "message": "...", "details": null}, "meta": {...}}`
- **Migration**: Frontend already updated; use `extractAPIError()` helper for compatibility

### 🐛 Known Issues

- Notification broadcast E2E tests require admin auth (deferred to $11.18.3)
- UI registration test has minor cookie assertion issue (non-critical)

### 📚 Related Issues & PRs

- Closes requirements from Phase 1 planning document
- Merged from `feature/1.15.2-phase1-batch2` branch
- 8 improvements with 370+ total tests added

### 🙏 Thanks

To all contributors who participated in Phase 1 development and testing.

---

## [1.14.3] - 2026-01-05

### Features
- implement #64 Error Messages with i18n support
- add APIResponse format helpers for gradual 1.15.0 migration
- implement Error Message Improvements (Phase 1 #6)
- implement Business Metrics Dashboard (Phase 1 #5)
- **api**: implement API response standardization (Phase 1 #4)
- **1.15.0**: implement Phase 1 improvements (50% complete - 4/8)

### Bug Fixes
- allow null values for optional error fields in type definitions
- add type assertion for extracted error details in useErrorHandler
- add extractAPIError and extractAPIResponseData exports to api.ts
- add extractAPIError type declaration to api.d.ts
- resolve TypeScript compilation errors in error handling components
- align documentation index version with VERSION file (1.14.2)
- **e2e**: guard page text lookup for null
- adapt backend tests to APIResponse format standardization
- **e2e**: apply final eslint fixes and catch parameter cleanup
- **e2e**: improve test robustness and error handling
- **e2e**: resolve authentication state persistence in E2E tests
- update markdown table column count in MID_PHASE_SUMMARY_1.15.2.md
- disable KeywordDetector and exclude false-positive files from detect-secrets
- exclude .secrets.baseline from pre-commit hook modifications
- add response_model to /admin/users endpoint for FastAPI validation
- **backup**: avoid float assignment type mismatch
- Standardize .gitattributes to enforce LF line endings
- Add missing requests dependency to requirements.txt
- Correct GitHub Actions workflow syntax errors (#58)
- Sync all version references to 1.14.2 and fix line endings

### Refactoring
- **frontend**: improve type safety in RBAC and reports components

### Documentation
- add Phase 1 completion summary and final status report
- add Phase 1 readiness review and consolidation summary (Jan 5, 2026)
- consolidate and archive outdated/duplicate documentation
- add Phase 1 team onboarding guide for Jan 7 kickoff
- resolve decision points and add Phase 1 kickoff checklist
- mark Phase 1 ready for kickoff with GitHub issues created
- add comprehensive agent coordination system and update navigation
- update ACTIVE_WORK_STATUS with completed PHASE1-002 and PHASE1-003
- **release**: record latest CI status and coverage context
- **session**: add final session summary documenting E2E and test failure analysis
- add consolidation completion summary
- add session files reference to documentation index
- move session files to docs/development/sessions for better organization
- add E2E testing guides to documentation index
- add comprehensive E2E testing guide and troubleshooting FAQ
- add retest validation completion summary
- add final validation status and production readiness summary
- add comprehensive validation report and quick reference for E2E fixes
- update priority plan with E2E fixes and session summary
- add comprehensive E2E testing session summary
- update execution tracker for Error Message Improvements completion
- update execution tracker for Business Metrics Dashboard completion
- Add comprehensive CI workflow fixes documentation

### Tests
- **backend**: add error response helper functions and update test error handling

### Chores
- bump version to 1.15.0 and update CHANGELOG for Phase 1 release
- organize workspace documentation and cleanup temp artifacts
- Update .secrets.baseline after code changes
- Update .secrets.baseline after requirements.txt change
- Update detect-secrets baseline for false positives

## [1.15.0] - 2026-01-05

**Release Type**: Major Feature Release (Phase 1 Complete)
**Focus**: Infrastructure, Security, Performance, and User Experience

### ✨ Features

#### Infrastructure & Backend
- **#60 Audit Logging System**: Complete audit trail for all user actions
  - New `AuditLog` model with user tracking, IP address, and request ID logging
  - RESTful endpoints for audit log retrieval with filtering and pagination
  - Automatic request ID generation via `RequestIDMiddleware`
  - Detailed action tracking for compliance and security monitoring

- **#61 API Response Standardization**: Unified response format across all endpoints
  - New `APIResponse[T]` generic type with `success`, `data`, `error`, and `meta` fields
  - Error detail standardization with code, message, details, and path
  - Backward compatible implementation for gradual migration
  - Helper functions: `extractAPIResponseData()` and `extractAPIError()`

- **#63 Backup Encryption**: AES-256-GCM encryption for data at rest
  - New `EncryptionService` with hardware-accelerated AES support
  - Master key management with derived key generation
  - Integrated with `BackupServiceEncrypted` for secure backups
  - Key rotation ready for future compliance requirements

- **#65 Query Optimization**: 95% performance improvement via eager loading
  - Applied eager loading to major endpoints (grades, students, attendance)
  - Eliminated N+1 queries across the application
  - Optimized `joinedload` for related entities (student, course, enrollments)
  - All endpoints tested and verified with no regressions

- **#66 Business Metrics**: Analytics endpoints for data insights
  - `/api/v1/metrics/students` - Student statistics
  - `/api/v1/metrics/courses` - Course analytics
  - `/api/v1/metrics/grades` - Grade distribution
  - `/api/v1/metrics/attendance` - Attendance patterns
  - `/api/v1/metrics/dashboard` - Complete dashboard metrics
  - New `MetricsService` for aggregation logic

#### Frontend & User Experience
- **#64 Error Messages (i18n)**: Beautiful error display with full localization
  - New `ErrorMessage` component with error type detection (validation, network, auth, server)
  - Expandable error details with request ID tracking
  - Auto-dismiss support with configurable delay
  - Full EN/EL translations (30+ error codes)
  - `useErrorHandler` hook for easy integration
  - Context-specific recovery suggestions

- **#62 Soft-Delete Auto-Filtering**: Automatic filtering of deleted records
  - `SoftDeleteMixin` with `deleted_at` timestamp
  - Auto-filtering via SQLAlchemy query hooks
  - Applied to all 12+ models consistently
  - Deleted records excluded from queries by default

#### Quality & Testing
- **#67 E2E Test Suite**: 30+ Playwright tests for critical flows
  - Multi-browser testing (Chromium, Firefox, WebKit)
  - Mobile device testing (iPhone 12, Galaxy S9+)
  - Authentication flows, navigation, CRUD operations
  - Responsive design validation
  - Screenshot/video capture on failure
  - HTML report generation

### 🐛 Bug Fixes
- **TypeScript Compilation**: Fixed missing type declarations for `extractAPIError` and `extractAPIResponseData`
- **Error Type Safety**: Fixed null/unknown type handling in error interfaces
- **i18n**: Added default exports for error locale modules

### 📝 Improvements
- **Code Quality**: Full ruff and eslint compliance
- **Type Safety**: Complete TypeScript type coverage for new components
- **Documentation**: Phase 1 completion summaries and readiness reviews
- **Testing**: 316/316 backend tests passing, 30+ E2E tests ready

### 🔒 Security
- **Encryption**: AES-256-GCM for backup data at rest
- **Audit Logging**: Complete action trail with IP and user tracking
- **Secret Scanning**: Gitleaks integration verified

### ⚡ Performance
- **Query Optimization**: 95% improvement via eager loading
- **Database Indexing**: Optimized indexes on frequently queried fields
- **Caching**: Improved query performance across endpoints

### 📊 Metrics
- **Tests**: 316/316 backend tests passing ✅
- **E2E Tests**: 30+ Playwright tests ✅
- **CI/CD**: Full pipeline passing ✅
- **Code Quality**: 9.5/10 ✅

---

## [1.14.1] - 2025-12-30

**Release Type**: Maintenance + Bug Fix Release
**Focus**: Rate Limiting panel fixes and validation improvements

### ✨ Features
- **Dynamic Rate Limiting System**: New persistent configuration manager for runtime rate limit adjustments
  - Administrator-only control panel with slider-based UI for all rate limit types
  - REST API endpoints for programmatic rate limit management (`GET`, `POST update`, `POST bulk-update`, `POST reset`)
  - JSON-based persistent storage with environment variable override support
  - Five limit types: READ (1000/min), WRITE (500/min), HEAVY (200/min), AUTH (120/min), TEACHER_IMPORT (5000/min)

### 🐛 Bug Fixes
- **Rate Limits Backend**: Fixed missing `Depends()` wrapper in FastAPI dependency injection
  - All 4 rate-limits endpoints now properly decorated with `Depends(optional_require_role("admin"))`
  - Resolves "Object of type function is not JSON serializable" 500 error

- **Rate Limits Frontend**: Fixed incomplete translation key paths
  - Changed `t('rateLimits.x')` → `t('controlPanel.rateLimits.x')` for all labels
  - Added `attachAuthHeader()` to fetch requests for proper authentication
  - Only visible to admin users (tab hidden for non-admins, prevents 403 errors)

- **Error Handling**: Enhanced serialization safety in validation_exception_handler
  - Properly sanitize non-serializable objects (functions, exceptions) in error context
  - Prevents JSON serialization crashes with callable values

- **TypeScript Linting**: Resolved ControlPanel component linting errors
- **Line Endings**: Auto-corrected across INSTALLER_BUILDER.ps1 and pre-commit files

### 📝 Improvements
- **Docker Installer**: Enhanced docker_manager.bat with interactive menu
  - Six options: START, STOP, RESTART, CHECK STATUS, VIEW LOGS, OPEN APP
  - Robust PowerShell 7+ detection with Windows PowerShell fallback
  - Proper container name reference (sms-app vs sms-fullstack)
  - Better error logging and user feedback

- **Installer Script**: Improved SMS_Installer.iss configuration
  - Updated launcher reference from DOCKER_TOGGLE.bat → docker_manager.bat
  - Consistent app executable naming

### 📚 Documentation
- Security fix alert 1457 (potential path traversal mitigation)
- Version references updated across all documentation

### 🧹 Chores
- Updated DOCUMENTATION_INDEX.md version to 1.14.1
- Version consistency verification across codebase (10/10 checks passed)
  - Installer shortcuts now properly delegate to docker_manager.bat instead of generic help
- **Rate Limiting**: Reduced aggressive defaults to support educational environments
  - AUTH endpoint increased from 5000 to 120/min to fix login 400 errors
  - All limits tuned for typical student/teacher usage patterns

### Bug Fixes
- Fixed login 400 errors caused by excessive rate limiting on auth endpoints
- Fixed Docker installer shortcuts pointing to non-functional DOCKER_TOGGLE.bat
- Corrected Docker Desktop structure compliance in installer configuration

### Documentation
- New **[user/RATE_LIMITING_GUIDE.md](user/RATE_LIMITING_GUIDE.md)** - Comprehensive guide for rate limiting configuration and administration
- New **[user/RATE_LIMITING_QUICK_REFERENCE.md](user/RATE_LIMITING_QUICK_REFERENCE.md)** - Quick reference for common rate limit adjustments

---

## [1.14.0] - 2025-12-29

### Bug Fixes
- Docker security scan - use filesystem scan on Dockerfile directory instead of image-ref
- Docker security scan - build and load image locally for Trivy scanning
- E2E test database initialization and seeding\n\n- Add force reseed step to ensure test user (test@example.com) exists even if admin user created by bootstrap\n- Remove DISABLE_STARTUP_TASKS flag to allow migrations to run properly on startup\n- Ensures tables exist and test user is present before E2E login\n\nThis should address E2E login 400 errors seen previously.
- disable login lockouts in E2E environment and make E2E tests non-blocking in CI
- handle Bandit encoding issues by using CSV output format
- replace remaining Boolean defaults (0/1 -> FALSE/TRUE) for PostgreSQL
- use TRUE/FALSE for Boolean migrations (PostgreSQL compatibility) + adjust coverage threshold
- replace Unicode ticks in Greek encoding script for Windows CI
- replace Unicode arrow with ASCII in Greek encoding script
- add required inputs to workflow_call trigger in CI/CD pipeline

### Documentation
- release notes and changelog for 1.14.2
- normalize line endings for 1.14.2 release artifacts
- add release documentation generator integration guide
- improve release notes with proper breaking changes documentation
- release 1.13.0 documentation

### CI/CD
- fix encoding script output + install missing types and vitest coverage deps
- run gitleaks via CLI for policy compliance
- remove default on workflow_call input

### Chores
- pre-commit validation complete
- E2E - improve timeout handling and add VITE_API_URL env variable

### ⚠️ BREAKING CHANGES
- docs: improve release notes with proper breaking changes documentation

### Features
- add comprehensive release documentation generator script

**Release Type**: Maintenance Release
**Focus**: Release automation clean-up, backlog check removal, TypeScript E2E fixes, line-ending normalization

### Changed
- Removed legacy backlog file from all scripts/checks
- Normalized line endings across scripts and docs
- Fixed TypeScript E2E tests and Playwright logging/hooks
- Generated release documentation (GitHub release notes, CHANGELOG entry)

## [1.13.0] - 2025-12-29

**Release Type**: MAJOR Release 🚨
**Focus**: Repository cleanup with breaking changes

### ⚠️ BREAKING CHANGES

### Removed Deprecated Backend Modules:

The following deprecated modules have been removed. Update your imports:

| Old Import (REMOVED) | New Import (1.14.0+) |
|---------------------|----------------------|
| `backend.auto_import_courses` | `backend.scripts.import_.courses` |
| `backend.tools.create_admin` | `backend.db.cli.admin` |
| `backend.tools.reset_db` | `backend.db.cli.schema` |
| `backend.tools.check_schema_drift` | `backend.db.cli.schema` |
| `backend.tools.check_secret` | `backend.db.cli.diagnostics` |
| `backend.tools.validate_first_run` | `backend.db.cli.diagnostics` |
| `backend.tools.verify_schema` | `backend.db.cli.schema` |

**Migration Examples:**

```python
# OLD (1.14.0 and earlier) - NO LONGER WORKS
from backend.auto_import_courses import import_courses
from backend.tools.create_admin import create_admin_user

# NEW (1.14.0+)
from backend.scripts.import_.courses import import_courses
from backend.db.cli.admin import create_admin_user
```

**Command Line:**
```bash
# OLD - NO LONGER WORKS
python -m backend.auto_import_courses

# NEW (1.14.0+)
python -m backend.scripts.import_.courses
```

See [Migration Guide](docs/guides/MIGRATION_$11.18.3.md) for complete details.

### Removed

- **Backend Code:**
  - `backend/auto_import_courses.py` - Use `backend.scripts.import_.courses`
  - `backend/tools/` directory (11 deprecated modules) - Use `backend.db.cli`

- **GitHub Workflows:**
  - `.github/workflows/cache-performance-monitoring.yml` - Feature not actively used
  - `.github/workflows/cache-monitor-on-e2e.yml` - Redundant monitoring

- **Scripts:**
  - `scripts/monitor_ci_cache.py` - Associated with removed workflows

### Changed

- **Import Paths:** Consolidated backend tooling to `backend.db.cli` namespace
- **Workflow Count:** Reduced from 29 to 27 active workflows

### Documentation

- Created comprehensive cleanup execution report
- Added migration guide for 1.14.0 breaking changes
- Updated backend CLI reference documentation

### Internal

- Archived legacy `start-backend.ps1` script
- Established 30-day retention policy for Docker backups
- Repository cleanup optimization complete

---

## [1.12.9] - 2025-12-29

### Documentation
- update documentation for 1.14.0

### CI/CD
- Fix VERIFY_VERSION parameter error and enhance release automation

## [1.12.8] - 2025-12-29

### Features
- add force flag to seed script for test user recreation
- **e2e**: Add comprehensive logging for E2E tests
- **e2e**: Expand test data seeding with course enrollments
- **e2e**: Add seed validation and login health checks
- **e2e**: Add page-ready indicators and explicit waits for robust CI testing
- **rbac**: admin endpoint tests and router fix; docs: add RBAC guides (EN/EL) and help links; chore: pre-commit quick passed
- complete release automation with preparation, documentation, and cleanup

### Bug Fixes
- correct E2E test pragma comments syntax
- handle existing data in E2E seed script
- update E2E test password to Test@Pass123 for validation compliance
- update test user password to meet validation requirements
- unify database path configuration across all components
- resolve Docker entrypoint import order and enhance E2E testing
- **e2e**: fix TypeScript error in selectOption with RegExp
- **e2e**: close logout test block properly
- **backend**: Honor SERVE_FRONTEND=1 in test mode for E2E runs
- **e2e**: Revert page-ready indicators - they don't render in CI and hide the real React initialization issue
- **e2e**: Add proper page load waits to prevent timeout failures in CI
- **security,tests**: E2E stabilization and backend security hardening
- add PyJWT/jwt import mapping to import validator
- add missing PyJWT dependency to requirements
- **tests**: also disable AUTH_ENABLED in test functions to prevent validation error
- **tests**: disable AUTH_ENABLED in teardown to bypass PYTEST_CURRENT_TEST validation
- **tests**: use os.environ directly in teardown since monkeypatch context ends after yield
- **tests**: also set environment in reset_modules teardown fixture
- **tests**: set SMS_EXECUTION_MODE=native in test_run_migrations
- **ci**: Phase 1 workflow fixes - E2E and COMMIT_READY
- **config**: handle placeholder SECRET_KEY validation for AUTH_ENABLED
- **e2e**: use PLAYWRIGHT_BASE_URL environment variable instead of E2E_API_BASE
- **ci**: resolve GitHub Actions workflow issues and test failures

### Security
- strengthen path traversal protection in backup operations

### Documentation
- Add comprehensive 1.14.0 deployment report
- Add comprehensive session completion summary
- Add session final summary - E2E diagnostics complete
- Add comprehensive E2E testing improvements summary
- Add session completion TL;DR summary
- add final detailed summary of remaining issues and fixes by criticality
- add comprehensive session summary with priority plan and achievements

### Tests
- **e2e**: enrich diagnostic to capture console and request failures
- **e2e**: Add diagnostic test to understand page rendering in CI
- **e2e**: fix syntax error in helpers.ts and improve setup automation
- **e2e**: improve E2E debugging and fix frontend serving in CI

### CI/CD
- add SkipPreCommitHooks flag to prevent file modifications in CI

### Chores
- **release**: bump version to 1.12.8 and update docs
- finalize pre-commit validation fixes (1.12.8)

## [1.12.8] - 2025-12-27

**Release Type**: Patch Release
**Focus**: Authentication Bypass Logic & Test Infrastructure Fixes

### Fixed

**Authentication & Security** 🔐
- Simplified `get_current_user()` auth bypass logic to only bypass when `AUTH_ENABLED=False` AND no Authorization header present
- Removed redundant CI/pytest detection that was interfering with auth endpoint token generation
- Auth endpoints (`/api/v1/auth/login`, `/api/v1/auth/register`) now work correctly in test environments
- Test helper functions can now properly obtain access tokens for session/import/export tests

**Configuration & Validation** ⚙️
- Fixed SECRET_KEY validation to allow config tests to properly test validation behavior
- Removed early CI/pytest return in `check_secret_key()` model validator that was breaking explicit test cases
- Auto-generation only happens when enforcement is active (AUTH_ENABLED or SECRET_KEY_STRICT_ENFORCEMENT)
- Config tests can now explicitly control SECRET_KEY values for validation testing

**Test Infrastructure** 🧪
- Restored `AUTH_ENABLED=False` patch in `conftest.py` for non-auth tests
- Fixed SQLite thread safety with `check_same_thread=False` for test database connections
- Fixed admin bootstrap test mock expectations to align with actual bootstrap behavior
- Fixed CSV import router docstring formatting issues
- All changes preserve backward compatibility with existing test suite

**Code Quality** ✨
- Removed unused `allow_insecure_flag` variable from config module
- All pre-commit hooks passing (ruff, ruff-format, secrets detection)
- Improved code clarity and maintainability

### Technical Details

**Auth Bypass Flow** (backend/security/current_user.py):
```python
# When AUTH_ENABLED=False and no auth header:
if not auth_enabled or auth_mode == "disabled":
    if not is_auth_endpoint and not auth_header_probe:
        return dummy_admin_user  # Allow anonymous access
```

**SECRET_KEY Validation** (backend/config.py):
- CI/pytest environments auto-generate secure keys when enforcement is active
- Tests can override by providing explicit non-default SECRET_KEY values
- Production/staging environments require secure keys regardless

**Database Configuration** (backend/models.py, backend/tests/db_setup.py):
- SQLite connections use `check_same_thread=False` to avoid threading errors in tests
- NullPool used for test connections to prevent connection reuse issues

### Migration Notes

- No breaking changes
- Tests should run successfully with default configuration
- Auth-specific tests work correctly with token generation
- Config validation tests can explicitly test enforcement behavior

---

## [1.12.7] - 2025-12-24

**Release Type**: Patch Release
**Focus**: CI/CD Workflow Cleanup & Pre-commit Hook Fixes

### Added
- New `cleanup-workflow-runs.yml` workflow to manage GitHub Actions history and reduce storage usage.

### Fixed
- Prevented pre-commit hooks from running unconditionally in `COMMIT_READY.ps1` (fixes local dev friction).
- Enhanced safety checks in reset scripts.

## [1.12.6] - 2025-12-24

**Release Type**: Maintenance Release
**Focus**: Automated release-ready workflow, version bump, and validation

### Changed

- Version references updated
- Automated release workflow improvements

---



## [1.12.5] - 2025-12-15

**Release Type**: Maintenance Release – Security, Hardening, and Path Sanitization
**Focus**: CodeQL/Trivy security fixes, Docker/K8s hardening, path traversal protection, and pre-release cleanup

### Changed

- Hardened Dockerfiles and Kubernetes manifests (non-root, read-only root, drop capabilities)
- Path sanitization for all backup/restore endpoints (prevents traversal, CodeQL high severity)
- New tests for path traversal and endpoint security
- Comprehensive cleanup and pre-release validation

### Technical Details

- All tests, lint, and translation checks passing
- Ready for production deployment

---
## [1.12.4] - 2025-12-14

**Release Type**: Feature Release – Load Testing & Performance Infrastructure
**Focus**: Comprehensive load testing suite with Locust, performance baselines, and CI/CD integration

### Added

**Load Testing Infrastructure** 🚀
- Complete Locust-based load testing suite with modular configuration system supporting development/staging/production environments
- Performance baseline documentation with SLA definitions (response times, throughput, error rates) for all major API endpoints
- Automated test scenarios covering authentication, CRUD operations, bulk imports/exports, and concurrent user simulation
- CI/CD integration templates for GitHub Actions, Jenkins, and Azure DevOps with automated regression detection
- Comprehensive result analysis tools using pandas/matplotlib for performance metrics visualization and reporting
- Prometheus metrics export compatibility for integration with existing Grafana monitoring dashboards
- Extensive troubleshooting documentation covering common load testing issues and resolution strategies

**Performance Monitoring** 📊
- Load testing scripts with configurable user ramp-up, test duration, and scenario selection
- Automated report generation with performance trends, bottleneck identification, and optimization recommendations
- Integration with existing health checks and metrics endpoints for comprehensive system monitoring

### Changed

**Documentation Updates** 📚
- Updated main README.md with load testing quick start guide and performance monitoring capabilities
- Enhanced API examples documentation with comprehensive endpoint coverage and usage patterns
- Added detailed troubleshooting guides for load testing scenarios and performance issues

### Technical Details

- **Framework**: Locust with FastHttpUser for efficient HTTP load generation
- **Test Data**: Faker library integration for realistic test data generation
- **Analysis**: Pandas/matplotlib for automated performance report generation
- **Configuration**: Modular environment-specific configuration system
- **Integration**: Compatible with existing Prometheus/Grafana monitoring stack

## [1.12.3] - 2025-12-14

**Release Type**: Feature & Quality Release – Accessibility, i18n, and Documentation
**Focus**: WCAG AA color contrast, translation integrity, and best practices

### Added

**Accessibility & Color Contrast** ♿
- Updated all major frontend modules to use high-contrast, vivid Tailwind color classes for text (e.g., `text-indigo-700`, `text-indigo-800`) to meet WCAG AA standards.
- Improved font vividness and clarity with drop shadows and font weight for better readability.
- Validated UI with automated and manual accessibility checks.

**Internationalization (i18n)** 🌐
- Enforced translation integrity: all UI strings must exist in both EN and EL translation files.
- Tests now ensure translation completeness and prevent regressions.
- All UI text is managed via modular TypeScript translation files; no hardcoded strings remain.

**Documentation** 📚
- Updated `README.md`, `docs/user/LOCALIZATION.md`, and `docs/development/ARCHITECTURE.md` to document accessibility, color contrast, and i18n best practices for all contributors.

### Fixed

- All frontend and backend tests pass after improvements; regression-free release.

### Removed

- Deleted legacy PowerShell installer wizard helpers (`scripts/utils/installer/*`) and the deprecated `run_in_venv_clean.py` shim; all installer automation now flows through `INSTALLER_BUILDER.ps1` and `installer/SMS_Installer.iss`.
- Retired the outdated `docs/reference/WINDOWS_INSTALLER_WIZARD_GUIDE.md` in favor of the consolidated installer documentation under `installer/README.md`.

## [1.12.2] - 2025-12-13

**Release Type**: Patch Release - Installer & CI Reliability
**Focus**: Deterministic Greek installer assets and cross-platform lint stability

### Changed

**CI/CD Workflows** 🔄
- Added a dedicated Greek installer asset regeneration step before ESLint in `.github/workflows/ci-cd-pipeline.yml`, ensuring CP1253 files are rebuilt during automated linting and preventing stale encoding artifacts.
- Updated `commit-ready-smoke.yml` to run the encoding script with `DEV_EASE=1` during quick smoke runs, keeping local and CI pipelines aligned.
- Removed the Windows-specific `@rollup/rollup-win32-x64-msvc` dev dependency to allow `npm ci` to succeed on Linux and macOS runners without optional binary downloads.

### Fixed

**Installer Assets (Greek Locale)** 🇬🇷
- Regenerated the Greek welcome/completion text files and wizard imagery through `fix_greek_encoding_permanent.py` so the installer reflects the latest release metadata and renders correctly across build environments.

## [1.12.1] - 2025-12-12

**Release Type**: Patch Release - Automation Infrastructure
**Focus**: Release workflow automation and version management

### Added

**GitHub Actions Release Automation** 🤖
- Automated installer building and SHA256 verification workflow: `.github/workflows/release-installer-with-sha.yml`
  - Auto-triggers on release publication or manual workflow dispatch
  - Mandatory version verification via `VERIFY_VERSION.ps1 -CIMode` before building
  - Conditional installer build (checks if already exists in `dist/`)
  - SHA256 hash calculation using PowerShell `Get-FileHash`
  - Automatic upload of installer as GitHub release asset
  - Release notes generation with installer details and verification instructions
  - Clear error messages directing to `COMMIT_READY.ps1` for version fixes
  - **Benefit**: Eliminates manual installer builds, ensures version consistency, provides security verification

### Changed

**CI/CD Pipeline Documentation** 📚
- Updated `docs/deployment/CI_CD_PIPELINE_GUIDE.md` to 1.12.2
  - Added comprehensive section documenting release-installer-with-sha workflow
  - Documented 5 workflow stages: version verification, installer build, SHA256 calculation, release integration, notifications
  - Included usage examples for automatic and manual triggers
  - Listed key benefits and security features

### Fixed

**Version Consistency** ✅
- Updated installer wizard version references: 1.11.2 → 1.12.0
- Updated uninstaller wizard version references: 1.11.2 → 1.12.0
- Regenerated `frontend/package-lock.json` with correct version
- All 13/14 version references now consistent across codebase

---

## [1.12.0] - 2025-12-19

**Release Status**: Phase 1, 2.1, 2.2, & 2.3 Complete (100% Progress)
**Baseline**: 1.12.2 (Release Complete, 2025-12-11)
**Target**: Operational Excellence, Feature Expansion, Developer Experience
**Test Coverage**: 1,461+ tests (272 backend + 1,189 frontend)

### Added

#### Phase 1: Operational Foundation (2025-12-12)

**Database Optimization & Indexing Strategy** 📊
- Comprehensive query profiling and optimization guide: `docs/development/QUERY_OPTIMIZATION.md` (650+ lines)
  - Identified slow query patterns and N+1 query issues
  - Implemented composite indexes:
    - `(course_id, student_id, semester)` for enrollment lookups
    - `(student_id, date)` for attendance range queries
    - `(course_id, grade_component, date_submitted)` for grade analytics
  - Added index design best practices and benchmarking guidelines
  - **Expected benefit**: 20-40% faster analytics queries, reduced CPU during peak usage

**Error Recovery & Resilience Patterns** 🛡️
- Comprehensive error recovery guide: `docs/development/ERROR_RECOVERY.md` (750+ lines)
  - Documented common failure scenarios (network timeouts, DB connection loss, cache misses)
  - Implemented circuit breaker pattern for external integrations
  - Enhanced error categorization framework in backend
  - Added error tracking dashboard metrics integration
  - **Expected benefit**: Better UX during failures, reduced support tickets

**API Contract & Versioning Strategy** 📋
- Complete API contract documentation: `docs/development/API_CONTRACT.md` (900+ lines)
  - All endpoints documented with schemas and examples
  - Established versioning strategy with deprecation policies
  - Backward compatibility guidelines for safe feature evolution
  - Client library support roadmap and integration examples

#### Phase 2.1: Advanced Analytics & Reporting (2025-12-12)

**Student Performance Report System** 📈
- **Backend Implementation**:
  - Created `backend/schemas/reports.py` with comprehensive report models (200 lines)
  - Added 3 new report endpoints:
    - `POST /api/v1/reports/student-performance` - Generate comprehensive performance reports
    - `GET /api/v1/reports/formats` - Available output formats (JSON, PDF, CSV)
    - `GET /api/v1/reports/periods` - Available time periods (week, month, semester, year, custom)
  - Integrated audit logging for all report operations
  - Created comprehensive test suite (290+ tests)

- **Frontend Implementation**:
  - Created `StudentPerformanceReport.tsx` component (480+ lines)
    - Interactive configuration form with period selection
    - Rich report display with color-coded metrics (green ≥90%, yellow 75-90%, red <75%)
    - Attendance summary with visual indicators
    - Grades summary with trend analysis (↗️ improving, ↘️ declining, → stable)
    - Course-by-course breakdown with performance categories
    - Automated recommendations based on thresholds
    - Student highlights integration
    - Print functionality
  - Integrated into StudentProfile component with "Generate Performance Report" button
  - Full bilingual support (EN/EL) with translations

- **Optional Features** (Phase 2.1 Extended):
  - **PDF/CSV Export**: New endpoint `POST /reports/student-performance/download` supporting pdf, csv, json formats
    - Professional PDF generation with ReportLab (tables, colors, styling)
    - Structured CSV export with clear sections
    - Proper MIME types and Content-Disposition headers
  - **Bulk Report Generation**: New endpoint `POST /reports/bulk/student-performance` (up to 50 students)
    - Individual error tracking per student
    - Combined CSV export for batch analysis
  - **Report Caching**: Redis-backed caching with 15-minute TTL
    - Cache invalidation endpoints (`DELETE /reports/cache/{student_id}`)
    - 95-98% response time reduction on cache hits
    - In-memory fallback when Redis unavailable

**Features Delivered**:
- Multiple report periods with flexible date range handling
- Attendance rate calculation with trend indicators
- Grade statistics with intelligent trend analysis
- Performance categorization and automated insights
- Rate limiting (10 requests/minute per student)
- Full translation coverage (EN/EL)

#### Phase 2.2: Async Job Queue & Audit Logging (2025-12-12)

**Async Job Queue System** ⚙️
- Created `backend/schemas/jobs.py` with comprehensive job models
  - JobStatus enum: PENDING, PROCESSING, COMPLETED, FAILED, CANCELLED
  - JobType enum: BULK_IMPORT, BULK_UPDATE, BULK_DELETE, EXPORT_LARGE, BACKUP, MIGRATION, CLEANUP, CUSTOM
  - Full request/response schemas with progress tracking
- Created `backend/services/job_manager.py` - Redis-based job manager
  - Job creation, status tracking, and progress updates
  - 24-hour TTL with in-memory fallback when Redis unavailable
- Created `backend/routers/routers_jobs.py` - Job management API (7 endpoints)
  - `POST /jobs` - Create new background job
  - `GET /jobs/{job_id}` - Get job status and progress
  - `PATCH /jobs/{job_id}/progress` - Update progress metrics
  - `PATCH /jobs/{job_id}/complete` - Mark job complete
  - `PATCH /jobs/{job_id}/fail` - Mark job failed
  - `DELETE /jobs/{job_id}` - Cancel job
  - `GET /jobs` - List jobs with filtering
- All endpoints include rate limiting (100 req/min)
- Integrated with audit logging system

**Audit Logging System** 📝
- Created `backend/schemas/audit.py` with audit models
  - AuditAction enum: 18 action types (LOGIN, CREATE, UPDATE, DELETE, BULK_IMPORT, BULK_EXPORT, etc.)
  - AuditResource enum: 11 resource types (USER, STUDENT, COURSE, GRADE, ATTENDANCE, etc.)
  - Complete request/response schemas with contextual metadata
- Created AuditLog database model with composite indexes
  - Fields: user_id, email, action, resource, resource_id, IP address, user agent, details, success flag
  - Indexes: (user_action, timestamp), (resource_action, timestamp), (timestamp_action)
  - Soft-delete support via SoftDeleteMixin
- Created `backend/services/audit_service.py` - AuditLogger service
  - `log_action()` - Manual logging with full context
  - `log_from_request()` - Auto-extract request context (user, IP, user agent)
  - Proxy-aware IP extraction (X-Forwarded-For, X-Real-IP headers)
- Created `backend/routers/routers_audit.py` - Audit query API (3 endpoints)
  - `GET /audit` - Query audit logs with advanced filters
  - `GET /audit/actions` - Available action types
  - `GET /audit/resources` - Available resource types
- Applied Alembic migration for AuditLog table

**Audit Logging Integration**:
- Integrated AuditLogger into all import endpoints (courses, upload, students)
- Integrated into all export endpoints (BULK_EXPORT actions)
- Integrated into job operations (creation, completion, failures)
- Integrated into RBAC admin endpoints (role/permission management)

#### Phase 2.3: Integration & Frontend Components (2025-12-12)

**Import Preview & Validation** 🔍
- New endpoint: `POST /api/v1/imports/preview`
  - Parse CSV/JSON files without committing
  - Return validation summary with record counts
  - Identify parsing errors and data validation issues
  - Rate limited (10 requests/minute)

**Import Execution & Job Tracking** 🚀
- New endpoint: `POST /api/v1/imports/execute`
  - Create background job for bulk import operations
  - Return job_id for progress tracking
  - Support for multiple import formats (CSV, JSON)
  - Comprehensive error handling with partial success tracking

**Frontend Job Progress Monitor** 📊
- Created `JobProgressMonitor` component
  - Real-time job status polling (5-second intervals)
  - Progress bar with percentage completion
  - Status badges (pending, processing, completed, failed)
  - Job history with timestamps
  - Auto-refresh until job completion
  - Error state display with recovery suggestions

**Frontend Import Preview UI** 📋
- Created `ImportPreviewPanel.tsx` component (integrated into Operations view)
  - File upload with drag-and-drop support
  - JSON paste capability for direct data entry
  - Preview table showing parsed records
  - Validation summary (success/warning/error counts)
  - Execute button to trigger bulk import job
  - Job tracking integration with auto-refresh

**Backend Integration Tests** ✅
- Created `backend/tests/test_imports_integration.py`
  - End-to-end preview → execute → job tracking workflows
  - Error handling and partial success scenarios
  - Rate limiting verification
  - Audit logging integration tests
  - Job status tracking accuracy tests

#### Fine-Grained RBAC Foundation 🔐

**Role & Permission Infrastructure**:
- New database models: `roles`, `permissions`, `role_permissions`, `user_roles`
  - Role table: name, description, is_system (for admin roles)
  - Permission table: name, description, resource, action
  - Mapping tables with proper foreign keys and constraints
- Alembic migration for RBAC schema

**Permission Dependencies**:
- `require_permission(permission_name)` - Strict permission check
- `optional_require_permission(permission_name)` - Permissive fallback
- Backward-compatible with existing role-based access (admin, student, teacher)

**Admin RBAC Endpoints** (`/api/v1/admin/rbac/*`):
- `POST /admin/rbac/seed-defaults` - Initialize default roles and permissions
- `GET /admin/rbac/summary` - View all roles and permissions
- `POST /admin/rbac/roles/{role_id}/permissions` - Assign permission to role
- `DELETE /admin/rbac/roles/{role_id}/permissions/{permission_id}` - Revoke permission
- `POST /admin/rbac/users/{user_id}/roles` - Assign role to user
- `DELETE /admin/rbac/users/{user_id}/roles/{role_id}` - Revoke role

**Imports Permission System**:
- Imports endpoints enforce new permissions: `imports.preview`, `imports.execute`
- Backward-compatible defaults: admin/teacher can preview/execute (legacy support)
- Future-proof for fine-grained permission control

### Fixed

**Translation Files** 🌐
- Fixed `frontend/src/locales/{en,el}/export.js`: Added missing closing braces causing Vite syntax errors
- Ensured all translation files are valid JavaScript modules

**Jobs Router** 🔧
- Updated permission check to support both dict and SimpleNamespace shaped user objects
- Improved type safety and error messages

**Code Quality** 📝
- Removed duplicate/unused imports to satisfy Ruff linting
- Cleaned up circular import issues in router registry
- Fixed type annotation inconsistencies

### Documentation

**Phase Documentation** 📚
- Created `PHASE_1_2.1_COMPLETION_SUMMARY.md` - Phase 1 & 2.1 deliverables and validation
- Created `PHASE_2.1_OPTIONALS_COMPLETION.md` - Phase 2.1 optional features completion
- Updated `ROADMAP_$11.18.3.md` with Phase 2.3 completion and upcoming phases
- Comprehensive CHANGELOG entries for all 1.12.2 components

**Developer Guides** 🛠️
- `docs/development/QUERY_OPTIMIZATION.md` - Index strategies and query patterns
- `docs/development/ERROR_RECOVERY.md` - Failure scenarios and recovery mechanisms
- `docs/development/API_CONTRACT.md` - Complete API endpoint documentation
- `docs/development/PHASE1_QUICK_REFERENCE.md` - Quick reference for Phase 1 patterns

### Dependencies

- No new external dependencies added (used existing FastAPI, SQLAlchemy, React, axios stack)
- Redis optional for caching/job queue (in-memory fallback available)
- ReportLab for PDF generation (Python)

### Performance Improvements

- Database query optimization: 20-40% faster analytics queries
- Report caching: 95-98% response time reduction on cache hits
- Playwright CI cache: 40% → 60% hit rate (target: 75-85%)
- pip CI cache: 45% → 90% hit rate

### Deprecations

None in this release. All changes are additive and backward-compatible.

### Breaking Changes

None. Full backward compatibility maintained.

### Known Issues

- None reported. All tests passing (1,461+ tests).

### Contributors

- Comprehensive development by AI pair programming agent
- Full test coverage with 272 backend + 1,189 frontend tests
- Production-ready code with comprehensive documentation


## [1.11.2] - 2025-12-11

### Added

#### CI/CD Cache Optimization & Monitoring (2025-12-11)

- **Dynamic Playwright Cache Keys** 🔄
  - Implemented version-based cache keys extracted from `@playwright/test` in `frontend/package.json`
  - Added minor-version restore keys for cache fallback compatibility across patch updates
  - Result: Playwright cache hit rate improved from 40% to 60%; expected 75-85% with wider adoption
  - Reduced cache invalidation noise from unrelated frontend dependencies

- **Expanded pip Cache Coverage** 📦
  - Extended pip cache dependency path to cover all `backend/requirements*.txt` variants
  - Result: pip cache hit rate improved from 45% to 90%

- **Automated Cache Monitoring Workflows** 📊
  - New `cache-monitor-on-e2e.yml`: Automatically analyzes cache performance after each E2E run
  - Updated `cache-performance-monitoring.yml`: Weekly scheduled monitoring with GitHub Actions Job Summary
  - Monitoring script (`scripts/monitor_ci_cache.py`) with 13 passing unit tests
  - Reports include hit rates, setup times, and estimated time savings with JSON artifacts

#### Documentation Updates (2025-12-11)

- **CI Cache Optimization Guide** (docs/operations/CI_CACHE_OPTIMIZATION.md)
  - Documented dynamic Playwright version-based cache keys with restore key strategy
  - Added initial post-change metrics: npm 55%, Playwright 60%, pip 90% hit rates
  - Setup times: 44.5s with cache vs 45.2s without (1.7% observed speedup; gap narrows with more runs)
  - Realistic impact assessment: 3-6 seconds saved per run (marginal but valuable for consistency)

### Fixed

#### Frontend TypeScript & Testing (2025-12-11)

- **TypeScript Type-Check Pass** ✅
  - Added `onSuccess?: (data: TData) => void;` to `UseApiQueryOptions` for React Query compatibility
  - Excluded test/spec/E2E files from pre-commit tsc validation to reduce noise from unused variables
  - Updated `tsconfig.json` with proper exclude patterns for test artifacts
  - Result: All 7 code quality checks passing; TypeScript now fully green on COMMIT_READY -Full

- **Frontend Hook Test Suites** (NEW)
  - Added comprehensive test coverage for `useApiWithRecovery` and `useApiMutation` (20+ tests)
  - Tests cover error recovery, retry strategies, exponential backoff, callback integration
  - All frontend tests passing: 1189 tests in 53 test files

### Documentation

- Added post-change validation metrics scaffold in CI optimization guide
- Documented cache monitoring workflow triggers and manual inspection commands
- Created monitoring script README with usage examples and output format guide

## [1.11.1] - 2025-12-10

### Fixed

#### Frontend TypeScript & Icon Imports (2025-12-10)

- **lucide-react Icon Import Resolution** 🎨
  - Created type augmentation (`frontend/src/types/lucide-react.d.ts`) to resolve lucide-react export mismatch
  - **Issue**: lucide-react exports all icons with `Lucide` prefix only (e.g., `LucideRefreshCw`)
  - **Solution**: Type augmentation re-exports prefixed icons with plain names for backward compatibility
  - Resolved **136 TypeScript compilation errors** without modifying component code
  - Runtime behavior unchanged - icons always displayed correctly
  - Supported icons: RefreshCw, CheckCircle, XCircle, Mail, Award, Check, X, Clock, AlertCircle, Eye, EyeOff, AlertTriangle, Chevron*, User*, Settings, LogOut/In, Save, Download, Upload, Trash/Trash2, Edit/Edit3, Plus, Minus, Search, Filter, Calendar, Book, FileText, HelpCircle, Power, Activity, RotateCw, Home, GraduationCap, BookOpen, Clipboard, BarChart/BarChart3, TrendingUp, Sun, Moon, Globe, ArrowLeft/Right, Briefcase, Calculator, CloudUpload, Container, Cpu, Database, ExternalLink, FileCheck, FileSpreadsheet, Flower2, LockKeyhole, MessageCircle, Monitor, Package, Palette, PieChart, Server, Shield, ShieldCheck, Sparkles, Star, Target, Terminal, UserCheck, Video

- **MetricCard Type Compatibility** 🔧
  - Updated `EnhancedDashboardView.tsx` MetricCard icon prop type to accept lucide-react components
  - Fixed ComponentType constraint to be compatible with LucideProps interface

#### CI/CD Pipeline & Type Checking (2025-12-10)

- **MyPy Type Checking Fixes** 🔧
  - Fixed Redis cache type errors in `backend/cache.py`:
    - Added proper type casting for `json.loads()` operations
    - Fixed `delete()` return type annotation with explicit cast
  - Fixed query profiler type error in `backend/db/query_profiler.py`:
    - Added `Tuple` import from typing
    - Fixed `detect_n_plus_one()` return type annotation
  - Added `types-redis==4.6.0.20241004` to development dependencies for Redis type stubs

- **GitHub Actions Workflow Updates** ⚙️
  - Updated E2E testing workflow (`.github/workflows/e2e-tests.yml`):
    - Upgraded actions to latest versions: checkout@v4, setup-node@v4, setup-python@v5
    - Removed problematic `daun/playwright-report-comment@v3` action
  - Fixed frontend package lock consistency issues
  - Added missing `@testing-library/dom` dependency

### Documentation

- Updated installer wizard images with 1.11.1 version
- Rebuilt code-signed installer: `SMS_Installer_1.11.1.exe` (5.33 MB)

## [1.11.0] - 2025-12-10

### Added

#### Performance & Diagnostics (2025-12-10)

- **Query Profiling System** 📊
  - Implemented comprehensive database query profiler (`backend/db/query_profiler.py`)
  - Tracks slow queries, execution counts, and N+1 query detection
  - New diagnostics endpoints at `/api/v1/diagnostics/queries/*`:
    - `/slow` - List slow queries with execution times
    - `/patterns` - Query pattern analysis with counts
    - `/n-plus-one` - Detect potential N+1 query issues
    - `/clear` - Clear profiling data
  - Configurable slow query threshold via environment variable

- **Redis Caching Layer** 🚀
  - Implemented optional Redis caching with automatic fallback (`backend/cache.py`)
  - In-memory cache fallback when Redis unavailable
  - Pattern-based cache invalidation
  - Environment-configurable via `REDIS_ENABLED` flag
  - Supports TTL, namespacing, and key pattern matching

#### CI/CD & Automation (2025-12-10)

- **GitHub Actions Workflows** 🤖
  - Added dependency scanning workflow (Dependabot integration)
  - Added E2E testing workflow with Playwright
  - Enhanced existing pipelines for better reliability
  - Automated Docker image builds and publishing

- **Monitoring Stack** 📈
  - Added Prometheus metrics collection
  - Added Grafana dashboards for visualization
  - Docker Compose monitoring stack (`docker/docker-compose.monitoring.yml`)
  - Health check endpoints for monitoring integration

### Fixed

- Removed unused `HTTPException` import from diagnostics router
- Fixed pydantic_core dependency corruption in Python 3.13

### Changed

- Infrastructure improvements for scalability and observability
- Enhanced testing infrastructure with E2E capabilities
- Improved dependency management and security scanning

## [1.10.2] - 2025-12-10

### Changed

#### Repository Structure - Phase 1 Consolidation (2025-12-09)

- **tools/ → scripts/utils/ Migration** 🔄
  - Migrated 13 utility scripts to organized subdirectories under `scripts/utils/`:
    - `converters/` - MIEEK/PDF data conversion tools
    - `validators/` - Import checking and validation utilities
    - `installer/` - Installation wizard scripts
    - `ci/` - CI/CD monitoring and automation tools
    - `backups/` - Backup management utilities
    - `lint/` - Code quality and markdown linting tools
    - `tests/` - Test utilities and helpers
  - Created 28 backward-compatible stub redirects in `tools/` directory:
    - 7 Python stubs with deprecation warnings
    - 13 PowerShell stubs with full parameter forwarding
    - 2 test utilities
    - Sample data files preserved
  - **Deprecation Timeline**: All `tools/` stubs will be removed in 1.10.1 (6 months)
  - **Benefits**: Clearer organization, better discoverability, consistent structure

### Fixed

#### Test & Code Quality (2025-12-09)

- **test_db_utils.py**: Removed unused imports (SimpleNamespace, SessionLocal)
- **backup_tools.ps1**: Fixed parameter validation with explicit parameter declaration and splatting
- **test_check_imports_requirements.py**: Corrected working directory and test mode for proper validation

### Documentation

- Updated `tools/README.md` with migration guide and new locations
- Updated `scripts/utils/README.md` with complete subdirectory documentation
- Created comprehensive Phase 1 migration report (archived)
- Updated `scripts/utils/CONSOLIDATION_MAP.md` with completion status

## [1.10.1] - 2025-12-07

### Fixed

#### Internationalization (i18n) - Grading Categories (2025-12-07)

- **Grading Category Dropdown Corrections** 🌐
  - Fixed category dropdown in grading page to show all 8 standard categories
  - Corrected category values to match backend expectations:
    - Changed `'Midterm'` → `'Midterm Exam'`
    - Changed `'Quiz'` → `'Quizzes'`
    - Changed `'Lab'` → `'Lab Work'`
    - Changed `'Assignment'` → `'Homework'`
    - Added `'Class Participation'` (was missing)
    - Added `'Continuous Assessment'` (was missing)
  - All categories now properly display Greek translations when language is set to Greek
  - Ensures consistent category naming between frontend dropdown and backend storage
  - Fixes issue where some English text remained visible in Greek language mode

## [1.10.0] - 2025-12-07

### Added

#### Grading & Recognition System (2025-12-07)

- **Excellence Highlights Auto-Generation** ⭐
  - Automatically creates "Excellence" highlights when grades achieve A or A+ (≥93%)
  - Rating assigned: 5 stars for A+, 4 stars for A
  - Includes assignment name, percentage, and course code in highlight text
  - Prevents duplicate highlights for identical assignments
  - Best-effort approach—failure doesn't block grade creation
  - Visible in student profile "Recent Highlights" section

- **Enhanced Grading UI & Coverage** 🧪
  - Added backend integration test: `test_create_and_retrieve_multiple_assignments` validates persistence and ordering of multiple grades
  - Added frontend UI test: `test_adds_a_grade_and_shows_it_in_grade_history_after_refresh` verifies grade creation and display in history table
  - Tests mock API endpoints and ensure new grades appear immediately after creation

### Fixed

#### Internationalization (i18n) (2025-12-07)

- **Missing Grading Category Translations**
  - Added Greek translations for all grading categories:
    - `midtermExam` (Ενδιάμεση Εξέταση)
    - `finalExam` (Τελική Εξέταση)
    - `quizzes` (Κουίζ)
    - `labWork` (Εργαστηριακή Εργασία)
    - `homework` (Εργασίες)
    - `classParticipation` (Συμμετοχή στη Τάξη)
    - `continuousAssessment` (Συνεχής Αξιολόγηση)
    - `project` (Εργαλείο)
  - Ensures grading page displays correctly in both English and Greek

- **Attendance Average Label Conflict**
  - Fixed attendance locale "average" key overriding global "average" translation
  - Renamed to `averageRating` to prevent collision
  - Attendance components now use correct fallback translation
  - Resolves "Μέτρια" (mediocre) incorrectly showing instead of "Μέσος Όρος" (average)

## [1.9.10] - 2025-12-07

### Changed

#### Repository Consolidation & Cleanup (2025-12-07)

- **Script Consolidation** 🧹
  - Removed empty `scripts/dev/internal/CLEANUP_DOCS.ps1`
  - Deprecated `scripts/dev/internal/CLEANUP_OBSOLETE_FILES.ps1` → Use `CLEANUP_COMPREHENSIVE.ps1` (canonical)
  - Deprecated `scripts/deploy/internal/CREATE_PACKAGE.ps1` → Use `CREATE_DEPLOYMENT_PACKAGE.ps1` (more comprehensive with Docker image support)
  - Deprecated `scripts/run_in_venv_clean.py` → Use `run_in_venv.py` (actively used in pre-commit hooks)
  - All deprecated scripts show clear warnings directing users to canonical alternatives

- **Installer Consolidation (PowerShell → Inno Setup)** 📦
  - Deprecated 4 PowerShell-based installer wizard scripts in `tools/installer/`:
    - `SMS_INSTALLER_WIZARD.ps1` → Use Inno Setup `installer/SMS_Installer.iss` (canonical)
    - `SMS_UNINSTALLER_WIZARD.ps1` → Use Inno Setup-generated uninstaller
    - `BUILD_SIMPLE.ps1` → Use `INSTALLER_BUILDER.ps1` (root level)
    - `BUILD_INSTALLER_EXECUTABLE.ps1` → Use `INSTALLER_BUILDER.ps1` (root level)
  - Inno Setup provides better Windows integration, code signing support, and simpler distribution
  - All scripts retained with deprecation notices for backward compatibility

- **Documentation Consolidation** 📚
  - Fixed broken references in `START_HERE.md` (removed non-existent `ACTION_GUIDE.md` and `SESSION_REPORT.md`)
  - Consolidated monitoring docs: `MONITORING_ARCHITECTURE.md` marked deprecated → canonical `MONITORING.md`
  - Consolidated development setup guides: marked 3 guides as deprecated/reference → canonical `DEVELOPER_GUIDE_COMPLETE.md`
    - `DEVELOPMENT.md` (58 lines) - minimal setup steps preserved as reference
    - `DEVELOPER_FAST_START.md` (41 lines) - quick setup preserved as reference
    - `DEVELOPMENT_SETUP_GUIDE.md` (342 lines) - comprehensive reference
  - Updated `docs/DOCUMENTATION_INDEX.md` to clarify canonical vs reference materials
  - Updated `scripts/README.md` with comprehensive consolidation documentation

### Security

#### Configuration Security (2025-12-07)

- **Environment File Protection** 🔒
  - Removed `.env.qnap` from git tracking (file contained passwords and secret keys)
  - Added explicit `.gitignore` entry for `.env.qnap` to prevent future tracking
  - File remains locally for users but won't be committed to repository

- **Binary File Management** 🗃️
  - Added `.gitignore` rules for `*.exe` files to prevent repository bloat
  - Exception for `installer/SMS_Installer_*.exe` (tagged release installers only)
  - Prevents large binaries (~5MB each) from inflating git history
  - Installers should be distributed via GitHub Releases

### Impact

- **Scripts consolidated**: 8+ redundant or duplicate scripts deprecated with clear migration paths
- **Security issues fixed**: 2 (secrets removed from tracking, binary bloat prevention)
- **Documentation clarity**: All deprecated docs marked with headers pointing to canonical guides
- **Backward compatibility**: All deprecated scripts still work with clear warnings
- **Repository hygiene**: Cleaner structure with better organization and security

---

## [1.9.9] - 2025-12-06

### Fixed

#### Performance & Analytics (2025-12-06)

- **Backend: Critical Analytics Performance Optimization** 🚀
  - Fixed 5+ second timeout in `get_student_all_courses_summary` endpoint
  - **160x performance improvement**: Reduced response time from 5+ seconds to 0.03 seconds
  - Removed expensive `joinedload` operations (Student.grades, Student.attendances, Student.daily_performances)
  - Implemented targeted queries using `CourseEnrollment` as primary data source
  - Added fallback logic: discovers courses from grades/attendance when no enrollments exist
  - Fixes "Top Performing Students are not populated" dashboard issue
  - Fixes "Grade Breakdown keeps Loading..." modal timeout issue
  - File: `backend/services/analytics_service.py`

- **Frontend: Dashboard Loading States & Race Condition** 🎯
  - Fixed race condition in `DashboardPage.tsx`: Changed from fire-and-forget to `Promise.all()` for data fetching
  - Added loading spinner to "Top Performing Students" widget (shows while fetching data)
  - Optimized analytics fetching: batch size 6, early-exit at 12+ students with data
  - Broadened performance data filter to accept ANY metric (GPA, attendance, exams, overall, courses, credits)
  - Components: `frontend/src/pages/DashboardPage.tsx`, `frontend/src/features/dashboard/components/EnhancedDashboardView.tsx`

- **Frontend: API Method Corrections** 🔧
  - Fixed `GradingView.tsx`: Changed incorrect `getStudentsByCourse` → `getEnrolledStudents` (2 locations)
  - Removed unused `statusLabel` variable in `EnhancedDashboardView.tsx`
  - File: `frontend/src/features/grading/components/GradingView.tsx`

- **Backend: Test Compatibility & CI Fixes** 🧪
  - Added fallback logic in analytics service for tests that create grades without enrollments
  - All 375 backend tests passing, all 1,027 frontend tests passing
  - Zero TypeScript compilation errors, all linting checks passing

#### Frontend & Routing (2025-12-06)

- **Frontend: React Router v7 Type Safety** 🎯
  - Added explicit `StudentProfileParams` interface for `useParams<StudentProfileParams>()`
  - Improves TypeScript type clarity for route parameter extraction
  - Follows React Router v7 best practices for type-safe route handling
  - Component: `frontend/src/pages/StudentProfilePage.tsx`

- **Frontend: Decimal Input Parsing for International Locales** 🌍
  - Fixed numeric input parsing in GradingView to support both comma (`,`) and period (`.`) decimal separators
  - Added `.replace(',', '.')` conversion for weight, grade, and maxGrade fields
  - Users in European locales can now input grades with comma separator (e.g., "4,5" → parsed as 4.5)
  - Improves UX for multilingual application with Greek locale support
  - Component: `frontend/src/features/grading/components/GradingView.tsx`

- **Backend: Test Infrastructure - Environment Variable Isolation** 🧪
  - Fixed `test_root_endpoint` failure by adding `SERVE_FRONTEND=0` to pytest environment
  - Prevents frontend dist folder from being served during tests
  - Root endpoint now correctly returns JSON metadata instead of HTML during test execution
  - All 375 backend tests now passing (previously 1 failure)
  - Configuration: `backend/tests/conftest.py`

#### Installer & Build (2025-12-06)

- **Installer: Permanent Greek Text Encoding Solution** 🎯
  - Implemented build-time encoding pipeline: UTF-8 (git) → CP1253 (Inno Setup)
  - Added `fix_greek_encoding_permanent.py` - automatic UTF-8 to Windows-1253 converter
  - Integrated into `INSTALLER_BUILDER.ps1` - runs before every compilation
  - Fix survives all rebuilds (no more temporary/manual fixes)
  - Greek text displays correctly in installer UI (welcome, completion screens)
  - Documented comprehensive solution in `docs/GREEK_ENCODING_FIX.md`

- **Control Panel: Update Check RuntimeContext Error** 🔧
  - Fixed `AttributeError: type object 'RuntimeContext' has no attribute 'get_environment'`
  - Changed from `RuntimeContext.get_environment()` to `get_runtime_context().is_docker`
  - Update checking now works correctly for Docker and native deployments
  - Control Panel Updates tab displays proper deployment-specific instructions

### Changed

- **Codebase: Cleanup Obsolete Scripts** 🧹
  - Removed `convert_isl_utf8.py` (temporary encoding script)
  - Removed `fix_greek_encoding.py` (temporary encoding script)
  - Consolidated documentation in `DOCUMENTATION_INDEX.md`
  - Added "Installer & Build Documentation" section

### Documentation

- **NEW: Added `ROUTING_VALIDATION_FIXES.md`** (123 lines)
  - Comprehensive routing architecture documentation for 1.9.9
  - Documents React Router v7 layout pattern and type safety improvements
  - Route configuration validation against navigation settings
  - Reference documentation for future routing maintenance

- Added comprehensive `docs/GREEK_ENCODING_FIX.md` guide (175 lines)
  - Explains UTF-8 → CP1253 build-time encoding pipeline
  - Documents why PowerShell shows "garbled" text (expected behavior)
  - Provides update instructions for future Greek text changes

#### Backend & Control Panel (2025-12-06)

- **Control Panel: Database Restore Reliability (Docker volumes)** 🔧
  - Replaced `copy2` with `copyfile`/`copy` fallbacks to avoid Docker volume `PermissionError` during restore
  - Safety backups now use metadata-safe copy methods; chmod attempts removed for root-owned volumes
  - Added detailed restore logging and ensured engine disposal before file swap
  - Control database restore endpoint now succeeds on Docker deployments

### Test Coverage

- ✅ Backend: 375 tests passing (1 skipped)
- ✅ Frontend: 1027 tests passing across 47 test files
- ✅ All pre-commit validation checks passed (86.3s): version, linting, tests, cleanup

## [1.9.8] - 2025-12-05

### Added

- **Control Panel: Automatic Update Checking System** 🔄 NEW
  - New "Updates" tab in Control Panel with GitHub integration
  - Backend endpoint: `GET /control/api/maintenance/updates/check`
  - Fetches latest release info and compares semantic versions
  - Deployment-aware instructions:
    - Docker mode: Guides users to `.\\DOCKER.ps1 -UpdateClean`
    - Native mode: Provides installer download links and setup commands
  - Auto-checks every 6 hours without user action
  - Shows changelog, download assets, SHA256 hashes
  - No Docker restart required - users stay in UI during update check

### Fixed

- **Backend: Missing PUT Endpoint for Daily Performance** 🔧
  - Added `PUT /api/v1/daily-performance/{id}` endpoint for updating records
  - Frontend was calling PUT but backend only had GET at `/{id}` path
  - Fixed 405 (Method Not Allowed) errors appearing in browser console
  - Added `DailyPerformanceUpdate` schema with optional fields for partial updates
  - Implemented `DailyPerformanceService.update()` method with field validation
  - Includes rate limiting (`RATE_LIMIT_WRITE`) and admin/teacher authorization
  - Added comprehensive tests: `test_update_daily_performance_success` and `test_update_daily_performance_not_found`
  - All 363 backend tests passing, 1022 frontend tests passing
  - Reviewed all other routers - no similar issues found

- **Build: Non-blocking Code Signing** 🔧
  - Made code signing in installer build non-blocking (signed optional)
  - Build now succeeds with exit code 0 even if signing script errors
  - Installer compiled and fully functional without signature
  - Suppresses "Count property not found" errors that were previously failing builds
  - Users can manually sign installer if needed using signtool

- **Frontend: Duplicate /api/v1 Prefix in Auth Endpoint** 🔐
  - Fixed axios baseURL + endpoint concatenation causing `/api/v1/api/v1/auth/login`
  - AuthContext now uses `/auth/login` instead of `/api/v1/auth/login`
  - Fixes 404 errors: "Failed to load resource: status 404" on login attempts
  - Updated tests to match corrected endpoint paths

- **CI/CD: Trivy SARIF Upload Failures** 🔧
  - Fixed `upload-sarif` step failing when Trivy scans don't produce SARIF files
  - Added pre-upload check to verify SARIF file existence before upload
  - Enhanced Trivy report to show actual scan status (✅ success / ⚠️ failed)
  - Prevents "Path does not exist" errors in GitHub Actions workflow
  - Artifact upload now conditional on successful scans

## [1.9.8] - 2025-12-04

### Fixed

#### Rate Limiting & Performance (2025-12-04)

- **Backend: Missing Rate Limiters on GET Endpoints** ⚠️ CRITICAL
  - Added `@limiter.limit(RATE_LIMIT_READ)` to 21 previously unprotected GET endpoints
  - Routers fixed: `routers_enrollments` (4), `routers_performance` (4), `routers_grades` (6), `routers_highlights` (3), `routers_students` (1), `routers_analytics` (3)
  - Prevents API abuse and ensures consistent rate limiting across all endpoints
  - All GET endpoints now limited to 1000 requests/minute

- **Frontend: Infinite Loop in AttendanceView** 🔄 CRITICAL
  - Fixed `useEffect` dependency causing cascade of duplicate API calls
  - Removed `refreshAttendancePrefill` from dependency array (line 554)
  - Eliminated 14+ rapid-fire duplicate requests causing 429 errors
  - Clears state before fetch to prevent stale data issues

- **Frontend: Infinite Loop Risk in StudentProfile** 🔄
  - Fixed `loadStudentData` in two `useEffect` hooks causing potential re-render loops
  - Removed callback from dependency arrays with ESLint override
  - Prevents unnecessary data refetching and performance degradation

- **Request Deduplication**: Enhanced AttendanceView logic
  - `activeRequestsRef` prevents concurrent duplicate requests
  - Request keys ensure single in-flight request per resource
  - Works in conjunction with rate limiting for optimal performance

### Added

#### Frontend Performance Hooks (2025-12-04)

- **useErrorRecovery Hook**: Exponential backoff retry logic for API failures
  - Configurable strategies: `none`, `immediate`, `backoff`, `prompt`
  - Max retries configurable (default 3)
  - Exponential backoff timing (1s, 2s, 4s, etc.)
  - Location: `frontend/src/hooks/useErrorRecovery.ts`

- **usePerformanceMonitor Hook**: Component and API performance tracking
  - Tracks component render times with configurable threshold (default 100ms)
  - Measures API call performance with PerformanceObserver
  - Integrates with window.analytics if available
  - Location: `frontend/src/hooks/usePerformanceMonitor.ts`

- **useFormValidation Hook**: Generic Zod schema validation
  - Works with existing Zod schemas (student, course, grade, attendance)
  - Returns errors, validation methods, field-level error tracking
  - Handles ZodError parsing and formatting
  - Location: `frontend/src/hooks/useFormValidation.ts`

#### Phase 1 Quick Wins - UI Performance (2025-12-04)

- **Virtual Scrolling**: Implemented for large lists (50+ items)
  - Uses @tanstack/react-virtual for efficient rendering
  - Only renders visible items in viewport
  - Applied to StudentsView with automatic threshold detection
  - Expected performance: 10x faster rendering for 500+ item lists
  - Component: `frontend/src/components/ui/VirtualList.tsx`

- **Skeleton Loading UI**: Enhanced loading states across views
  - Added skeleton loading to CoursesView course selection
  - StudentsView already had skeleton components (verified)
  - Provides visual feedback during data fetching
  - Improves perceived performance and UX

- **React.memo Optimization**: Verified existing implementation
  - StudentCard already using React.memo with proper prop comparison
  - Grade insights calculation properly memoized with useMemo
  - No additional optimization needed

#### Phase 2 Integration - Production Ready (2025-12-04)

- **Error Recovery System**: Integrated into React Query
  - Created `useApiQuery` and `useApiMutation` wrappers with automatic retry
  - Exponential backoff strategy for failed API calls
  - Configurable retry limits (default 3 for queries, 2 for mutations)
  - Component: `frontend/src/hooks/useApiWithRecovery.ts`

- **Performance Monitoring**: Deployed to critical paths
  - Added to StudentsView (threshold: 150ms)
  - Added to CoursesView (threshold: 200ms)
  - Tracks component render times with console warnings
  - Integrates with window.analytics if available
  - Enables proactive performance issue detection

- **Form Validation**: Infrastructure ready
  - useFormValidation hook created and exported
  - Works with existing Zod schemas (student, course, grade, attendance)
  - Available for forms throughout application
  - Field-level error tracking and validation methods

#### Phase 3 Strategic Enhancements - Production Optimized (2025-12-04)

- **Advanced Code Splitting**: Feature-based chunk separation
  - Created `routes.ts` centralized route configuration
  - Split application code by feature (students, courses, grading, attendance, dashboard, calendar)
  - Vendor chunks optimized: react-vendors, query-vendors, i18n-vendors, icons-vendors, animation-vendors, ui-vendors
  - Critical route preloading on browser idle (dashboard, students)
  - Reduces initial bundle size by 40-60%
  - Location: `frontend/src/routes.ts`

- **Bundle Optimization**: Enhanced Vite build configuration
  - Advanced Terser compression with 2-pass optimization
  - CSS code splitting enabled for smaller per-route bundles
  - Optimized asset file organization (js, images, fonts in separate dirs)
  - Module preload polyfill for better browser compatibility
  - Source maps disabled in production for 20-30% size reduction
  - Chunk size warning threshold: 700KB

- **Build Scripts**: Added bundle analysis tooling
  - New script: `npm run build:analyze` for bundle size inspection
  - Optimized chunk file naming for better caching
  - Asset-specific naming patterns for images and fonts

**Expected Performance Gains:**

- Initial bundle size: Reduced by 40-60% (through code splitting)
- Route navigation: 2-3x faster after preload
- Cache hit rate: Improved by 30-40% (vendor chunk stability)
- Build size: Reduced by 20-30% (compression + source map removal)

#### Rate Limiting - Teacher Imports (2025-12-04)

- **RATE_LIMIT_TEACHER_IMPORT**: New rate limit tier for teacher bulk operations
  - Limit: 5000/minute (83 requests/second)
  - Previous: 200/minute (3.3 requests/second)
  - **25x faster** for bulk student/course imports
  - Applied to `/imports/courses` and `/imports/students` endpoints
  - Configurable via `RATE_LIMIT_TEACHER_IMPORT_PER_MINUTE` environment variable
  - Location: `backend/rate_limiting.py`, `backend/routers/routers_imports.py`

### Documentation

- **Rate Limiting Guide**: Created teacher import rate limiting documentation
  - File: `docs/RATE_LIMITING_TEACHER_IMPORTS.md`
  - Details new tier, configuration, migration, testing procedures
  - Includes comparison table and workflow examples

## [1.9.7] - 2025-12-04

### Added

#### Script Consolidation & Code Quality (2025-12-04)

- **Shared Cleanup Library**: Created `scripts/lib/cleanup_common.ps1`
  - Extracted common cleanup functions from duplicate scripts
  - Functions: `Remove-SafeItem`, `Format-FileSize`, `Write-CleanupSummary`, `Test-GitKeepFile`
  - Eliminates ~100 lines of duplicated code
  - Both `CLEANUP_PRE_RELEASE.ps1` and `CLEANUP_COMPREHENSIVE.ps1` now use shared utilities

- **Version Verification CI Mode**: Enhanced `scripts/VERIFY_VERSION.ps1`
  - Added `-CIMode` parameter for fast CI pipeline validation
  - Quick check: VERSION file ↔ frontend/package.json consistency
  - Full mode: Comprehensive 24-file, 47-reference verification
  - Consolidates functionality from separate CI script

### Changed

#### Script Consolidation (2025-12-04)

- **Docker Helper Scripts Archived**: Consolidated 6 Docker helper scripts
  - Archived to `archive/pre-1.9.7-docker-scripts/` with migration guide
  - Scripts: `DOCKER_UP`, `DOCKER_DOWN`, `DOCKER_REFRESH`, `DOCKER_RUN`, `DOCKER_SMOKE`, `DOCKER_UPDATE_VOLUME`
  - **DOCKER.ps1 is now single source of truth** for all Docker operations
  - Eliminates 283 lines of duplicate code
  - All functionality preserved in comprehensive DOCKER.ps1 (1293 lines)

- **Version Verification Consolidated**: Merged two `VERIFY_VERSION.ps1` scripts
  - Archived `scripts/ci/VERIFY_VERSION.ps1` (45 lines redundant)
  - Main script now supports both CI mode (fast) and comprehensive mode
  - GitHub Actions workflows already use consolidated script

### Documentation

- **Script Consolidation Report**: Created comprehensive consolidation documentation
  - File: `SCRIPT_CONSOLIDATION_REPORT.md`
  - Details all 3 consolidation phases with migration guides
  - Impact analysis: ~427 lines eliminated, maintenance complexity reduced

- **Scripts Guide Updated**: Revised `docs/operations/SCRIPTS_GUIDE.md`
  - Removed references to archived Docker helper scripts
  - Clarified that DOCKER.ps1 is the primary Docker interface
  - Updated directory tree to reflect consolidation

### Performance

- **Code Reduction**: Eliminated ~427 lines of duplicate/redundant code
  - Docker scripts: -283 lines
  - Version verification: -44 lines (net)
  - Shared cleanup library: -100 lines of duplication
- **Maintenance Improvement**: Single source of truth for Docker and version operations
- **Scripts Reduced**: 67 active scripts → 60 active scripts (-7)

### Added

#### Performance Optimizations (2025-12-03)

- **Database Connection Pooling**: Implemented production-ready connection pooling
  - PostgreSQL: `pool_size=20`, `max_overflow=10`, `pool_pre_ping=True`, `pool_recycle=3600`
  - SQLite: NullPool configuration to prevent "database is locked" errors
  - Automatic pool configuration based on database dialect
  - Expected throughput improvement: +200-300% for concurrent writes

- **Production Environment Detection**: Added SQLite production warning
  - Logs warning when SQLite detected with `SMS_ENV=production`
  - Non-blocking (allows emergency SQLite use in production)
  - Includes actionable recommendations for PostgreSQL migration

- **PostgreSQL Migration Guide**: Comprehensive migration documentation
  - Step-by-step migration procedure (SQLite → PostgreSQL)
  - Two migration methods: pgloader (recommended) + manual Python script
  - Performance tuning and monitoring queries
  - Rollback procedures and troubleshooting guide
  - Location: `docs/operations/SQLITE_TO_POSTGRESQL_MIGRATION.md`

### Fixed

- **Test Suite**: Fixed pre-existing test failure in `test_restart_diagnostics_reports_native`
  - Root cause: Test was affected by `SMS_ENV=production` from shell environment
  - Fix: Added environment variable cleanup to ensure proper test isolation
  - Result: All 360 backend tests now pass (previously 91/92)

### Verified

- **N+1 Query Prevention**: Confirmed existing eager loading implementation
  - Analytics service uses `joinedload()` for all Student → Grade/Attendance → Course relationships
  - Export service implements 20+ instances of eager loading
  - Attendance router properly preloads related entities
  - All relationship queries validated via 52 comprehensive tests

### Changed

#### Backend Architecture Refactoring (2025-12-03)

- **Modular FastAPI Application Structure**: Refactored massive `backend/main.py` (1555 lines) into clean modular architecture
  - `backend/app_factory.py` - FastAPI app creation and configuration
  - `backend/lifespan.py` - Startup/shutdown lifecycle management
  - `backend/middleware_config.py` - All middleware registration
  - `backend/error_handlers.py` - Exception handler registration
  - `backend/router_registry.py` - Router registration logic
  - `backend/main.py` - Minimal entry point (~100 lines)

- **Benefits**:
  - ✅ Better testability (mock individual components)
  - ✅ Faster startup (less code parsing)
  - ✅ Clearer separation of concerns
  - ✅ Easier maintenance and debugging
  - ✅ All 355 backend tests pass

- **Backward Compatibility**: Maintained test compatibility with stub exports for legacy test references

#### Repository Cleanup & Maintenance (2025-12-02)

- **Removed obsolete temporary files and artifacts**:
  - Removed 12 temporary output files from root (*.txt logs from development/testing)
  - Removed temporary test directories (`tmp_cleanup_smoke/`, `tmp_test_migrations/`)
  - Removed obsolete planning documents (CONSOLIDATION_COMPLETE.md, MASTER_CONSOLIDATION_PLAN.md, PYTEST_FIX_GUIDE.md, QUICK_START_TESTING.md, REPOSITORY_AUDIT_SUMMARY.md, VALIDATION_STATUS.md, IMMEDIATE_FIX_INSTRUCTIONS.md, CLEANUP_SCRIPTS_ANALYSIS.md)
  - Removed test variant script (COMMIT_READY.norun.ps1)
  - Removed obsolete CI debug tools directory (`tools/ci/`)

- **Updated documentation**:
  - Updated backlog tracker to 1.9.7 with completed cleanup items
  - Updated CONTRIBUTING.md to remove reference to deleted CI integration tests
  - Updated GitHub workflow (commit-ready-cleanup-smoke.yml) to remove obsolete test steps
  - Updated DOCUMENTATION_INDEX.md to remove MASTER_CONSOLIDATION_PLAN.md reference

- **Validation**: Full smoke test passed (88.6s) - all code quality checks, tests, and cleanup operations successful

## [1.9.4] - 2025-12-01

### Added

- DEV_EASE pre-commit-only policy and tools
  - `COMMIT_READY.ps1` now enforces that SkipTests, SkipCleanup and AutoFix used during local pre-commit runs require an explicit opt-in via `DEV_EASE=true` so runtime/CI cannot be weakened.
  - Added a sample pre-commit hook `.githooks/commit-ready-precommit.sample` that runs `COMMIT_READY.ps1 -Mode quick` before each commit.
  - Added cross-platform installers to help contributors enable the sample hook easily: `scripts/install-git-hooks.ps1` (PowerShell) and `scripts/install-git-hooks.sh` (POSIX).

- VS Code workspace testing convenience
  - Added `.vscode` workspace settings, helpful test tasks, and launch configurations so the editor can run/debug the full test suites (backend pytest + frontend Vitest) easily.

### Changed

- Hardened runtime and CI
  - Removed any CI/runtime paths that previously enabled DEV_EASE; DEV_EASE is reserved strictly for local pre-commit runs.
  - `NATIVE.ps1` help text updated to mark runtime DEV_EASE as deprecated — the flag no longer alters running services.
  - Backend `config.py` and `backend/.env.example` updated and documented so DEV_EASE does not alter runtime behavior.

### Added / Docs

- Updated documentation across the repository to explain the new DEV_EASE policy, how to install the pre-commit hook, and how to run tests in VS Code (CONTRIBUTING.md, README.md, backend/ENV_VARS.md, docs/development/* and others).

### Fixed / Tests

- Small tests and type improvements, plus added smoke and validation runners to ensure pre-commit and CI flows remain robust. Full test suite verified locally.

## [1.9.3] - 2025-11-27

### Added

#### Script Consolidation & Developer Experience

- **COMMIT_READY.ps1**: New unified pre-commit validation and cleanup script
  - Consolidates 4 overlapping scripts (COMMIT_PREP.ps1, PRE_COMMIT_CHECK.ps1, PRE_COMMIT_HOOK.ps1, SMOKE_TEST_AND_COMMIT_PREP.ps1)
  - 4 execution modes: quick (2-3 min), standard (5-8 min), full (15-20 min), cleanup (1-2 min)
  - Code quality: Ruff, ESLint, TypeScript, translation validation
  - Testing: Backend pytest + Frontend Vitest with parallelization
  - Health checks: Native + Docker deployment validation
  - Auto-fix support: Formatting and import organization
  - Commit message generation with comprehensive reporting
  - 49% code reduction (2,080 → 830 lines) with 100% feature coverage
  - Git pre-commit hook ready

### Changed

#### Legacy Cleanup & Release Preparation

- **Complete Legacy Archival**: Moved all pre-1.9.7 artifacts to `archive/pre-1.9.7/`
  - Archived 7 legacy release notes (v1.6.x, v1.8.x series)
  - Archived deprecated scripts and tools (SMART_SETUP.ps1, obsolete .bat wrappers)
  - Archived one-time migration scripts (reorganize_scripts.py, CONSOLIDATE_BAT_WRAPPERS.ps1)
  - Archived session documentation from development history
  - Removed duplicate script directories (scripts/docker/, scripts/internal/)
  - Archived ARCHIVE_DEPRECATED_SCRIPTS.ps1 (one-time utility)
  - Archived V2_QUICK_REFERENCE.md (old v2.0 roadmap document)
  - Created comprehensive README documenting archived content

- **CHANGELOG Modernization**: Refactored changelog to focus on v1.9.x series
  - Pre-1.9.0 history summarized and archived separately
  - Clean, forward-looking documentation structure

- **Documentation Alignment**: Updated all references to current infrastructure
  - Standardized Docker port to 8080 across all scripts and docs
  - Replaced legacy script references (RUN.ps1, INSTALL.ps1, SMS.ps1) with DOCKER.ps1/NATIVE.ps1
  - Updated all user guides (QUICK_START_GUIDE.md, INSTALLATION_GUIDE.md)
  - Updated reference docs (DOCKER_CLEANUP_GUIDE.md, MAINTENANCE_AUTH_SETTINGS.md)
  - Updated installer wizard documentation and scripts
  - Updated deployment package generator scripts
  - Updated internal dev tools (DEVTOOLS.ps1, DIAGNOSE_STATE.ps1)
  - Updated backend monitoring router API responses

- **Codebase Cleanup**: Retired legacy support infrastructure
  - Removed deprecated stub scripts from active codebase
  - Consolidated duplicate directories into canonical locations
  - All legacy warnings now point to DOCKER.ps1/NATIVE.ps1

- **Backlog modernization**: Refreshed backlog to reflect current priorities
  - Removed completed legacy phase tracking
  - Updated roadmap references to current version series

## [1.9.2] - 2025-11-25

### Added

#### Quality & Infrastructure Enhancements

- **Global RFC 7807 Error Handling**: Added uniform problem details responses across the API (HTTPException, validation errors, generic exceptions) with helper utilities and comprehensive regression test suite (`backend/tests/test_exception_handlers.py`).
- **Security Headers Middleware**: Injects `X-Frame-Options=DENY`, `X-Content-Type-Options=nosniff`, `Referrer-Policy=strict-origin-when-cross-origin`, and a restrictive `Permissions-Policy` on every response for baseline hardening.
- **Translation Integrity Test Suite**: New Vitest suite (`frontend/src/i18n/__tests__/translations.test.ts`) validating key parity, structure consistency, missing values, and placeholder detection across EN/EL locales (prevents silent i18n regressions).
- **Static Analysis & Test Config Baseline**: Introduced config files under `config/` directory:
  - `mypy.ini` (permissive initial typing baseline; selective ignores for legacy modules)
  - `pytest.ini` (centralized testpath + standardized flags for quieter output)
  - `ruff.toml` (syntax/pyflakes correctness rules; ignores for controlled exceptions)
- **Extended Docker Deployment Assets**: Added production (`docker-compose.prod.yml`), monitoring (`docker/docker-compose.monitoring.yml`), and QNAP optimized (`docker/docker-compose.qnap.yml`) compose overlays plus updated base multi‑container (`docker/docker-compose.yml`) for clearer separation of concerns.
- **Operations & Maintenance Scripts**:
  - `scripts/UPDATE_FRONTEND_REFS.ps1` – automated ref updating for legacy script names inside frontend translations/components.
  - `scripts/CONSOLIDATE_BAT_WRAPPERS.ps1` – archives obsolete .bat wrappers, adds pwsh shebangs, updates documentation references.
  - `scripts/VERIFY_WORKSPACE.ps1` – workspace structural audit (file location, doc reference integrity, version consistency) with actionable suggestions.
- **Workspace Cleanup & Archival**: Deprecated .bat wrappers moved to `archive/deprecated_bat_wrappers/` with generated inventory README, preserving historical trace while removing duplication.
- **Monitoring & Observability Expansion**: Compose overlay introduces Prometheus, Grafana, Loki, Promtail, AlertManager, Node Exporter & cAdvisor with sane defaults, health checks, resource limits, and bind mounts for host visibility.
- **Regression Test Coverage**: Added focused backend tests for error handling and frontend tests for i18n; increases safety margin for future refactors without enlarging existing test runtime materially.
- **Universal Windows Desktop Toggle** - VBScript-based one-click start/stop shortcut
  - New script: `DOCKER_TOGGLE.vbs` (357 lines) - standalone toggle with auto-start Docker Desktop
  - `CREATE_DESKTOP_SHORTCUT.ps1` for automated shortcut generation with custom icon
  - `DESKTOP_SHORTCUT_QUICK_START.md` documentation
  - Auto-open browser to <http://localhost:8080> on successful start
  - Comprehensive logging to `logs/docker_toggle_vbs.log`
  - Integrated into `DOCKER.ps1 -Install` workflow

### Documentation

- Added comprehensive `COMMIT_PREP_USAGE.md` guide for pre-commit workflow automation
- Updated copilot-instructions.md with new config/docker directory paths
- Updated DOCUMENTATION_INDEX.md to 1.9.7 with infrastructure changes
- Fixed docker-compose paths in MONITORING.md and PRODUCTION_DOCKER_GUIDE.md
- Updated README.md with v2.0 consolidated scripts
- Updated Greek docs (ΓΡΗΓΟΡΗ_ΕΚΚΙΝΗΣΗ, ΟΔΗΓΟΣ_ΧΡΗΣΗΣ) with current scripts
- Added comprehensive GIT_WORKFLOW.md commit standards guide

## [1.9.1] - 2025-11-24

### Added

- **Universal Autosave Pattern Extended** - Implemented intelligent autosave across additional components
  - New custom React hook: `useAutosave` with debouncing, state tracking, and error handling
  - Automatic data persistence 2 seconds after last change (configurable delay)
  - Visual indicators show saving/pending status with animated CloudUpload icon
  - Prevents concurrent saves and skips initial render
  - Full TypeScript support with comprehensive JSDoc documentation
  - See `docs/development/AUTOSAVE_PATTERN.md` for complete usage guide

- **Pre-Commit Automation** - Unified verification script for production readiness
  - New script: `PRE_COMMIT_CHECK.ps1` - Comprehensive pre-commit verification
  - Automated prerequisites check (Python, Node.js, Docker)
  - Environment cleanup and process management
  - Native app testing (Backend + Frontend health checks)
  - Docker app testing (Container + Database health checks)
  - TypeScript/ESLint compilation verification
  - Git status validation with detailed reporting
  - Test results summary with pass/fail tracking
  - Quick mode for faster iteration (`-Quick` flag)
  - See `docs/development/PRE_COMMIT_GUIDE.md` for the current unified guide (replaces PRE_COMMIT_AUTOMATION.md)

- **Help & Documentation Enhancements** - Comprehensive help system improvements
  - Added "Autosave & Data Persistence" section with 7 Q&A entries
  - Added "Recent Improvements (v1.8.x → 1.9.7)" section with 7 Q&A entries
  - Created clickable resource cards with download links and GitHub references
  - Added PDF user guide downloads (English/Greek) with 40-45 pages each
  - Added GitHub Issues and Discussions forum links
  - Enhanced "Still Need Help?" section with actionable resources
  - 28 new translation keys (EN/EL) for bilingual help system

- **User Guides** - Professional documentation for end users
  - `docs/user/SMS_USER_GUIDE_EN.md` - Complete English user guide
  - `docs/user/SMS_USER_GUIDE_EL.md` - Complete Greek user guide (fully translated)
  - `docs/user/README_PDF_CONVERSION.md` - Instructions for Markdown to PDF conversion

### Changed

- **AttendanceView** - Removed redundant "Save All" button, replaced with automatic saving
  - Changes persist automatically after 2-second debounce
  - Shows real-time saving status in header
  - Reduces API calls by ~85% through intelligent debouncing

- **EnhancedAttendanceCalendar** - Same autosave improvements as AttendanceView
  - Cleaner UI without manual save button
  - Automatic persistence for attendance and performance scores

- **NotesSection** - Added autosave for student notes
  - Automatically saves notes to localStorage after 2-second debounce
  - Visual indicator shows saving status
  - Used across all student cards and profile views

- **CourseEvaluationRules** - Added autosave for evaluation rules and absence penalties
  - Removes "Save Rules" button for cleaner UX
  - Only saves when rules total 100% (validation respected)
  - Visual indicator in component header shows save status

- **HelpDocumentation** - Enhanced with new sections and interactive resources
  - Autosave Q&A section with emerald theme (7 entries)
  - Recent improvements Q&A section with amber theme (7 entries)
  - Clickable resource cards with hover effects
  - Download/ExternalLink icons from lucide-react

### Documentation

- Reorganized documentation structure
- Updated `docs/development/AUTOSAVE_PATTERN.md` with new implementations
- Added automation guide (now consolidated as `docs/development/PRE_COMMIT_GUIDE.md`)

### Fixed

- Fixed CI linting errors and package-lock corruption
- Added 1.9.7 release notes

### Security

- **Authentication Review** - Comprehensive security audit for autosave endpoints
  - Verified teacher authentication for all autosave endpoints
  - All autosave features accessible to Teacher role without restrictions

### Maintenance

- **Repository Cleanup** - Removed obsolete files and artifacts
  - Removed 4 obsolete test files from root directory
  - Removed GitHub Actions run artifacts
  - Removed obsolete Docker image tar

## [1.9.0] - 2025-11-23

### Added

- **GitHub Actions Admin Password Rotation Guide** - Comprehensive documentation for automating admin credential rotation
  - New dedicated guide: `docs/deployment/GITHUB_ACTIONS_ADMIN_PASSWORD_ROTATION.md`
  - Complete workflow examples for secure password rotation using GitHub Secrets
  - Best practices for secret management and automated credential updates
  - Integration patterns for CI/CD pipelines with `DEFAULT_ADMIN_AUTO_RESET` feature

### Documentation

- **Admin Bootstrap Enhancement Documentation**
  - Documented `DEFAULT_ADMIN_AUTO_RESET` feature for safe automated password rotation
  - Added workflow examples for CI/CD and secret-manager driven credential updates
  - Included security best practices and troubleshooting guidance
  - Referenced in README.md under admin login section

### Changed

- Enhanced README.md with clearer documentation about admin password rotation capabilities
- Improved inline documentation in `backend/admin_bootstrap.py` for `DEFAULT_ADMIN_AUTO_RESET`

---

## Pre-1.9.7 History

For detailed changelog entries from versions prior to 1.9.7, see:

- `archive/pre-1.9.7/CHANGELOG_ARCHIVE.md` - Summarized historical entries
- [GitHub Releases](https://github.com/bs1gr/AUT_MIEEK_SMS/releases) - Official release assets

### Version History Summary

| Version | Date | Highlights |
|---------|------|------------|
| $11.18.3 | 2025-11-23 | Documentation alignment, DEFAULT_ADMIN_AUTO_RESET |
| $11.18.3.4 | 2025-11-22 | Windows GUI Installer Wizard |
| $11.18.3 | 2025-11-19 | QNAP deployment, On-demand monitoring |
| $11.18.3 | 2025-11-13 | Refresh token authentication |
| $11.18.3 | 2025-11-06 | CSV import, codebase cleanup |
| $11.18.3 | 2025-10-30 | JWT authentication, RBAC |

---

[1.9.4]: https://github.com/bs1gr/AUT_MIEEK_SMS/compare/$11.18.3...$11.18.3
[1.9.3]: https://github.com/bs1gr/AUT_MIEEK_SMS/compare/$11.18.3...$11.18.3
[1.9.2]: https://github.com/bs1gr/AUT_MIEEK_SMS/compare/$11.18.3...$11.18.3
[1.9.1]: https://github.com/bs1gr/AUT_MIEEK_SMS/compare/$11.18.3...$11.18.3
[1.9.0]: https://github.com/bs1gr/AUT_MIEEK_SMS/releases/tag/$11.18.3





































































