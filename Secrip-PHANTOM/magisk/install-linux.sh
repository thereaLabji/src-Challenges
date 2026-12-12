#!/system/bin/sh
MODDIR="${0%/*}"
. "$MODDIR/phantom-functions.sh"
phantom_install_rootfs "$@"
