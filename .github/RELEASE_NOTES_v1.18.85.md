## What's New in v1.18.85

### 📊 What's Included in v1.18.85

- **Changing your password says why it was refused.** Control Panel > Maintenance > User Accounts > "Change Your Password" showed only "Request failed with status code 400". Now a wrong current password is named in the page's language, and any other reason the server gives is shown. A publicly known default password (such as the one SMS Lite starts with) and the current password typed again are named under the form before anything is sent, and the button stays off.
- **One dependency less: passlib.** The app used it only to check passwords saved in an old format. It now checks them itself, and they keep working: such a password is still changed to the current format at its next sign-in. The `bcrypt` library, which hashes every new password, is now listed directly.
- **Database:** no change. An installation still on v1.18.84 works with the same database.
- **Android app:** no change of its own; the APK is a new build with the new version number.
- **Checked before release:** the commit gate, CI and the E2E tests on every change; the full backend and frontend suites; an upgrade from v1.18.84 of SMS Lite on the same profile, with v1.18.84 run again on it; on the new SMS Lite, an account whose password was saved in the old format signing in and being moved to the current format; the change-password form in English and in Greek, on SMS Lite and on a server from the source.

### 📦 Installation

**Windows:** Download `SMS_Installer_1.18.85.exe` from the assets below. The installer is signed by AUT MIEEK; Windows shows that name in the security prompt. **SMS Lite v1.18.79 or later** can install it from Control Panel > Updates. **SMS Lite up to v1.18.78:** run this installer once by hand.

**Android:** Download `SMS_Android_1.18.85.apk` and open it on the phone; it updates the installed app and keeps its settings.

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
