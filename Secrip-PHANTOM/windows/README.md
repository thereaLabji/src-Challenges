# PHANTOM Desktop (development scaffold)

A Windows Python/Tkinter companion that detects an authorized ADB device and collects read-only diagnostics. It does not flash, unlock, repartition, or write to Android partitions.

## Requirements
- Windows 10/11
- Python 3.10+
- Android SDK Platform Tools (`adb.exe`) on PATH
- USB debugging enabled and device authorization accepted

Run:

```powershell
py phantom-desktop.py
```

Use **Detect + collect**, then **Save JSON report**.

This is a development scaffold, not a signed installer or a production recovery utility.
