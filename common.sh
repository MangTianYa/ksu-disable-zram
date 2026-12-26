#!/system/bin/sh

LOGFILE="${MODDIR:-/data/adb/modules/disable_zram}/zram_disable.log"

log_msg() {
    msg="[$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null || echo 'boot')] $1"
    echo "$msg"
    if [ -n "$LOG_TO_FILE" ]; then
        echo "$msg" >> "$LOGFILE"
    fi
}

disable_zram() {
    any_action=0

    # 1. Disable active ZRAM swap entries reported in /proc/swaps
    if [ -r /proc/swaps ]; then
        while IFS= read -r line; do
            case "$line" in
                *zram*)
                    set -- $line
                    swap_dev="$1"
                    if [ -n "$swap_dev" ] && [ -e "$swap_dev" ]; then
                        log_msg "Disabling swap on $swap_dev..."
                        if swapoff "$swap_dev" 2>/dev/null; then
                            log_msg "Successfully ran swapoff on $swap_dev"
                            any_action=1
                        else
                            log_msg "Warning: swapoff $swap_dev failed (memory may be busy)"
                        fi
                    fi
                    ;;
            esac
        done < /proc/swaps
    fi

    # 2. Reset all /sys/block/zram* devices to release allocated memory
    for zram_dir in /sys/block/zram*; do
        [ -d "$zram_dir" ] || continue
        zram_name="${zram_dir##*/}"

        # Fallback swapoff by device path in case /proc/swaps wasn't matched
        for dev_path in "/dev/block/$zram_name" "/dev/$zram_name"; do
            if [ -b "$dev_path" ] && [ -r /proc/swaps ]; then
                while IFS= read -r line; do
                    set -- $line
                    if [ "$1" = "$dev_path" ]; then
                        swapoff "$dev_path" 2>/dev/null && any_action=1
                        break
                    fi
                done < /proc/swaps
            fi
        done

        disksize=""
        if [ -r "$zram_dir/disksize" ]; then
            disksize=$(cat "$zram_dir/disksize" 2>/dev/null)
        fi

        if [ -n "$disksize" ] && [ "$disksize" != "0" ]; then
            if [ -w "$zram_dir/reset" ]; then
                if echo 1 > "$zram_dir/reset" 2>/dev/null; then
                    log_msg "Reset $zram_name (previous disksize: $disksize bytes)"
                    any_action=1
                else
                    log_msg "Warning: failed to reset $zram_name"
                fi
            fi
        fi
    done

    if [ "$any_action" -eq 0 ]; then
        log_msg "ZRAM is already disabled."
    fi
}

print_zram_status() {
    echo "--- /proc/swaps ---"
    if [ -r /proc/swaps ]; then
        cat /proc/swaps
    else
        echo "(unreadable)"
    fi

    echo "--- /sys/block/zram* disksize ---"
    found=0
    for zram_dir in /sys/block/zram*; do
        [ -d "$zram_dir" ] || continue
        found=1
        zram_name="${zram_dir##*/}"
        disksize=$(cat "$zram_dir/disksize" 2>/dev/null || echo "unknown")
        echo "$zram_name: disksize=$disksize"
    done
    if [ "$found" -eq 0 ]; then
        echo "No zram block devices found."
    fi
}
