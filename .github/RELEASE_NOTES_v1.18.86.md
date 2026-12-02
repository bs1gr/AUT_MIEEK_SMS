## What's New in v1.18.86

### 📊 What's Included in v1.18.86

- **The Updates page shows the new version after a Docker update.** Control Panel > Updates said "Updated to 1.18.85" when an update finished, but its card still showed the version from before the update, with the Update button still on. The page now checks again once a Docker update is done, so the card shows the version that is running and no update is offered. SMS Lite is unchanged: it closes for its installer at that point.
- **Database:** no change. An installation still on v1.18.85 or v1.18.84 works with the same database.
- **Android app:** no change of its own; the APK is a new build with the new version number.
- **Checked before release:** the commit gate, CI and the E2E tests on the change; the full backend and frontend suites; an upgrade from v1.18.85 of SMS Lite on the same profile, with every page walked as a teacher and as an administrator in English and Greek, and v1.18.85 run again on it.

### 📦 Installation

**Windows:** Download `SMS_Installer_1.18.86.exe` from the assets below. The installer is signed by AUT MIEEK; Windows shows that name in the security prompt. **SMS Lite v1.18.79 or later** can install it from Control Panel > Updates. **SMS Lite up to v1.18.78:** run this installer once by hand.

**Android:** Download `SMS_Android_1.18.86.apk` and open it on the phone; it updates the installed app and keeps its settings.

**Docker:**
```powershell
.\infra\scripts\dev\DOCKER.ps1 -Update
```
An update from the Control Panel finishes by itself.

**Native (Development):**
```powershell
.\infra\scripts\dev\NATIVE.ps1 -Start
```

### 📚 Documentation

- **[CHANGELOG](https://github.com/bs1gr/AUT_MIEEK_SMS/blob/main/CHANGELOG.md)** - Full list of changes in this release
- **[User Guide](https://github.com/bs1gr/AUT_MIEEK_SMS/blob/main/docs/user/USER_GUIDE_COMPLETE.md)** - End-user documentation
