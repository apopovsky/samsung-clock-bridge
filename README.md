# Samsung Clock Bridge

A tiny, invisible Android bridge app that maps `android.intent.action.SHOW_ALARMS` to the native **Samsung Clock** app (`com.sec.android.app.clockpackage`).

## Why?

Some Android widgets (such as [WeatherMaster](https://github.com/PranshulGG/WeatherMaster)) open the system clock when tapping the time by firing `AlarmClock.ACTION_SHOW_ALARMS` without declaring `com.android.alarm.permission.SET_ALARM` in their `AndroidManifest.xml`.

On Samsung Galaxy devices (Android 12+), Samsung Clock's `SHOW_ALARMS` handler (`AlarmCTSHandleActivity`) enforces `SET_ALARM`, causing the widget's `PendingIntent` to fail silently.

**Samsung Clock Bridge** works around this without replacing Samsung's native Clock app:
- Declares an intent filter for `android.intent.action.SHOW_ALARMS` (no permission required from the caller).
- Holds `com.android.alarm.permission.SET_ALARM` and immediately forwards the intent to `com.sec.android.app.clockpackage` (with a fallback to Samsung Clock's launcher intent).
- Uses a translucent activity with no launcher icon and finishes immediately, so it is completely invisible.

## Build & Install

### Requirements
- JDK 11+ (`javac`, `jar`, `keytool`)
- Android SDK with Platform 35 (`android-35`) and Build-Tools 35.0.0 (`d8`, `aapt2`, `zipalign`, `apksigner`)
- `adb` (with USB Debugging enabled on your Samsung device)

### Build
```powershell
.\build.ps1
```
This compiles, packages, aligns, and signs `build\samsung-clock-bridge.apk`.

### Install
```powershell
adb install -r .\build\samsung-clock-bridge.apk
```

### Uninstall
```powershell
adb uninstall com.local.samsungclockbridge
```

## Support

If you find this project useful, consider buying me a coffee!

[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20me-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/apopovsky)
[![Cafecito](https://img.shields.io/badge/Cafecito-Argentina-00A8E8?style=for-the-badge&logo=buymeacoffee&logoColor=white)](https://cafecito.app/apopovsky)
