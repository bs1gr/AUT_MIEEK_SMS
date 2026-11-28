## What's New in v1.18.83

### 📊 What's Included in v1.18.83

- **Attendance: the course list shows the courses taught on the day.** It lists the courses whose weekly schedule has the selected day, or today until you pick a day. A course without a schedule is always listed, and the course you have chosen always stays.
- **Any weekday can be picked in the calendar.** Days the chosen course does not teach on have a dashed border ("Not in this course's schedule"). Picking one clears the course, and the list shows that day's courses. Weekends stay closed.
- **"Show all courses"** lists every course and keeps the chosen one on any day, for a make-up lesson. When no course is taught on the day, the list says so.
- **Database:** no change. An installation still on v1.18.82 works with the same database.
- **Android app:** no change of its own; the APK is a new build with the new version number.
- **Checked before release:** the commit gate, CI and the E2E tests on every change; the full backend and frontend suites; an upgrade from v1.18.82 of SMS Lite on the same profile, with v1.18.82 run again on it; every page as a teacher and as an administrator, in English and in Greek.

### 📦 Installation

**Windows:** Download `SMS_Installer_1.18.83.exe` from the assets below. The installer is signed by AUT MIEEK; Windows shows that name in the security prompt. **SMS Lite v1.18.79 or later** can install it from Control Panel > Updates. **SMS Lite up to v1.18.78:** run this installer once by hand.

**Android:** Download `SMS_Android_1.18.83.apk` and open it on the phone; it updates the installed app and keeps its settings.

**Docker:**
```powershell
.\infra\scripts\dev\DOCKER.ps1 -Update
```
From v1.18.80 on, an update from the Control Panel finishes by itself.

**Native (Development):**
```powershell
.\infra\scripts\dev\NATIVE.ps1 -Start
```

### 📚 Documentation

- **[CHANGELOG](https://github.com/bs1gr/AUT_MIEEK_SMS/blob/main/CHANGELOG.md)** - Full list of changes in this release
- **[User Guide](https://github.com/bs1gr/AUT_MIEEK_SMS/blob/main/docs/user/USER_GUIDE_COMPLETE.md)** - End-user documentation
