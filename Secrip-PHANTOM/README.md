# Secrip PHANTOM

Magisk module source for an experimental Debian userspace environment on rooted Android.

## Status

Early development scaffold, not a tested release ZIP. No Debian root filesystem, proot/BusyBox binary, or compiled Android APK is bundled. Chroot behavior depends on the device kernel, Android mount behavior, and SELinux policy.

## Layout

- magisk/ — Magisk module payload
- android/ — companion app source, planned
- docs/ — design and test notes

## Safety

- Does not flash boot, recovery, vbmeta, or device partitions.
- Does not lock the bootloader or replace the ROM.
- Does not auto-start a Linux chroot at boot.
- Does not claim monitor mode, packet injection, USB gadget, or HID support.
- Supply a trusted rootfs archive matching the device ABI.

The module source is under Secrip-PHANTOM/magisk. Package the *contents* of that folder at the ZIP root so module.prop is at the archive root. Verify a built archive with unzip -t before installation.

License decision pending.
