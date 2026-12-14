#!/system/bin/sh
# Standalone activation for a live temporarily-rooted device.
# Run after boot: sh /path/to/MiAirDrop/temp-root.sh

MODDIR=${0%/*}
[ "$(id -u 2>/dev/null)" = 0 ] || {
    echo 'Need root: run this with su or from an already-rooted shell.' >&2
    exit 1
}
. "$MODDIR/config.sh"

case "$(uname -r)" in
    "$KERNEL_BASE"|"$KERNEL_BASE"[!0-9]*) ;;
    *) echo "Unsupported kernel: $(uname -r); expected $KERNEL_BASE." >&2; exit 1 ;;
esac

for f in \
    "$MODDIR/kmod/qca_cld3_peach_v2.ko" \
    "$MODDIR/kmod/wonder.ko" \
    "$MODDIR/firmware/peach/amss20.bin" \
    "$MODDIR/firmware/peach/regdb_xiaomi.bin"; do
    [ -r "$f" ] || { echo "Missing required file: $f" >&2; exit 1; }
done

mkdir -p "$MODDIR/state"
export TEMP_ROOT=1
export FIRMWARE_DIR="$MODDIR/firmware"
export FW_STATE="$MODDIR/state"
export MODDIR

if [ -w /sys/module/firmware_class/parameters/path ]; then
    chcon -R u:object_r:firmware_file:s0 "$FIRMWARE_DIR" 2>/dev/null || true
    echo "$FIRMWARE_DIR" >/sys/module/firmware_class/parameters/path ||
        { echo 'Cannot select the candidate firmware path.' >&2; exit 1; }
else
    echo 'Cannot write firmware_class.path; this activation requires writable root sysfs.' >&2
    exit 1
fi

exec sh "$MODDIR/controller.sh"
