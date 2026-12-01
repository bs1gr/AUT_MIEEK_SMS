# Release Notes - Version 1.18.84

**Release Date**: 2026-12-02
**Previous Version**: v1.18.83

## 🐛 Bug Fixes

- **courses**: Add Course saves without the year box being edited (#533) [e1e4b0f]
- **lite**: a second start opens the running SMS Lite, and only a hung one is stopped (#532) [eaf81fc]
- **update**: rebuild hidden and unattended after an update (#531) [b238df2]
- **control-api**: say that the password has to be changed first (#530) [72006cc]
- **update**: read the host task's status file with its byte-order mark (#529) [261c11c]
- **installer**: a silent update installs without asking first (#528) [cd6a866]
- **ci**: housekeeping carries on after a dropped connection (#524) [c46fc7b]

## 📝 Documentation

- **plan**: #532 merged (SMS Lite's second start) [bea0d18]
- **plan**: the Semester Archive Preview button is not an issue [1286f3b]
- **plan**: #530 and #531 merged (todo 88) [1bd801d]
- **plan**: what the next two updates from the page can prove [b82a0de]
- **plan**: #528 and #529 merged [237c198]
- **plan**: #527 merged; the 7-day purge is done [2ce69a8]
- **plan**: cross-spawn 7.1.2 for GHSA-ghv9-86vm-4v8m (#526) [cb1966b]
- **plan**: #524 and #525 merged; the GitHub backlog purge is done [52c589a]
- **plan**: v1.18.83 released and verified; the cloud VM runs it [a4a1f3d]

## ✅ Tests

- **deps**: read the report PDFs with whitespace flattened; pypdf 7.2 (#521) [df60f43]

## ⬆️ Dependencies

- **frontend**: tar 8.0.4 for GHSA-25mm-r35j-6hgm (#536) [84314b5]
- bump minimatch from 11.0.4 to 11.0.10 in /src/frontend (#534) [bb54f92]
- bump cross-spawn from 7.0.6 to 7.1.2 in /src/frontend (#526) [0d56bcf]
- **frontend**: glob 14.0.7 for GHSA-qxr8-q827-836c (#525) [3b3f7a4]
- **frontend**: move seven transitive @babel packages to 7.29.16 together (#522) [66a4639]
- bump @hookform/resolvers from 6.0.1 to 7.0.9 in /src/frontend (#518) [765a500]
- bump the pip-minor-patch group across 1 directory with 4 updates (#520) [996c3dc]
- bump the npm-minor-patch group in /src/frontend with 75 updates (#515) [0b11936]
- bump brace-expansion from 1.1.21 to 1.1.22 in /src/frontend (#519) [b52c5b8]
- bump @babel/traverse from 7.29.14 to 7.29.16 in /src/frontend (#516) [157d580]
- bump @babel/plugin-transform-modules-systemjs in /src/frontend (#517) [705449a]

## 🤖 CI/CD

- **housekeeping**: keep workflow runs 7 days instead of 30 (#527) [5806664]
- one housekeeping workflow that deletes old runs, artifacts, caches and deployments (#523) [0bb5325]
- bump slackapi/slack-github-action from 4.0.0 to 4.1.0 (#512) [6e90211]

## 🧹 Chores

- **deps-dev**: bump minimatch from 11.0.4 to 11.0.10 (#535) [40cd0f5]

---

### 📊 Statistics

- **Total Commits**: 32
- **Contributors**: 3


