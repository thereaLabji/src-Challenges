#!/system/bin/sh
MODDIR="/data/adb/modules/secrip-phantom"
if [ -f "$MODDIR/phantom-functions.sh" ]; then
  . "$MODDIR/phantom-functions.sh"
  phantom_unmount
fi
# Preserve the user's Linux rootfs and persistent data.
