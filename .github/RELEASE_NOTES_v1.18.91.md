## What's New in v1.18.91

### 📊 What's Included in v1.18.91

- **Android app: SMS Lite no longer stops while you use it from the phone.** After the server was first set up, or changed, in the app, the app went on sending its "still here" signal to the old address until it was closed and opened again. An SMS Lite server used only by the phone therefore shut itself down after 90 seconds.
- **Analytics PDF: many grade categories fit on the page.** With about 13 categories or more, the table of strengths and difficulties ran off the page. It now continues in further tables, each with the students' names and the class average.
- **Database:** no change. An installation on v1.18.85 or later works with the same database.
- **Checked before release:** the commit gate, CI and the full backend and frontend suites; an upgrade of SMS Lite from v1.18.90 on the same profile, with every page walked as a teacher and as an administrator in English and Greek, an encrypted backup made and restored, v1.18.90 run again on that profile, and the PDF pages looked at; the same upgrade on PostgreSQL 14; and the Android app on an emulator (Android 16).

### 📦 Installation

**Windows:** Download `SMS_Installer_1.18.91.exe` from the assets below. The installer is signed by AUT MIEEK; Windows shows that name in the security prompt. **SMS Lite v1.18.79 or later** can install it from Control Panel > Updates; from v1.18.88 on it then starts again by itself. **SMS Lite up to v1.18.78:** run this installer once by hand.

**Android:** Download `SMS_Android_1.18.91.apk` and open it on the phone; it updates the installed app and keeps its settings. **Android 8.0 or newer is required** (Android 7 phones keep their current version).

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
