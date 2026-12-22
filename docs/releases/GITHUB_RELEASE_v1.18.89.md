## What's New in v1.18.89

### 📊 What's Included in v1.18.89

- **Android app: Android 7 can no longer install it.** The app is now built with Capacitor 9 for Android 17 (API 37) and needs **Android 8.0 or newer**. A phone on Android 7 refuses this APK and keeps the version it has. Everything else about the app is as before: same screens, same sign-in, the update keeps its settings.
- **Android app: the offline cache installs.** The app keeps its own files on the phone so that it can start without a connection. In the earlier APKs that cache never installed: its file list named the page icon `favicon.ico`, which the app's local server answers empty on purpose, and the whole install failed. The icon is out of the list now. Seen on a real phone with the two builds: before, no cache and 13 stray entries; after, the cache active and controlling the page, with 82 files saved.
- **Updated components:** FastAPI 0.168.3, Starlette 1.11.1, Uvicorn 0.58.0, Redis client 8.2.1, OpenTelemetry 1.46.2 / 0.67b2, python-multipart 0.0.37, protobuf 7.37.1, pypdf 7.4.2, psycopg 3.3.10, prometheus-client 0.27.0 and the other Python updates of December; over 200 package versions of the web interface's lock file, among them Vite 8.4.4, framer-motion 15 and react-router 7.18.8.
- **Internal only:** the type checker's configuration (eight sections that never applied were removed and mypy is pinned), one known advisory in a library SMS does not use in the way it needs (Pillow's `ImageMath`; the security audit skips that single advisory, and a test fails if SMS or its PDF library ever start using it), a build workflow for the Android project, and tests. None of it changes what the application does.
- **Database:** no change. An installation still on v1.18.88, v1.18.87, v1.18.86 or v1.18.85 works with the same database.
- **Checked before release:** the commit gate, CI and the full backend and frontend suites; an upgrade of SMS Lite from v1.18.88 on the same profile, with every page walked as a teacher and as an administrator in English and Greek, an encrypted backup made and restored, and v1.18.88 run again on that profile. The Android changes were tried on an emulator and on a real phone (Android 17), with test builds of the same code: the app starts, signs in and shows its pages in the light and the dark appearance, and its offline cache installs.

### 📦 Installation

**Windows:** Download `SMS_Installer_1.18.89.exe` from the assets below. The installer is signed by AUT MIEEK; Windows shows that name in the security prompt. **SMS Lite v1.18.79 or later** can install it from Control Panel > Updates; from v1.18.88 on it then starts again by itself. **SMS Lite up to v1.18.78:** run this installer once by hand.

**Android:** Download `SMS_Android_1.18.89.apk` and open it on the phone; it updates the installed app and keeps its settings. **Android 8.0 or newer is required** (Android 7 phones keep their current version).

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
