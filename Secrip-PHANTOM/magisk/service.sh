#!/system/bin/sh
LOGDIR="/data/adb/phantom"
mkdir -p "$LOGDIR" 2>/dev/null
chmod 0700 "$LOGDIR" 2>/dev/null
COUNT=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$COUNT" -lt 120 ]; do
  sleep 2
  COUNT=$((COUNT + 1))
done
printf '%s service hook reached; boot_completed=%s\n' "$(date 2>/dev/null)" "$(getprop sys.boot_completed)" >> "$LOGDIR/boot.log"
