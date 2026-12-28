## What's New in v1.18.90

### 📊 What's Included in v1.18.90

- **PDF exports: everything is on the page.** The grades and daily performance PDFs were wider than the paper, so the outer columns were cut off and words broke in two. They now print on a landscape page with every column on it.
- **PDF exports: text prints as you typed it.** A `<` in a note or a course name could make the whole export fail, text such as `<late>` disappeared, and `R&D` printed as `R&D;`.
- **PDF exports: long notes no longer stop the export.** A daily performance note of about 600 characters or more made its PDF fail. A long note now carries on to the next page. Long course notes in the generated student report wrap inside their column instead of running off the page.
- **Analytics PDF:** three labels of the summary were white on white, and two Greek column headings broke in the middle of a word. A count of zero in the attendance analytics PDF printed as an empty cell.
- **Custom reports:** one long value no longer squeezes the other columns to a single letter's width.
- **Updated components:** FastAPI 0.168.4, Starlette 1.11.2, ReportLab 5.2.0, psycopg 3.3.11, APScheduler 3.11.4; in the web interface Capacitor 9.2.1, axios 1.23.0, Vite 8.4.6 and the other updates of 28 December.
- **Internal only:** the release tooling no longer stops when the code editor holds one of its programs open.
- **Database:** no change. An installation on v1.18.85 or later works with the same database.
- **Checked before release:** the commit gate, CI and the full backend and frontend suites; an upgrade of SMS Lite from v1.18.89 on the same profile, with every page walked as a teacher and as an administrator in English and Greek, an encrypted backup made and restored, v1.18.89 run again on that profile, and the PDF pages looked at; the same upgrade on PostgreSQL 14; and the Android app on an emulator (Android 16).

### 📦 Installation

**Windows:** Download `SMS_Installer_1.18.90.exe` from the assets below. The installer is signed by AUT MIEEK; Windows shows that name in the security prompt. **SMS Lite v1.18.79 or later** can install it from Control Panel > Updates; from v1.18.88 on it then starts again by itself. **SMS Lite up to v1.18.78:** run this installer once by hand.

**Android:** Download `SMS_Android_1.18.90.apk` and open it on the phone; it updates the installed app and keeps its settings. **Android 8.0 or newer is required** (Android 7 phones keep their current version).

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
