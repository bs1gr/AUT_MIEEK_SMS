## What's New in v1.18.84

### 📊 What's Included in v1.18.84

- **SMS Lite: starting it a second time no longer ends it.** Until now a second start left no copy running: the new one gave up after 8 seconds and the old one closed 30 seconds later, also under someone working in it. Now the second start opens the running copy's page and closes itself. A copy of another version is asked to stop and replaced, and a copy that no longer answers is stopped. Any other program that holds port 8000 is left running: a box names it and offers Retry and Cancel.
- **Add Course works without touching the year box.** A new course with its code and name typed did nothing, with no message, until the year was edited. Now it saves.
- **Docker: updating from the Control Panel.** The installer no longer waits for a click at its upgrade question when the update starts it. The page ends an update with "Updated to ..." instead of "Automatic update failed" (its progress bar follows the update from the one after this release). The rebuild runs hidden and keeps the PostgreSQL settings. An administrator whose password change is pending is told to change it first, instead of seeing "403".
- **Updated components:** security updates (cross-spawn 7.1.2, glob 14.0.7, minimatch 11.0.10, and tar 8.0.4, which the Android build tooling uses) and routine ones (the form validation library @hookform/resolvers 7, Vite 8.4, reportlab 5.1.2, httpx 0.29 and others).
- **Database:** no change. An installation still on v1.18.83 works with the same database.
- **Android app:** no change of its own; the APK is a new build with the new version number.
- **Checked before release:** the commit gate, CI and the E2E tests on every change; the full backend and frontend suites; an upgrade from v1.18.83 of SMS Lite on the same profile, with v1.18.83 run again on it; the add and edit forms for students and courses and their messages, in English and in Greek, against v1.18.83; a Greek PDF report; every page as a teacher and as an administrator, in English and in Greek; SMS Lite started twice, against a hung copy, against another version and against another program on its port.

### 📦 Installation

**Windows:** Download `SMS_Installer_1.18.84.exe` from the assets below. The installer is signed by AUT MIEEK; Windows shows that name in the security prompt. **SMS Lite v1.18.79 or later** can install it from Control Panel > Updates. **SMS Lite up to v1.18.78:** run this installer once by hand.

**Android:** Download `SMS_Android_1.18.84.apk` and open it on the phone; it updates the installed app and keeps its settings.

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
