#!/system/bin/sh
LOGDIR="/data/adb/phantom"
mkdir -p "$LOGDIR" 2>/dev/null
chmod 0700 "$LOGDIR" 2>/dev/null
printf '%s post-fs-data hook reached\n' "$(date 2>/dev/null)" >> "$LOGDIR/boot.log"
