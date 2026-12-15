# Secrip PHANTOM — development status

Branch: `gpt/phantom-next`

## Added in this branch
- Android app source: Java-based root command console, API 26 minimum.
- Windows companion source: Tkinter + ADB read-only diagnostic collector with JSON export.
- PowerShell Magisk ZIP builder that checks for root-level `module.prop`.
- Explicit test plan and limitations.

## Not yet done
- No APK has been compiled or signed.
- No new Magisk ZIP has been built in this branch.
- No physical-device test has been performed on this branch.
- No rootfs is bundled.
- No native ARM32/ARM64 helper binaries are included.
- No complete PTY terminal emulator, package manager UI, or ROM is included.

## Safety design
The Windows companion only reads device properties and diagnostic inventories. It does not issue flash, erase, format, unlock, or partition-write commands. PHANTOM does not need partition modification for its current userspace goals.
