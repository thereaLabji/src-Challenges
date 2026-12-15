#!/system/bin/sh
PHANTOM_MODDIR="${0%/*}"
PHANTOM_DATA="/data/adb/phantom"
PHANTOM_ROOTFS="$PHANTOM_DATA/linux/rootfs"
PHANTOM_MOUNTS="$PHANTOM_DATA/linux/mount-state"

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

Use a trusted rootfs archive matching the device architecture.
Rootfs installation is destructive to the existing PHANTOM rootfs directory.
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
  for c in su chroot mount umount tar; do
    command -v "$c" >/dev/null 2>&1 && echo "[OK] $c found" || echo "[WARN] $c not found"
  done
  [ -d "$PHANTOM_ROOTFS" ] && echo "[OK] rootfs directory exists" || echo "[INFO] rootfs not installed"
  [ -x "$PHANTOM_ROOTFS/bin/sh" ] && echo "[OK] rootfs /bin/sh executable" || echo "[WARN] rootfs /bin/sh unavailable"
  command -v mountpoint >/dev/null 2>&1 || echo "[WARN] mountpoint missing; safe mount management unavailable"
  echo "This check does not prove chroot, ABI, linker, or SELinux compatibility."
}

phantom_is_mounted() {
  command -v mountpoint >/dev/null 2>&1 && mountpoint -q "$1" 2>/dev/null
}

phantom_linux_status() {
  ACTIVE=0
  for NAME in proc sys dev devpts; do
    [ -f "$PHANTOM_MOUNTS/$NAME" ] && ACTIVE=1
  done
  if [ "$ACTIVE" = "1" ]; then
    echo "Linux mounts: PHANTOM-managed mounts recorded"
  else
    echo "Linux mounts: inactive"
  fi
}

phantom_install_rootfs() {
  ARCHIVE="$1"
  [ "$(id -u)" = "0" ] || { echo "Run as root."; return 1; }
  [ -n "$ARCHIVE" ] && [ -f "$ARCHIVE" ] || { echo "Usage: phantom linux install <rootfs.tar[.gz]>"; return 2; }
  case "$ARCHIVE" in *.tar|*.tar.gz|*.tgz) ;; *) echo "Use a .tar, .tar.gz, or .tgz archive."; return 2 ;; esac
  for NAME in proc sys dev devpts; do
    [ ! -f "$PHANTOM_MOUNTS/$NAME" ] || { echo "Stop PHANTOM mounts before replacing the rootfs."; return 1; }
  done
  mkdir -p "$PHANTOM_DATA/linux" || return 1
  STAGE="$PHANTOM_DATA/linux/rootfs.new"
  OLD="$PHANTOM_DATA/linux/rootfs.old"
  rm -rf "$STAGE" "$OLD"
  mkdir -p "$STAGE" || return 1
  echo "Extracting trusted archive to staging directory..."
  tar -xf "$ARCHIVE" -C "$STAGE" || { rm -rf "$STAGE"; return 1; }
  [ -x "$STAGE/bin/sh" ] || {
    echo "Archive must contain bin/sh at its top level; staged data was rejected."
    rm -rf "$STAGE"
    return 1
  }
  if [ -e "$PHANTOM_ROOTFS" ]; then
    mv "$PHANTOM_ROOTFS" "$OLD" || { rm -rf "$STAGE"; return 1; }
  fi
  mv "$STAGE" "$PHANTOM_ROOTFS" || {
    [ -e "$OLD" ] && mv "$OLD" "$PHANTOM_ROOTFS"
    rm -rf "$STAGE"
    return 1
  }
  rm -rf "$OLD"
  chmod 0700 "$PHANTOM_DATA"
  echo "Rootfs installed. Run 'phantom doctor' before starting."
  echo "Only install archives from a source you trust."
}

phantom_mount_cleanup() {
  RESULT=0
  for NAME in devpts dev sys proc; do
    case "$NAME" in
      proc) TARGET="$PHANTOM_ROOTFS/proc" ;;
      sys) TARGET="$PHANTOM_ROOTFS/sys" ;;
      dev) TARGET="$PHANTOM_ROOTFS/dev" ;;
      devpts) TARGET="$PHANTOM_ROOTFS/dev/pts" ;;
    esac
    if [ -f "$PHANTOM_MOUNTS/$NAME" ]; then
      if phantom_is_mounted "$TARGET"; then
        if ! umount "$TARGET" 2>/dev/null; then
          echo "Could not unmount $TARGET; keeping its state marker." >&2
          RESULT=1
          continue
        fi
      fi
      rm -f "$PHANTOM_MOUNTS/$NAME"
    fi
  done
  return "$RESULT"
}

phantom_mount() {
  [ "$(id -u)" = "0" ] || { echo "Run as root."; return 1; }
  [ -x "$PHANTOM_ROOTFS/bin/sh" ] || { echo "Install a usable rootfs first."; return 1; }
  command -v chroot >/dev/null 2>&1 || { echo "chroot command unavailable."; return 1; }
  command -v mountpoint >/dev/null 2>&1 || { echo "mountpoint unavailable; refusing to guess mount state."; return 1; }
  mkdir -p "$PHANTOM_ROOTFS/proc" "$PHANTOM_ROOTFS/sys" "$PHANTOM_ROOTFS/dev" "$PHANTOM_ROOTFS/dev/pts" "$PHANTOM_MOUNTS" || return 1
  phantom_mount_cleanup || { echo "Previous PHANTOM mounts could not be fully cleaned up."; return 1; }
  for TARGET in "$PHANTOM_ROOTFS/proc" "$PHANTOM_ROOTFS/sys" "$PHANTOM_ROOTFS/dev" "$PHANTOM_ROOTFS/dev/pts"; do
    if phantom_is_mounted "$TARGET"; then
      echo "Refusing to mount over an existing mount: $TARGET"
      return 1
    fi
  done
  mount -t proc proc "$PHANTOM_ROOTFS/proc" || return 1
  : > "$PHANTOM_MOUNTS/proc"
  mount -t sysfs sysfs "$PHANTOM_ROOTFS/sys" || { phantom_mount_cleanup; return 1; }
  : > "$PHANTOM_MOUNTS/sys"
  mount --bind /dev "$PHANTOM_ROOTFS/dev" || { phantom_mount_cleanup; return 1; }
  : > "$PHANTOM_MOUNTS/dev"
  mount -t devpts devpts "$PHANTOM_ROOTFS/dev/pts" || { phantom_mount_cleanup; return 1; }
  : > "$PHANTOM_MOUNTS/devpts"
  echo "Mounts prepared. Chroot may still be restricted by kernel policy or SELinux."
}

phantom_unmount() {
  phantom_mount_cleanup || return 1
  rmdir "$PHANTOM_MOUNTS" 2>/dev/null
}

phantom_shell() {
  [ "$(id -u)" = "0" ] || { echo "Run as root."; return 1; }
  [ -x "$PHANTOM_ROOTFS/bin/sh" ] || { echo "No rootfs installed."; return 1; }
  phantom_is_mounted "$PHANTOM_ROOTFS/proc" || { echo "Run: phantom linux start"; return 1; }
  phantom_is_mounted "$PHANTOM_ROOTFS/sys" || { echo "Run: phantom linux start"; return 1; }
  phantom_is_mounted "$PHANTOM_ROOTFS/dev" || { echo "Run: phantom linux start"; return 1; }
  exec chroot "$PHANTOM_ROOTFS" /bin/sh -l
}
