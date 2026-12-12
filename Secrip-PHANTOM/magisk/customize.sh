#!/system/bin/sh
ui_print "*******************************"
ui_print "      Secrip PHANTOM"
ui_print "*******************************"
API="$(getprop ro.build.version.sdk)"
ABI="$(getprop ro.product.cpu.abi)"
if [ -z "$API" ] || [ "$API" -lt 26 ]; then
  abort "PHANTOM requires Android 8.0 (API 26) or newer."
fi
case "$ABI" in
  arm64-v8a|armeabi-v7a|armeabi) ui_print "- Detected ABI: $ABI" ;;
  *) abort "Unsupported device ABI: $ABI" ;;
esac
set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in service.sh post-fs-data.sh action.sh uninstall.sh phantom install-linux.sh; do
  [ -f "$MODPATH/$f" ] && set_perm "$MODPATH/$f" 0 0 0755
done
ui_print "- Module files installed; no partitions are modified."
ui_print "- Supply a compatible Linux rootfs separately."
