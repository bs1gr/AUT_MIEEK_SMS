## What's New in v1.18.88

### 📊 What's Included in v1.18.88

- **SMS Lite starts again by itself after its own Update.** Since v1.18.79, SMS Lite was meant to start again when an update from Control Panel > Updates had finished, with the rights of the user who pressed Update. The small helper that does this never ran, so SMS Lite stayed closed and had to be started from the Start menu. From v1.18.88 on it comes back by itself, without administrator rights. **This update itself still ends the old way:** after updating an SMS Lite of v1.18.87 or older, start it once from the Start menu.
- **The installer no longer starts SMS Lite as administrator.** When "launch" was ticked on the installer's last page, SMS Lite ran with the installer's administrator rights until it was next closed. It now runs with the rights of the user who started the installer.
- **Updated components:** cryptography 51.0.1, OpenTelemetry 1.46.1, filelock 4.3.3 and the other Python updates of December; 74 updates of the web interface's packages, among them Vite 8.4.1 and axios 1.22.0.
- **Removed:** an unused Control API endpoint (`exit-all`) that failed in every edition; nothing in the application called it.
- **Database:** no change. An installation still on v1.18.87, v1.18.86, v1.18.85 or v1.18.84 works with the same database.
- **Android app:** no change of its own; the APK is a new build with the new version number.
- **Checked before release:** the commit gate, CI and the full backend and frontend suites; an upgrade from v1.18.87 of SMS Lite on the same profile, with every page walked as a teacher and as an administrator in English and Greek, an encrypted backup made and restored, and v1.18.87 run again on it. The SMS Lite fixes were seen on a real installation: with an installer built from this code, SMS Lite started from the installer's last page without administrator rights, and after an update from its own page it started again by itself, without administrator rights. An uninstall that keeps the data was checked the same way: the settings and the data folders stay.

### 📦 Installation

**Windows:** Download `SMS_Installer_1.18.88.exe` from the assets below. The installer is signed by AUT MIEEK; Windows shows that name in the security prompt. **SMS Lite v1.18.79 or later** can install it from Control Panel > Updates, then start SMS Lite again from the Start menu (once: from v1.18.88 on it starts by itself). **SMS Lite up to v1.18.78:** run this installer once by hand.

**Android:** Download `SMS_Android_1.18.88.apk` and open it on the phone; it updates the installed app and keeps its settings.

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
