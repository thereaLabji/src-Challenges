#!/system/bin/sh
PHANTOM_MODDIR="${0%/*}"
PHANTOM_DATA="/data/adb/phantom"
PHANTOM_ROOTFS="$PHANTOM_MODDIR/linux/rootfs"
PHANTOM_MOUNTS="$PHANTOM_ROOTFS/.phantom-mounts"

phantom_help() {
  cat <<'EOF'
Secrip PHANTOM - development build
  phantom status
  phantom doctor
  phantom linux install <rootfs.tar[.gz]>
  phantom linux start
  phantom linux stop
  phantom linux status
  phantom shell
  phantom logs

Supply a trusted rootfs archive matching your device architecture.
EOF
}

phantom_status() {
  echo "Secrip PHANTOM"
  echo "Android: $(getprop ro.build.version.release) (API $(getprop ro.build.version.sdk))"
  echo "ABI: $(getprop ro.product.cpu.abi)"
  echo "Root: $(id 2>/dev/null)"
  [ -x "$PHANTOM_ROOTFS/bin/sh" ] && echo "Rootfs: present" || echo "Rootfs: missing"
  phantom_linux_status
}

phantom_doctor() {
  echo "PHANTOM diagnostics"
  for c in su chroot mount tar; do
    command -v "$c" >/dev/null 2>&1 && echo "[OK] $c found" || echo "[WARN] $c not found"
  done
  [ -d "$PHANTOM_ROOTFS" ] && echo "[OK] rootfs directory exists" || echo "[INFO] rootfs not installed"
  [ -x "$PHANTOM_ROOTFS/bin/sh" ] && echo "[OK] rootfs /bin/sh executable" || echo "[WARN] rootfs /bin/sh unavailable"
  command -v mountpoint >/dev/null 2>&1 || echo "[WARN] mountpoint utility missing; mount-state checks may be limited"
  echo "This check does not prove chroot or SELinux compatibility."
}

phantom_linux_status() {
  [ -f "$PHANTOM_MOUNTS/mounted" ] && echo "Linux mounts: marked active" || echo "Linux mounts: inactive"
}

phantom_install_rootfs() {
  ARCHIVE="$1"
  [ "$(id -u)" = "0" ] || { echo "Run as root."; return 1; }
  [ -n "$ARCHIVE" ] && [ -f "$ARCHIVE" ] || { echo "Usage: phantom linux install <rootfs.tar[.gz]>"; return 2; }
  case "$ARCHIVE" in *.tar|*.tar.gz|*.tgz) ;; *) echo "Use a .tar, .tar.gz, or .tgz archive."; return 2 ;; esac
  mkdir -p "$PHANTOM_ROOTFS" || return 1
  tar -xf "$ARCHIVE" -C "$PHANTOM_ROOTFS" || return 1
  [ -x "$PHANTOM_ROOTFS/bin/sh" ] || { echo "No executable /bin/sh found. Check archive layout."; return 1; }
  mkdir -p "$PHANTOM_DATA" && chmod 0700 "$PHANTOM_DATA"
  echo "Rootfs extracted. Run 'phantom doctor' before starting."
}

phantom_is_mounted() {
  command -v mountpoint >/dev/null 2>&1 && mountpoint -q "$1" 2>/dev/null
}

phantom_mount() {
  [ "$(id -u)" = "0" ] || { echo "Run as root."; return 1; }
  [ -x "$PHANTOM_ROOTFS/bin/sh" ] || { echo "Install a usable rootfs first."; return 1; }
  command -v chroot >/dev/null 2>&1 || { echo "chroot command unavailable."; return 1; }
  command -v mountpoint >/dev/null 2>&1 || { echo "mountpoint unavailable; refusing to guess mount state."; return 1; }
  mkdir -p "$PHANTOM_ROOTFS/proc" "$PHANTOM_ROOTFS/sys" "$PHANTOM_ROOTFS/dev" "$PHANTOM_ROOTFS/dev/pts" "$PHANTOM_MOUNTS" || return 1
  mount -t proc proc "$PHANTOM_ROOTFS/proc" || return 1
  mount -t sysfs sysfs "$PHANTOM_ROOTFS/sys" || { umount "$PHANTOM_ROOTFS/proc"; return 1; }
  mount --bind /dev "$PHANTOM_ROOTFS/dev" || {
    umount "$PHANTOM_ROOTFS/sys" 2>/dev/null
    umount "$PHANTOM_ROOTFS/proc" 2>/dev/null
    return 1
  }
  mount -t devpts devpts "$PHANTOM_ROOTFS/dev/pts" 2>/dev/null || echo "Warning: devpts mount unavailable."
  : > "$PHANTOM_MOUNTS/mounted"
  echo "Mounts prepared. Chroot may still be restricted by kernel policy or SELinux."
}

phantom_unmount() {
  for TARGET in "$PHANTOM_ROOTFS/dev/pts" "$PHANTOM_ROOTFS/dev" "$PHANTOM_ROOTFS/sys" "$PHANTOM_ROOTFS/proc"; do
    if phantom_is_mounted "$TARGET"; then
      umount "$TARGET" 2>/dev/null || umount -l "$TARGET" 2>/dev/null
    fi
  done
  rm -f "$PHANTOM_MOUNTS/mounted"
}

phantom_shell() {
  [ "$(id -u)" = "0" ] || { echo "Run as root."; return 1; }
  [ -x "$PHANTOM_ROOTFS/bin/sh" ] || { echo "No rootfs installed."; return 1; }
  [ -f "$PHANTOM_MOUNTS/mounted" ] || { echo "Run: phantom linux start"; return 1; }
  exec chroot "$PHANTOM_ROOTFS" /bin/sh -l
}
