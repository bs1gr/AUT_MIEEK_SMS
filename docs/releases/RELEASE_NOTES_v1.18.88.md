# Release Notes - Version 1.18.88

**Release Date**: 2026-12-14
**Previous Version**: v1.18.87

## 🐛 Bug Fixes

- **control**: remove POST /control/api/operations/exit-all (#560) [055b243]
- **lite**: SMS Lite comes back after its own Update; Setup starts it without admin rights (#559) [9dbcc6d]
- **ci**: the two pull_request_target workflows run on pull_request (#542) [b6c2bd6]
- **tests**: the backend tests start an ordinary pwsh, not the Microsoft Store edition (#541) [bdbf9fc]

## 📝 Documentation

- **plan**: #555 merged - npm group, 74 updates; nothing open that needs no decision [e0aa179]
- **plan**: #556 merged - CI counts; pip updates #557, #544 and #546 merged [64bcc84]
- **plan**: closed todos 40, 54, 88 and 89 moved to the archive; two status notes [4576386]
- **plan**: #542 merged - hash, gate and CI counts, what its own runs showed [8a65b63]
- **plan**: #541 merged - probe numbers, CI counts and the PC's memory shortage [f55ef25]
- **plan**: cloud VM and test install on v1.18.87 [716d594]
- **plan**: v1.18.87 released and verified; Docker images pruned [d52b56a]

## ⬆️ Dependencies

- drop the unused orjson pin from requirements-dev.txt (#558) [a2f1d90]
- bump the npm-minor-patch group across 1 directory with 74 updates (#555) [6bab628]
- update keras requirement from >=3.15.1 to >=3.16.0 in /src/backend (#546) [02277fe]
- bump cryptography from 50.0.2 to 51.0.1 in /src/backend (#544) [2d0c461]
- bump the pip-minor-patch group across 1 directory with 13 updates (#557) [90d917b]
- **backend**: filelock 4.3.3 and the five OpenTelemetry pins moved together (#556) [eaf1353]
- bump @babel/plugin-transform-exponentiation-operator (#554) [a2d03ec]
- bump @babel/plugin-transform-unicode-escapes in /src/frontend (#553) [56fdf50]
- bump @babel/plugin-transform-property-literals in /src/frontend (#552) [31b1e14]
- bump @solid-primitives/event-listener in /src/frontend (#549) [986f739]
- bump @babel/plugin-transform-modules-umd in /src/frontend (#550) [d4e8a52]
- bump @babel/plugin-transform-destructuring in /src/frontend (#551) [8b4c36c]

---

### 📊 Statistics

- **Total Commits**: 23
- **Contributors**: 3


