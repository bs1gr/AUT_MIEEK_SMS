# Release Notes - Version 1.18.89

**Release Date**: 2026-12-22
**Previous Version**: v1.18.88

## ✨ Features

- **android**: Capacitor 9 (todo 92) (#588) [525c998]

## 🐛 Bug Fixes

- **android**: the app's offline cache installs - favicon.ico out of the precache list (todo 93) (#590) [ee1a152]

## 📝 Documentation

- **plan**: catch up to 22 December; todo 94 (mypy.ini dead sections, mypy floor) (#589) [7e31fec]
- **plan**: record the 21 December Dependabot batch; todo 92 (Capacitor 9) (#587) [48e8ebb]
- **plan**: #570 merged (cloud VM keep-alive after the Oracle free trial ended) [ff3569a]
- **plan**: the dependency updates of 14 December and #569 are merged [e64097d]
- **plan**: v1.18.88 released and verified; todo 91 (flaky port test) [de590ad]

## ✅ Tests

- **lite**: port holders move to another number when Windows refuses one (todo 91) (#569) [2fa15f6]

## ⬆️ Dependencies

- update pypdf requirement in /src/backend (#594) [66adde8]
- bump the pip-minor-patch group in /src/backend with 3 updates (#593) [2917e27]
- bump the npm-minor-patch group in /src/frontend with 23 updates (#595) [2e55ef0]
- bump @babel/plugin-transform-json-strings in /src/frontend (#597) [5b7006f]
- bump @babel/plugin-transform-class-static-block in /src/frontend (#599) [2b7ba5f]
- bump @babel/plugin-transform-spread in /src/frontend (#596) [bd709e4]
- bump @babel/plugin-transform-nullish-coalescing-operator (#598) [e41d3d4]
- update mypy requirement from >=2.4.1 to >=2.5.0 in /src/backend (#574) [6ca8028]
- bump the pip-minor-patch group across 1 directory with 7 updates (#585) [5167b42]
- bump the npm-minor-patch group across 1 directory with 112 updates (#586) [eb3d829]
- update pypdf requirement in /src/backend (#573) [2371468]
- bump semver from 7.8.5 to 7.8.6 in /src/frontend (#583) [8078b4d]
- bump @babel/plugin-transform-explicit-resource-management (#581) [2cf0fea]
- bump @babel/plugin-transform-for-of in /src/frontend (#582) [abc4475]
- bump @babel/plugin-transform-private-methods in /src/frontend (#580) [e0691bd]
- bump @babel/plugin-transform-async-generator-functions (#578) [efd4ef3]
- bump @babel/plugin-transform-sticky-regex in /src/frontend (#577) [17d4764]
- bump framer-motion from 14.14.0 to 15.0.2 in /src/frontend (#567) [4614314]
- bump the npm-minor-patch group across 1 directory with 108 updates (#568) [7e0addf]
- update pypdf requirement in /src/backend (#562) [8967884]
- bump the pip-minor-patch group in /src/backend with 6 updates (#561) [40e26bc]
- bump @babel/plugin-transform-block-scoped-functions (#566) [c2f6a46]
- bump @babel/plugin-transform-private-property-in-object (#564) [7c42890]
- bump @babel/plugin-transform-async-to-generator in /src/frontend (#565) [bb1931e]

## 🤖 CI/CD

- bump actions/create-github-app-token from 3.4.0 to 3.5.0 (#592) [57991c6]
- **audit**: ignore the Pillow ImageMath advisory GHSA-rr9w-vmjp-9cg9, with a test for why it is safe (todo 95) (#600) [7699673]
- **deps**: align OTel line, fix mypy 2.5 router check, and group coupled Dependabot updates (#584) [b6d5ecc]

## 🧹 Chores

- **mypy**: drop the eight per-module sections that never applied; pin mypy; own Dependabot PR (todo 94) (#591) [64c037d]

## 📦 Other Changes

- infra(cloud): keep the Always Free VM above Oracle's idle threshold (#570) [17c6ba7]

---

### 📊 Statistics

- **Total Commits**: 37
- **Contributors**: 3


