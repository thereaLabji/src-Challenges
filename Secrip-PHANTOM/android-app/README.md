# Secrip PHANTOM Android app (0.1.0-dev)

A minimal Java terminal front-end for the PHANTOM Magisk userspace project.

## Build
- Android Studio with Android SDK Platform 35
- JDK 17 or newer
- Android Gradle Plugin 8.7.3

Open this directory in Android Studio and build the `app` debug variant, or use a locally installed Gradle 8.9+:

```powershell
gradle assembleDebug
```

APK output: `app/build/outputs/apk/debug/app-debug.apk`.

## Runtime
The app does not silently obtain root. Press **Check root** or run a command; Magisk should display its normal authorization prompt. Commands are passed to `su -c` and execute with root privileges. Treat this as a powerful development terminal.

## Limitations
- Development scaffold; not yet a full terminal emulator (no PTY, interactive programs, tabs, or persistent sessions).
- No Debian rootfs is bundled.
- No native ABI-specific binaries are bundled; Java code itself is ABI-neutral.
- Not yet validated on a physical SM-A137F.
