#!/system/bin/sh
MODDIR="${0%/*}"
LOG_TO_FILE=1
. "$MODDIR/common.sh"

# Start a fresh log on each boot
: > "$LOGFILE"
log_msg "Disable ZRAM service started."

# Wait for Android boot completion (timeout after 60 seconds)
count=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$count" -lt 60 ]; do
    sleep 1
    count=$((count + 1))
done

log_msg "Boot completed check finished (waited ${count}s)."
disable_zram

# Re-check after short delays in case OEM services re-enable ZRAM post-boot
sleep 10
disable_zram

sleep 20
disable_zram

log_msg "Disable ZRAM service finished."
