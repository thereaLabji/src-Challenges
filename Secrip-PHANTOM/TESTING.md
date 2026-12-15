# PHANTOM test plan

This is a development scaffold. Tests must be recorded separately from implementation claims.

## Phase 0 — host-side review
- Inspect every shell script before installation.
- Confirm the ZIP has `module.prop` at its root.
- Verify SHA-256 after copying the ZIP to the phone.
- Keep a known-good boot/recovery path and a backup before module experiments.

## Phase 1 — Magisk module smoke test
- Install through the Magisk app, not recovery.
- Confirm Android boots and Magisk reports the module enabled.
- Check module logs and run `phantom status` and `phantom doctor`.
- Uninstall through Magisk and reboot; confirm Android still boots.
- Confirm `/data/adb/phantom` data is preserved if that is the intended behavior.

## Phase 2 — Linux userspace
- Use a trusted rootfs matching the device ABI.
- Verify archive integrity and available storage before extraction.
- Check that the rootfs contains a working `/bin/sh`.
- Test mount and unmount in a controlled session; confirm no stale mounts remain.
- Verify SELinux denials and mount failures rather than silently ignoring them.

## Phase 3 — Android app
- Build the debug APK locally.
- Install it as a normal user app.
- Tap Check root and approve the Magisk prompt.
- Test harmless commands first: `id`, `getprop ro.product.model`, `df -h`.
- Do not use the app to write to boot, recovery, super, system, or vendor partitions.

## Phase 4 — Windows companion
- Install Android Platform Tools and add `adb.exe` to PATH.
- Enable USB debugging and authorize the PC.
- Collect a read-only JSON report.
- Verify the report does not contain private data before sharing it.

## Current known limitations
- The Android app is a basic root-command runner, not a full terminal emulator.
- The Windows companion is read-only ADB diagnostics, not a flashing utility.
- No Debian rootfs or native ARM helper binaries are bundled.
- Chroot behavior is not verified on the target device.
- No partition-writing feature is implemented.
