#!/system/bin/sh
MODDIR="${0%/*}"
. "$MODDIR/common.sh"

echo "=== Disable ZRAM ==="
disable_zram
echo ""
print_zram_status
